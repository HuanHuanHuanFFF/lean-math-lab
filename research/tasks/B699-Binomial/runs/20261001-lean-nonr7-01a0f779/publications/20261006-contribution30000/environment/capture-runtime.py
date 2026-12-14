"""Capture Lake's resolved paths for an equivalent lower-overhead Lean entry."""
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

workspace = Path.cwd().resolve()
toolchain = Path(sys.argv[1]).resolve()
receipt = Path(sys.argv[2]).resolve()
record = {"capturedAt": datetime.now(timezone.utc).isoformat(),
          "captureMethod": "executed via the fixed workspace's lake env",
          "workspace": str(workspace), "toolchain": str(toolchain),
          "leanExe": str(toolchain / "bin/lean.exe"),
          "lakeExe": str(toolchain / "bin/lake.exe"),
          "independentLeanSources": True,
          "fullFormalConjecturesBuild": False, "dockerSandboxVerified": False}
for key in ("LEAN_PATH", "LEAN_SRC_PATH"):
    raw = os.environ.get(key)
    if raw is None:
        raise RuntimeError(f"Lake did not set {key}")
    paths = [str(Path(value).resolve()) for value in raw.split(os.pathsep) if value]
    allowed = (str(workspace).lower(), str(toolchain).lower())
    assert all(path.lower().startswith(allowed) for path in paths), paths
    record[key] = os.pathsep.join(paths)
    record[key + "_entries"] = paths
record["leanVersion"] = subprocess.check_output([record["leanExe"], "--version"], text=True).strip()
record["leanExecutableSha256"] = hashlib.sha256(Path(record["leanExe"]).read_bytes()).hexdigest()
record["lakeExecutableSha256"] = hashlib.sha256(Path(record["lakeExe"]).read_bytes()).hexdigest()
receipt.write_text(json.dumps(record, indent=2) + "\n", encoding="utf-8")
print(json.dumps({"leanPathEntries": len(record["LEAN_PATH_entries"]),
                  "sourcePathEntries": len(record["LEAN_SRC_PATH_entries"]),
                  "leanVersion": record["leanVersion"]}))
