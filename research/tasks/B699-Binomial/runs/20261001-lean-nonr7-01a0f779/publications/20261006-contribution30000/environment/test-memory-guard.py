"""Exercise the actual launcher with a bounded memory fixture, without Lean."""
import json
import os
from pathlib import Path
import subprocess
import sys

directory = Path(__file__).resolve().parent
task_root = Path(sys.argv[1]).resolve()
test_tag = sys.argv[2]
log = task_root / f"logs/{test_tag}.log"
receipt = directory / f"{test_tag}.json"
environment = os.environ.copy()
environment["B699_JOB_MEMORY_MB"] = "32"
environment["B699_RSS_LIMIT_MB"] = "64"
result = subprocess.run([sys.executable, str(directory / "run-observed.py"),
                         str(task_root), str(log), str(receipt), sys.executable,
                         str(directory / "memory-guard-fixture.py")], env=environment,
                        capture_output=True, text=True, check=False)
data = json.loads(receipt.read_text())
passed = result.returncode != 0 and data.get("hardMemoryEnforcement") == "windows-job-object"
passed = passed and data.get("jobMemoryLimitBytes") == 32 * 1024 * 1024
passed = passed and "allocated-48MiB" not in log.read_text()
print(json.dumps({"test": test_tag, "passed": passed, "launcherExit": result.returncode,
                  "peakObservedBytes": data["peakObservedProcessTreeWorkingSetBytes"],
                  "log": str(log), "receipt": str(receipt)}))
sys.exit(0 if passed else 1)
