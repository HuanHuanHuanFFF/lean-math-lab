#!/usr/bin/env python3
"""Search the UTF-8 result catalog. No third-party dependencies."""
import argparse
import json
from pathlib import Path

def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("query", nargs="*", help="all query words must match")
    for key in ("field", "kind", "task"):
        cli.add_argument("--" + key, default="", help="case-insensitive substring")
    cli.add_argument("--json", action="store_true", help="emit matching JSONL records")
    args = cli.parse_args()
    terms = " ".join(args.query).casefold().split()
    path = Path(__file__).resolve().parents[1] / "catalog" / "results.jsonl"
    with path.open(encoding="utf8") as stream:
        for line in stream:
            record = json.loads(line)
            if any(getattr(args, k).casefold() not in record[k].casefold()
                   for k in ("field", "kind", "task")):
                continue
            text = " ".join(record[k] for k in
                ("title", "zh", "terms", "summary", "field", "kind", "task")).casefold()
            if all(word in text for word in terms):
                print(line.rstrip() if args.json else
                      f"{record['path']}  {record['zh']} · {record['title']} [{record['kind']}]")
if __name__ == "__main__":
    main()
