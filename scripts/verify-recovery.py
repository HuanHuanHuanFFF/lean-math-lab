"""Offline verification of the research checkpoint. No toolchain needed."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def verify(path, digest):
    f = ROOT / path
    if not f.is_file() or hashlib.sha256(f.read_bytes()).hexdigest() != digest:
        raise SystemExit(f"Missing or changed: {path}")


def main():
    records = json.loads((ROOT / "RECOVERY.json").read_text(encoding="utf-8"))
    for name, digest in records["files"].items():
        verify(name, digest)
    print("Snapshot files verified:", len(records["files"]))
    if "b699" in records:
        impl = ROOT / records["b699"] / "implementation"
        manifest = json.loads((impl / "RETAINED-SOURCES.json").read_text(encoding="utf-8"))
        for group in ("finalArtifacts", "requiredSupportingSources"):
            for item in manifest[group]:
                verify(impl / item["path"], item["sha256"])
            print(group, len(manifest[group]))
        sources = {}
        for name in ("i11", "a151"):
            report = impl / "v2" / "analysis" / (name + "-slice.json")
            for item in json.loads(report.read_text(encoding="utf-8"))["sourceFiles"]:
                path, sha = item["path"], item["sha256"]
                if sources.setdefault(path, sha) != sha:
                    raise SystemExit(f"Inconsistent source: {path}")
        for path, digest in sources.items():
            verify(path, digest)
        print("Lean source inputs verified:", len(sources))
    print("File integrity only. No proof checks or benchmarks were run.")


if __name__ == "__main__":
    main()
