"""Render one comparison film or one frame from its editable source."""
import argparse
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parent
FILMS = json.loads((ROOT / "films.json").read_text(encoding="utf-8"))


def read_frames(key, spec, width, indices, final):
    folder = ROOT / spec["folder"]
    family = spec["folder"].split("/")[0]
    height = width * 9 // 16
    if family in ("five", "pelican"):
        env = dict(os.environ, PYTHON=sys.executable)
        subprocess.run(["sh", "build"], cwd=folder, env=env, check=True)
        args = [spec["scene"], width, height, indices[0], len(indices), 144]
        cmd = ["bash", "render", *map(str, args)]
        with subprocess.Popen(cmd, cwd=folder, stdout=subprocess.PIPE, env=env) as process:
            try:
                for index in indices:
                    raw = process.stdout.read(width * height * 3)
                    if len(raw) != width * height * 3:
                        raise RuntimeError(f"{key} returned an incomplete frame at {index}")
                    yield raw
                if process.stdout.read(1):
                    raise RuntimeError(f"{key} returned too many pixels")
                if process.wait() != 0:
                    raise RuntimeError(f"{key} renderer exited with {process.returncode}")
            finally:
                if process.poll() is None:
                    process.terminate()
        return

    path = ROOT / family / "tools" / "render.py"
    module = importlib.util.spec_from_file_location("renderer", path)
    driver = importlib.util.module_from_spec(module)
    module.loader.exec_module(driver)
    work = folder / ".work"
    work.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=work) as scratch:
        log = Path(scratch) / "output"
        # Limit GPU memory use on the long street shot. Time stays absolute.
        block = 36 if key == "blender-02" else len(indices)
        for start in range(0, len(indices), block):
            selected = indices[start:start + block]
            for _, image in driver.frames(folder, width, selected, final, log):
                if image.mode != "RGB" or image.size != (width, height):
                    raise RuntimeError("Unexpected renderer output")
                yield image.tobytes()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("id", help="film ID from films.json, for example c-01")
    parser.add_argument("-o", "--output", required=True, type=Path, help="new .png or .mp4 file")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--frame", type=int, default=72, help="zero-based frame, default 72")
    mode.add_argument("--movie", action="store_true", help="encode the full six seconds")
    parser.add_argument("--width", type=int, help="multiple of 32, up to the native width")
    parser.add_argument("--final", action="store_true", help="use final sampling for previews where supported")
    args = parser.parse_args()
    key, out = args.id, args.output
    if key not in FILMS:
        parser.error("unknown film ID, see films.json")
    expected = ".mp4" if args.movie else ".png"
    if out.suffix.lower() != expected or not out.parent.is_dir():
        parser.error(f"choose a file ending in {expected} in an existing folder")
    if out.exists():
        parser.error(f"{out} already exists")
    spec = FILMS[key]
    native = 3840 if spec["scene"] == 6 else 1920
    width = args.width if args.width is not None else (native if args.movie else 640)
    if not 160 <= width <= native or width % 32:
        parser.error(f"choose a width from 160 through {native} divisible by 32")
    if not 0 <= args.frame < 144:
        parser.error("frame must be in the range 0 to 143")
    if not shutil.which("ffmpeg"):
        parser.error("install FFmpeg on PATH")
    indices = range(144) if args.movie else [args.frame]
    for keyname in ("OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS", "MKL_NUM_THREADS",
                    "VECLIB_MAXIMUM_THREADS", "NUMEXPR_NUM_THREADS", "RAYON_NUM_THREADS"):
        os.environ[keyname] = "1"
    cmd = ["ffmpeg", "-nostdin", "-v", "error", "-n", "-filter_threads", "1",
           "-f", "rawvideo", "-pixel_format", "rgb24", "-video_size", f"{width}x{width*9//16}",
           "-framerate", "24", "-i", "pipe:0", "-an"]
    if args.movie:
        cmd += ["-vf", "scale=out_color_matrix=bt709:in_range=pc:out_range=tv:flags=accurate_rnd+full_chroma_inp+full_chroma_int+bicubic,format=yuv420p,setsar=1",
                "-c:v", "libx264", "-preset", "medium", "-crf", "14",
                "-maxrate", "82M" if width > 1920 else "28M",
                "-bufsize", "164M" if width > 1920 else "56M",
                "-g", "12", "-keyint_min", "12", "-sc_threshold", "0", "-bf", "2",
                "-colorspace", "bt709", "-color_trc", "bt709", "-color_primaries", "bt709",
                "-color_range", "tv", "-movflags", "+faststart"]
    else:
        cmd += ["-frames:v", "1", "-update", "1", "-c:v", "png"]
    with tempfile.TemporaryDirectory(dir=out.parent) as scratch:
        tmp = Path(scratch) / ("render" + expected)
        frames = read_frames(key, spec, width, indices, args.movie or args.final)
        with subprocess.Popen(cmd + ["-threads", "1", str(tmp)], stdin=subprocess.PIPE) as encoder:
            count = 0
            try:
                for raw in frames:
                    encoder.stdin.write(raw)
                    count += 1
                encoder.stdin.close()
                if encoder.wait() != 0 or count != len(indices):
                    raise RuntimeError("Incomplete export")
            finally:
                frames.close()
                if encoder.poll() is None:
                    encoder.terminate()
        # A link creates the destination only if no other process claimed it.
        os.link(tmp, out)
    print(out)


if __name__ == "__main__":
    main()
