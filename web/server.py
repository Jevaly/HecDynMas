from __future__ import annotations

import csv
import json
import math
import re
import subprocess
import tempfile
import threading
from collections import OrderedDict
from concurrent.futures import Future
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MODEL_DIR = ROOT / "model"
WEB_DIR = ROOT / "web"

DEFAULT_PARAMETERS = {
    "beta": 0.95,
    "capital_share": 0.33,
    "delta_k": 0.08,
    "kappa": 150.0,
    "nu_d": 0.05,
    "phi_0": 0.5,
    "elasticity_e": 2.0,
    "h_e": 0.2,
    "g_v": 0.01,
    "tau_w": 0.20,
    "tau_k": 0.10,
    "tau_c": 0.05,
    "rho_a": 0.5,
    "nu_b": 3.70,
    "tax_shock": 0.05,
}

PARAMETER_RANGES = {
    "beta": (0.90, 0.99),
    "capital_share": (0.20, 0.50),
    "delta_k": (0.02, 0.15),
    "kappa": (10.0, 300.0),
    "nu_d": (0.001, 0.20),
    "phi_0": (0.10, 0.90),
    "elasticity_e": (0.5, 5.0),
    "h_e": (0.05, 0.60),
    "g_v": (0.0, 0.10),
    "tau_w": (0.0, 0.50),
    "tau_k": (0.0, 0.50),
    "tau_c": (0.0, 0.30),
    "rho_a": (0.0, 1.0),
    "nu_b": (0.0, 10.0),
    "tax_shock": (0.0, 0.20),
}

SIMULATION_CACHE_SIZE = 20
_simulation_cache = OrderedDict()
_simulation_cache_lock = threading.Lock()
_simulation_inflight = {}

OCTAVE_SCRIPT = """dynare('hecdynmas.mod','noclearall');
csvwrite('simulation.csv',oo_.endo_simul);
csvwrite('exo_simulation.csv',oo_.exo_simul);
fid=fopen('endo_names.txt','w');
for i=1:M_.orig_endo_nbr
  fprintf(fid,'%s\\n',M_.endo_names{i});
end
fclose(fid);
"""


def render_mod(overrides: dict | None = None) -> str:
    values = DEFAULT_PARAMETERS | (overrides or {})
    unknown = set(values) - set(DEFAULT_PARAMETERS)
    if unknown:
        raise ValueError(f"Unknown parameters: {', '.join(sorted(unknown))}")
    for name, value in values.items():
        if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value):
            raise ValueError(f"{name} must be a finite number")
        low, high = PARAMETER_RANGES[name]
        if not low <= value <= high:
            raise ValueError(f"{name} must be between {low} and {high}")
    text = (MODEL_DIR / "hecdynmas.mod").read_text(encoding="utf-8")
    for name in DEFAULT_PARAMETERS:
        if name == "tax_shock":
            continue
        pattern = re.compile(rf"(?m)^(\s*{re.escape(name)}\s*=\s*)[-+0-9.eE]+(\s*;)")
        text, count = pattern.subn(rf"\g<1>{values[name]:.12g}\g<2>", text, count=1)
        if count != 1:
            raise ValueError(f"Could not replace parameter {name}")
    tax_pattern = re.compile(r"(?m)(endval;\s*tax\s*=\s*)[-+0-9.eE]+(\s*;)")
    text, count = tax_pattern.subn(rf"\g<1>{values['tax_shock']:.12g}\g<2>", text, count=1)
    if count != 1:
        raise ValueError("Could not replace tax_shock")
    return text


def run_simulation(overrides: dict | None = None) -> dict:
    with tempfile.TemporaryDirectory() as temporary_directory:
        workdir = Path(temporary_directory)
        (workdir / "hecdynmas.mod").write_text(render_mod(overrides), encoding="utf-8")
        steady_state_source = MODEL_DIR / "hecdynmas_steadystate.m"
        (workdir / "hecdynmas_steadystate.m").write_text(
            steady_state_source.read_text(encoding="utf-8"), encoding="utf-8"
        )
        (workdir / "run_simulation.m").write_text(OCTAVE_SCRIPT, encoding="utf-8")
        result = subprocess.run(
            ["octave", "--no-gui", "run_simulation.m"],
            cwd=workdir,
            capture_output=True,
            text=True,
            timeout=180,
        )
        if result.returncode != 0:
            output = (result.stdout + result.stderr)[-4000:]
            raise RuntimeError(f"Dynare simulation failed:\n{output}")
        with (workdir / "simulation.csv").open(newline="", encoding="utf-8") as handle:
            data = [[float(value) for value in row] for row in csv.reader(handle)]
        with (workdir / "exo_simulation.csv").open(newline="", encoding="utf-8") as handle:
            exo = [[float(value) for value in row] for row in csv.reader(handle)]
        variables = (workdir / "endo_names.txt").read_text(encoding="utf-8").splitlines()
        return {"variables": variables, "data": data, "exo": exo}


def get_simulation(overrides: dict | None = None) -> tuple[dict, bool]:
    values = DEFAULT_PARAMETERS | (overrides or {})
    render_mod(overrides)
    key = tuple(sorted(values.items()))
    with _simulation_cache_lock:
        cached = _simulation_cache.get(key)
        if cached is not None:
            _simulation_cache.move_to_end(key)
            return cached, True
        future = _simulation_inflight.get(key)
        if future is None:
            future = Future()
            _simulation_inflight[key] = future
            owner = True
        else:
            owner = False
    if not owner:
        return future.result(), True
    try:
        result = run_simulation(values)
    except Exception as error:
        with _simulation_cache_lock:
            _simulation_inflight.pop(key, None)
        future.set_exception(error)
        raise
    with _simulation_cache_lock:
        _simulation_cache[key] = result
        _simulation_cache.move_to_end(key)
        while len(_simulation_cache) > SIMULATION_CACHE_SIZE:
            _simulation_cache.popitem(last=False)
        _simulation_inflight.pop(key, None)
    future.set_result(result)
    return result, False


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(WEB_DIR), **kwargs)

    def do_GET(self):
        if self.path == "/api/health":
            self.send_json({"status": "ok"})
            return
        super().do_GET()

    def do_POST(self):
        if self.path != "/api/simulate":
            self.send_error(404)
            return
        try:
            length = int(self.headers.get("Content-Length", "0"))
            payload = json.loads(self.rfile.read(length) or b"{}")
            if not isinstance(payload, dict):
                raise ValueError("Expected a JSON object")
            result, cached = get_simulation(payload)
            cache_status = "HIT" if cached else "MISS"
            self.send_json(result, headers={"X-Simulation-Cache": cache_status})
        except Exception as error:
            self.send_json({"error": str(error)}, status=500)

    def send_json(self, payload: dict, status: int = 200, headers: dict | None = None):
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        for name, value in (headers or {}).items():
            self.send_header(name, value)
        self.end_headers()
        self.wfile.write(body)


def main():
    server = ThreadingHTTPServer(("127.0.0.1", 8000), Handler)
    print("HecDynMas webapp: http://127.0.0.1:8000")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
