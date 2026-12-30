#!/usr/bin/env python3
"""Regenerate the course assets, or verify them without changing the working tree."""
import argparse
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def generate(root):
    for script in sorted((root / "scripts").glob("build_*.py")):
        subprocess.run([sys.executable, "-B", str(script)], cwd=root, check=True)


def check():
    with tempfile.TemporaryDirectory() as temp:
        dest = Path(temp)
        shutil.copytree(ROOT / "scripts", dest / "scripts", ignore=shutil.ignore_patterns("__pycache__"))
        (dest / "themes").mkdir()
        shutil.copyfile(ROOT / "themes/belval-incident.typ", dest / "themes/belval-incident.typ")
        generate(dest)
        files = [p.relative_to(dest) for d in ("images", "data") for p in (dest/d).rglob("*")
                 if p.is_file()]
        changed = [p for p in sorted(files)
                   if not (ROOT/p).is_file() or (ROOT/p).read_bytes() != (dest/p).read_bytes()]
        if changed:
            for path in changed:
                print(f"Missing or stale asset: {path}", file=sys.stderr)
            raise SystemExit("Run python3 scripts/rebuild.py and inspect the changes.")
        print(f"Reproduced {len(files)} files byte for byte.", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="compare with a fresh build")
    if parser.parse_args().check:
        check()
    else:
        generate(ROOT)
    subprocess.run([sys.executable, "-B", "scripts/test_examples.py"], cwd=ROOT, check=True)
