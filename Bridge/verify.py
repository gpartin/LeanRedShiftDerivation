"""Verify the downstream comparison against the locked shared action."""
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parent
lake = ["lake"]
if (root / ".lake/package-overrides.json").is_file():
    lake.append("--packages=.lake/package-overrides.json")
subprocess.run(lake + ["build", "ClockBridge"], cwd=root, check=True)
subprocess.run(lake + ["env", "lean", "Audit.lean"], cwd=root, check=True)
print("CLOCK_BRIDGE_VERIFICATION_PASS")
