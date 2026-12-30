from __future__ import annotations

import csv
import json
import math
import re
import subprocess
import tempfile
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MODEL_DIR = ROOT / "model"
WEB_DIR = ROOT / "web"

DEFAULT_PARAMETERS = {
    "beta": 0.95,
    "capital_share": 0.33,
    "delta_k": 0.08,
    "kappa": 0.02,
    "pi2": 0.00236,
    "phi_0": 0.5,
    "elasticity_e": 2.0,
    "tax_shock": 0.05,
}

PARAMETER_RANGES = {
    "beta": (0.90, 0.99),
    "capital_share": (0.20, 0.50),
    "delta_k": (0.02, 0.15),
    "kappa": (0.001, 0.10),
    "pi2": (0.0001, 0.005),
    "phi_0": (0.10, 0.90),
    "elasticity_e": (0.5, 5.0),
    "tax_shock": (0.0, 0.20),
}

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
            self.send_json(run_simulation(payload))
        except Exception as error:
            self.send_json({"error": str(error)}, status=500)

    def send_json(self, payload: dict, status: int = 200):
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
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
