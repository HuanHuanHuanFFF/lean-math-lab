"""Restore the ignored September 2026 references; never execute downloaded code.

Run python scripts/restore-bounty-references.py --fetch after cloning.
Without --fetch, only verify local files. Use --render with Poppler's
pdftoppm to recreate the page image if missing. A render can vary by version.
"""
import argparse
import hashlib
from pathlib import Path
import subprocess
import tempfile
import urllib.request

root = Path(__file__).resolve().parents[1]
sources = root / "research/tasks/B677-Lcm/runs/20260908-interval-lcm-f0a6539/explorer/sources"
platform = root / "research/shared/20260908-environment-publication-f0a6539/platform-20260908"
pdf = sources / "dusart-2018-explicit-estimates.pdf"
page = sources / "dusart-p242.png"
entries = [
    (pdf, "https://piyanit.nl/wp-content/uploads/2020/10/art_10.1007_s11139-016-9839-4.pdf",
     "fcd7cd1f7afcec97f6c73a2cbc540f7a56f0425987fa261c9f0d4925c2b31ebc"),
    (sources / "dusart-2018-correctif.pdf",
     "https://www.unilim.fr/pages_perso/pierre.dusart/Recherche/correctif_RJ.pdf",
     "bcd8b9868b6b2b4e28e332e54ef56967c35df2670ba7dd7e8e4b61410ce74d5d"),
    (platform / "pin_dependencies.sh",
     "https://raw.githubusercontent.com/conjectures-io/conjectures-validator/0a5d7cb7e0cabda68ec7afa0bcda52e408997061/scripts/pin_dependencies.sh",
     "c34a329ad79bdec855dfd6960c8b0263532bb5965d15140aa28d0191d7e28c90"),
]


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fetch", action="store_true")
    parser.add_argument("--render", action="store_true")
    args = parser.parse_args()
    failures = 0
    for path, url, expected in entries:
        try:
            if not path.exists() and args.fetch:
                with urllib.request.urlopen(url, timeout=30) as response:
                    data = response.read(2_000_000)
                if digest(data) != expected:
                    raise ValueError("upstream bytes changed; download discarded")
                with path.open("xb") as output:
                    output.write(data)
            if digest(path.read_bytes()) != expected:
                raise ValueError("local hash mismatch; original preserved")
            print("OK", path.name)
        except (OSError, ValueError) as exc:
            failures += 1
            print("FAIL", path.name, exc)
    if not page.exists() and args.render and pdf.is_file() and digest(pdf.read_bytes()) == entries[0][2]:
        with tempfile.TemporaryDirectory() as work:
            prefix = Path(work) / "page"
            subprocess.run(["pdftoppm", "-png", "-singlefile", "-f", "16", "-l", "16",
                            "-scale-to", "1600", str(pdf), str(prefix)], check=True)
            with page.open("xb") as output:
                output.write(prefix.with_suffix(".png").read_bytes())
    if page.exists() and digest(page.read_bytes()) == "29e78916ff3251ca1cc5b6a4577eb7cd89c5c926c4fc5b3a265b4f55d7c17ff7":
        print("OK", page.name)
    else:
        print("Original p.242 image missing or different. See PDF page 16.")
        failures += 1
    return int(bool(failures))


if __name__ == "__main__":
    raise SystemExit(main())
