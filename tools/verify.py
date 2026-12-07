"""Run every production verification script without requiring the game."""
from pathlib import Path
import os
import subprocess
import sys

root = Path(__file__).resolve().parent.parent
env = {**os.environ, "PYTHONIOENCODING": "utf-8"}
scripts = sorted(root.glob("verify_*.py"))
result = subprocess.run([sys.executable, str(root / "tools/build-task-data.py"), "--check"], cwd=root, env=env)
if result.returncode:
    raise SystemExit(result.returncode)
for script in scripts:
    result = subprocess.run([sys.executable, str(script)], cwd=root, env=env)
    if result.returncode:
        raise SystemExit(result.returncode)
result = subprocess.run([sys.executable, str(root / "tools/generate-guide.py"), "--check"], cwd=root, env=env)
if result.returncode:
    raise SystemExit(result.returncode)
print(f"All {len(scripts)} verification scripts and generated-guide checks passed.")
