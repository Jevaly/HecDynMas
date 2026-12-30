#!/usr/bin/env python3
"""
HecDynMas — Voorbeeld simulatie script
=======================================

Dit script toont hoe een koolstofbelasting simulatie wordt gezet met Dynare.

Usage:
    python run_simulation.py

Vereist:
    - Dynare geïnstalleerd
    - hecdynmas.mod in model/ directory
"""

import subprocess
import os
import sys


def run_dynare_simulation():
    """Draait de Dynare simulatie."""
    mod_file = os.path.join(os.path.dirname(__file__), "..", "model", "hecdynmas.mod")

    if not os.path.exists(mod_file):
        print(f"Fout: {mod_file} niet gevonden")
        print("Zorg dat je in de juiste directory bent.")
        sys.exit(1)

    print("Draai Dynare simulatie...")
    print(f"Model bestand: {mod_file}")
    print()

    # Dynare commando
    cmd = ["dynare", mod_file]

    try:
        result = subprocess.run(cmd, capture_output=True, text=True, timeout=120)
        print("Stdout:")
        print(result.stdout)
        if result.stderr:
            print("Stderr:")
            print(result.stderr)
        print(f"\nExit code: {result.returncode}")
    except subprocess.TimeoutExpired:
        print("Dynare simulatie timeout na 120 seconden")
    except FileNotFoundError:
        print("Dynare niet gevonden. Installeer Dynare eerst.")
        print("Siehe: https://www.dynare.org/download/")
        sys.exit(1)


def create_tax_shock_example():
    """Genereert een voorbeeld van een carbon tax shock pad."""
    periods = 200
    tax_path = [0.0] * periods

    # Permanente shock: tax gaat van 0 naar 0.05 bij periode 1
    for t in range(1, periods):
        tax_path[t] = 0.05

    print("\nVoorbeeld carbon tax pad (eerste 10 perioden):")
    print(tax_path[:10])
    print("...")
    print(f"Laatste waarde: {tax_path[-1]}")

    # Schrijf naar CSV voor gebruik in Dynare
    csv_file = os.path.join(os.path.dirname(__file__), "..", "data", "tax_shock_path.csv")
    with open(csv_file, "w") as f:
        f.write("period,tax\n")
        for t, tax in enumerate(tax_path):
            f.write(f"{t},{tax}\n")

    print(f"\nTax pad geschreven naar: {csv_file}")


if __name__ == "__main__":
    print("HecDynMas — Voorbeeld Simulatie")
    print("=" * 40)
    print()

    create_tax_shock_example()
    print()

    response = input("Dynare simulatie draaien? (j/n): ")
    if response.lower() in ["j", "ja", "y", "yes"]:
        run_dynare_simulation()
    else:
        print("Simulatie overgeslagen.")
