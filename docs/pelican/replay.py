"""Render frame 72, omit the bird in the scene code, then put it back.

On Apple silicon, run python3 -B docs/pelican/replay.py from the project root.
The only movie inputs are the two published source directories.
"""
import argparse
import csv
from hashlib import sha256
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2] / "comparison"
CASES = {
    "r": ("rider.R", "  pelican(t,phase,view)", "raster.so"),
    "arm64": ("rider.S", "    bl pelican", "renderer.o"),
}
FRAME = 72
WIDTH, HEIGHT = 1280, 720


def digest(data):
    return sha256(data).hexdigest()


def save_png(path, rgb):
    subprocess.run([
        "ffmpeg", "-nostdin", "-v", "error", "-n", "-f", "rawvideo",
        "-s", f"{WIDTH}x{HEIGHT}", "-pix_fmt", "rgb24", "-i", "pipe:0",
        "-frames:v", "1", path,
    ], input=rgb, check=True)
    decoded = subprocess.check_output([
        "ffmpeg", "-nostdin", "-v", "error", "-i", path,
        "-f", "rawvideo", "-pix_fmt", "rgb24", "pipe:1",
    ])
    if decoded != rgb:
        raise RuntimeError(f"PNG changed the RGB values in {path.name}")


def test_case(name, reference, output, folder):
    filename, call, binary = CASES[name]
    source = ROOT / "pelican" / name
    for f in source.iterdir():
        if f.is_file() and not f.name.startswith("."):
            shutil.copyfile(f, folder / f.name)
    main = folder / filename
    original = main.read_text()
    if original.count(call + "\n") != 1:
        raise RuntimeError(f"Expected exactly one call in {filename}")
    variant = original.replace(call + "\n", "", 1)
    work = folder / ".work"
    work.mkdir()
    env = dict(os.environ, CLANG_MODULE_CACHE_PATH=str(work))

    def build(*args):
        subprocess.run(args, cwd=folder, env=env, check=True)

    # Compile C++ once per example. Only the assembly object is recompiled.
    compiler = ["clang++", "-march=native", "-std=c++17", "-O3",
                "-ffast-math", "-fno-exceptions", "-fno-rtti"]
    renderer = work / binary
    if name == "r":
        build("sh", "build")
    else:
        build(*compiler, "-c", "raster.cpp", "-o", renderer)
    fixed = renderer.read_bytes()

    def render(w, h):
        rgb = subprocess.check_output([
            "sh", "render", "6", str(w), str(h), str(FRAME), "1", "144",
        ], cwd=folder, env=env, timeout=180)
        if len(rgb) != w * h * 3 or renderer.read_bytes() != fixed:
            raise RuntimeError(f"Unexpected output size or changed renderer for {name}")
        return rgb

    record = {"file": filename, "line": original.splitlines().index(call) + 1,
              "removed": call.strip(), "frame": FRAME, "width": WIDTH, "height": HEIGHT,
              "renderer_source": digest((source / "raster.cpp").read_bytes())}
    for state, script in (("original", original), ("without", variant), ("restored", original)):
        main.write_text(script)
        if name == "arm64":
            build("clang", "-c", "rider.S", "-o", work / "rider.o")
            build(*compiler, renderer, work / "rider.o", "-o", work / "print")
        if state == "original":
            record["matches_320px_reference"] = digest(render(320, 180)) == reference
        rgb = render(WIDTH, HEIGHT)
        if state == "original":
            baseline = rgb
        elif (state == "restored") != (rgb == baseline):
            raise RuntimeError(f"Unexpected {state} frame for {name}")
        record[state] = digest(rgb)
        if state != "restored":
            save_png(output / f"{name}-{state}.png", rgb)
        print(name, state, record[state][:16], flush=True)
    return record


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, help="New directory for images and hashes")
    parser.add_argument("--strict", action="store_true", help="Check both recorded resolutions")
    args = parser.parse_args()
    if platform.system() != "Darwin" or platform.machine() != "arm64":
        parser.error("The ARM64 example requires an Apple silicon Mac.")
    if args.out:
        output = args.out.resolve()
        output.mkdir(parents=True, exist_ok=False)
    else:
        output = Path(tempfile.mkdtemp(prefix="pelican-"))
    print("Writing to", output, flush=True)
    with (ROOT / "frame-checks.csv").open() as file:
        refs = {row["film"]: row["rgb24_sha256"] for row in csv.DictReader(file)}
    records = {}
    for name in CASES:
        with tempfile.TemporaryDirectory() as tmp:
            records[name] = test_case(name, refs[name + "-06"], output, Path(tmp))
    (output / "frames.json").write_text(json.dumps(records, indent=2) + "\n")
    if args.strict:
        saved = json.loads(Path(__file__).with_name("frames.json").read_text())
        if records != saved or not all(r["matches_320px_reference"] for r in records.values()):
            raise SystemExit("The renderer stayed fixed, but the recorded hashes differ.")
    print("Both original frames were restored byte for byte.")


if __name__ == "__main__":
    main()
