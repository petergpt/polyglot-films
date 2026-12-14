# Six scenes, 25 implementations

Each [prompt](prompts/) has 25 interpretations. [films.json](films.json) maps all 150 film IDs to a scene number, language, prompt, main source file, related files and source folder. Paths start here in `comparison/`. Each film lasts six seconds at 24 fps. Scenes 1–5 are 1920 × 1080. Scene 6 is 3840 × 2160.

| Scene | Creative prompt | Example source |
| --- | --- | --- |
| 1 | [Courser](prompts/01-courser.txt) | [C](five/c/courser.c) |
| 2 | [Monsoon Matinee](prompts/02-monsoon-matinee.txt) | [C++](five/cpp/monsoon.cpp) |
| 3 | [Rain on a Butterfly](prompts/03-rain-on-a-butterfly.txt) | [Rust](engines/studios/rust-03/scene.rs) |
| 4 | [Offshore Wind](prompts/04-offshore-wind.txt) | [Blender](engines/studios/blender-04/scene.py) |
| 5 | [The Rose Court](prompts/05-the-rose-court.txt) | [Three.js](engines/studios/three-05/scene.js) |
| 6 | [Pelican Express](prompts/06-pelican-express.txt) | [SQL](pair/studios/sql-06/scene.sql) |

## Render a frame

Run these commands from this folder with Python 3.11 or later, Clang, Bash and FFmpeg on PATH. The first example needs no extra Python packages. Use a new output filename for each run.

```sh
python3 -B render.py c-01 --frame 72 --width 320 -o horse.png
python3 -B render.py javascript-06 --frame 84 --width 640 -o pelican.png
```

The second example needs Node.js. Replace the film ID with any key in `films.json`. Frames run from 0 through 143. Previews default to frame 72 and width 640. Use a multiple of 32 between 160 and the native width. Add `--final` for final sampling in the five engines that support it.

## Render a film

```sh
python3 -B render.py c-03 --movie --width 640 -o butterfly.mp4
python3 -B render.py cpp-06 --movie -o pelican.mp4
```

Movies use FFmpeg with libx264, 144 frames and no audio. Omit `--width` to use native resolution. The runner streams raw RGB to FFmpeg. Some full-size scenes take many minutes and substantial memory. Run one job at a time per studio. Each studio keeps replaceable build products in its own `.work/`. After editing a shared header, start with a fresh build directory. GPU, compiler, font, sampling and encoder differences can affect the result.

## Studios and dependencies

The original renderers target Apple silicon and macOS. On that platform the packaged launcher produced a 320 × 180 preview of frame 72 for each of the 150 comparison programs. See the [replay check](#replay-a-frame). Install only the tools for the studio you want. No downloaded art, models, fonts or footage are needed.

* `five/` holds the first five scenes together for each of the original 20 languages. `pelican/` holds their separate sixth scenes. Each studio has text scripts named `build` and `render`. Run them from the studio directory with `sh build` and `bash render SCENE WIDTH HEIGHT FIRST COUNT 144`. Standard output is packed RGB24, top to bottom.
* `engines/studios/` has six scenes each for Rust, Three.js and Blender. `pair/studios/` holds the six SQL and six PyTorch scenes. These drivers require Pillow. The common command above handles their different source interfaces.

| Studio | Tools beyond Python, Bash and FFmpeg |
| --- | --- |
| C, C++ | Clang and Clang++ with C++20 support |
| ARM64, Objective-C | Apple development tools, pkg-config, Cairo and Apple silicon |
| GLSL, Metal, OpenCL | Apple development tools and a compatible GPU with the corresponding macOS framework |
| Swift | Swift compiler and Apple SDK |
| Fortran, Go | gfortran or a recent Go toolchain, respectively |
| Java, Kotlin | JDK 21 or newer. Kotlin also needs `kotlinc` 2.3 or compatible, targeting JVM 17 |
| JavaScript, TypeScript | Node.js 24. For scenes 1–5 run `npm --prefix five install` for `@napi-rs/canvas`. TypeScript scene 6 also needs Clang++ |
| Lua, R, Perl, Ruby | Corresponding language runtime, Clang/Clang++, pkg-config and Cairo. Lua and R require development headers. Ruby requires Fiddle |
| Python | NumPy and Pillow. Scenes 1–5 use Cairo, with optional `CAIRO_LIBRARY` for its shared library. Scene 6 uses Clang++ |
| PostScript | Ghostscript and Clang/Clang++ |
| Rust | Pillow and Rust 1.88 or compatible on PATH, standard library only |
| Three.js | Pillow, Node.js, Three.js 0.180, Playwright and Chromium with WebGL 2 |
| Blender | Pillow and Blender 5.2 with GPU access. Set `BLENDER` to your Blender launcher if it is outside PATH |
| SQL | Pillow, DuckDB 1.4.3 and resvg-py 0.5.0 |
| PyTorch | Pillow, NumPy and PyTorch 2.8 (CPU) |

## More examples

Use a Python 3.12 virtual environment for the pinned packages. Each block assumes the current directory is `comparison/`. The final block uses the same Python environment.

```sh
python3.12 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python -B render.py python-02 -o monsoon.png
.venv/bin/python -B render.py rust-03 -o scales.png
.venv/bin/python -B render.py blender-04 -o surf.png
```

```sh
npm --prefix engines install
engines/node_modules/.bin/playwright install chromium
.venv/bin/python -B render.py three-05 -o court.png
```

```sh
.venv/bin/python -m pip install -r pair/requirements.txt
.venv/bin/python -B render.py sql-02 -o street.png
.venv/bin/python -B render.py torch-06 -o rider.png
```

The Three.js driver serves JavaScript modules from disk in a headless browser. Set `TEST_BROWSER` to an existing compatible Chromium executable if necessary. Blender runs in background mode with a fresh scene. SQL draws SVG in memory. PyTorch writes CPU pixel tensors.

## Replay a frame

The [sample table](frame-checks.csv) records the SHA-256 of the 320 × 180 preview’s packed RGB24 bytes in row order. We ran one frame of every program from a fresh checkout, using the available compilers and rendering libraries. This check covers all 25 approaches and six briefs. Full-size movies were checked separately against their [master hashes](../data/masters.csv).

To compare a fresh preview with its saved digest, use a Python environment with Pillow and the studio dependencies. The second command also needs NumPy and the original film from `study-01.zip`.

```sh
python3 -B replay.py c-01
python3 -B replay.py c-01 --masters ../masters/study
```

The optional `--masters` comparison decodes the movie at three seconds and scales that frame to 320 × 180 using area averaging. Both images are then reduced to 40 × 24 with a box filter. `mean_error` is the mean absolute RGB difference on a 0–255 scale. `correlation` uses the flattened RGB values. Across 150 frames the median difference was 2.87 and the median correlation was 0.998.

These checks catch wrong scenes and large timing errors. A frame rendered at a different size can have thicker lines or different lighting samples. The largest difference was in the C horse’s glowing fibres. Renderer versions and hardware can also change individual pixels. Use `--strict` for a failing exit code when the preview digest changes. Use `--all` to test every studio, which requires all listed dependencies. The first Blender Cycles render can spend several minutes compiling Metal shaders.

## Reading the code

`source` is the main creative file. `files` lists the scene files and `folder` contains the remaining support code. The study’s `lines` field counts the entries in `countedFiles`. For the first 100 films, that is the final scene attribution, including the helpers assigned to the Go and Perl dancers. Code shared across scenes appears once at the studio level. The [file inventory](../data/files.csv) lists the full attribution and both original and release hashes. It includes the full studio for the next 20 pelican films and only the scene file for the last 30. These counts describe different units of work. The new renderer and installed libraries are excluded.

The repository license covers the supplied source. Compilers, runtimes, libraries, browser and encoder are installed separately under their own licenses.
