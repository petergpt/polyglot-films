#!/usr/bin/env python3
"""Render every short, or only the source films used in one edit."""
import argparse
import json
import subprocess
import sys
from edl import ROOT, edit, identify, studio

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    choice = parser.add_mutually_exclusive_group(required=True)
    choice.add_argument("--sheet", help="Edit list such as relay/cut.json")
    choice.add_argument("--all", action="store_true", help="Render the entire gallery")
    parser.add_argument("--prints", action="store_true", help="Also expose native 4K stills")
    parser.add_argument("--force", action="store_true", help="Replace existing outputs")
    parser.add_argument("--list", action="store_true", help="Print the selected IDs and exit")
    args = parser.parse_args()
    if args.sheet:
        keys = list(dict.fromkeys(cut["key"] for cut in edit(args.sheet)))
    else:
        keys = list(json.loads((ROOT / "index.json").read_text())["films"])
    if args.list:
        print(*keys, sep="\n")
        return

    def run(script, *options):
        cmd = [sys.executable, "-B", str(ROOT / "tools" / script), *options]
        if args.force:
            cmd.append("--force")
        subprocess.run(cmd, cwd=ROOT, check=True)

    built = set()
    for key in keys:
        lang, _ = identify(key)
        movie = ROOT / "films" / (key + ".mp4")
        record = ROOT / "review" / "prints" / (key + ".json")
        if args.force or not movie.is_file() or args.prints:
            if lang not in built and (studio(lang) / "build").is_file():
                subprocess.run(["./build"], cwd=studio(lang), check=True)
                built.add(lang)
        if args.force or not movie.is_file():
            run("expose.py", key)
        elif not record.is_file():
            raise SystemExit(f"{key} already exists without a record. Use --force to rebuild.")
        if args.prints:
            run("prints.py", "--device", "all", key)

if __name__ == "__main__":
    main()
