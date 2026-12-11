"""Check the real Run42 result against the constant-power thermal solution."""
import csv
import math
from pathlib import Path
import subprocess
import sys
import tempfile


def main(executable):
    example = Path(__file__).resolve().parent
    library = example.parents[3]
    with tempfile.TemporaryDirectory() as work:
        stem = Path(work) / "thermal"
        subprocess.run(
            [executable, "run", str(example), str(library),
             "--scenario", "LumpedHeating::constantPower", "--rtol", "1e-9",
             "--atol", "1e-11", "--out", str(stem)],
            check=True,
        )
        with stem.with_suffix(".csv").open(newline="", encoding="utf-8") as stream:
            rows = list(csv.DictReader(stream))
        if len(rows) != 21:
            raise ValueError(f"expected 21 samples, received {len(rows)}")
        conductance = 8.0 / 190.0
        for index, row in enumerate(rows):
            time = index * 0.5
            expected = 298.15 + 80.0 / conductance * -math.expm1(-conductance * time / 18.0)
            actual_time = float(row["t"])
            actual = float(row["thermalMass.T"])
            if not math.isclose(actual_time, time, abs_tol=1e-12):
                raise ValueError(f"sample {index} was taken at {actual_time} s, expected {time} s")
            if not math.isclose(actual, expected, rel_tol=0.0, abs_tol=2e-6):
                raise ValueError(f"at {time} s: {actual} K, expected {expected} K")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "run42")
