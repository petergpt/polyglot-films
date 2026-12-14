# Polyglot gallery

Twenty languages, fifteen silent films each. A short runs for six seconds at 24 fps. Three edits cut these films to original music. [Air Mail](outward/) adds twenty new scenes.

[Browse all 300 pictures and open their programs](../docs/gallery.md) or [find a film in the index](index.json) by its ID. For example, [`python-02`](studios/python/wing.py) draws a butterfly wing. Its [studio](studios/python/) contains the optics, launcher and `catalog.json` with suggested poster frames. All index paths start here. The `films` and `worlds` entries give a main source file, its physical line count and the folder containing the rest of the renderer. Studio totals include shared code, launchers, comments and blank lines. They exclude notes and manifests.

## What we checked

[replays.csv](replays.csv) links the 300 HD movies to their checksums and two decoded-source samples each. The raw digest covers packed RGB24 for the two consecutive frames starting at `first`, before encoding. The luma error is the maximum coarse mean absolute difference between an uncompressed frame and its encoded equivalent in the production replay. The nine entries marked `rerendered` had incomplete render-time provenance. Running the packaged programs for those samples reproduced the original raw hashes for all 18 frames. The historical provenance fields remain unchanged.

## Make one picture

Run these commands from this folder with Node.js 24 and FFmpeg installed. The [dragon](studios/typescript/shot15.ts) needs no extra packages.

```sh
./studios/typescript/render 15 960 540 130 1 144 |
  ffmpeg -v error -f rawvideo -pixel_format rgb24 -video_size 960x540 \
    -i - -frames:v 1 -update 1 dragon.png
```

Each studio accepts `./render ID WIDTH HEIGHT FIRST COUNT TOTAL`. Run `./build` in that studio first if present. IDs run from 1 to 15. Frames start at zero. Keep `TOTAL` at 144 to sample part of a full film. The stream contains top-down RGB24 pixels, three bytes each. Use 16∶9 dimensions.

## Make a film

Use Python 3.11 or newer, NumPy, Pillow, FFmpeg with libx264 and FFprobe. Install the chosen studio’s tools from the table below. The Python example needs only the common dependencies.

```sh
python3 -m venv .venv
. .venv/bin/activate
python3 -m pip install numpy pillow
python3 -B tools/expose.py python-02 --build
python3 -B tools/prints.py python-02
```

The first render writes `films/python-02.mp4` at 1920 × 1080, a poster and a thumbnail. The second draws a fresh 4K still in `prints/`. For GPU studios add `--device all` to `prints.py`. Keep `review/` for the checks used by later stages. Use `--force` to replace existing renders after an edit.

For a small contact sheet, run `(cd studios/python && python3 -B ../../tools/proof.py 2 -w 480 -n 6)`. For all 300 films, `python3 -B tools/batch.py --all --prints` needs all the toolchains, substantial rendering time and several GB of storage. Use `--list` to see the selection first.

## Build the scored edits

| Film | Duration | Picture | Sound |
|---|---:|---|---|
| [Glasshouse](music/) | 80 s | [Cut list](music/cut.json) | [C++ instruments](music/Glasshouse.cpp) and [effects](music/Foley.hpp) |
| [Cloudburst](sound/) | 80 s | [Cuts and crop windows](sound/cut.json) | [JavaScript score](sound/Cloudburst.cjs) |
| [Relay](relay/) | 120 s | [Twenty complete films](relay/cut.json) | [Twenty players](relay/parts.json) and a [Python mix](relay/mix.py) |
| [Air Mail](outward/) | 80 s loop or 84 s cinema cut | [Nested camera moves](outward/route.json) | [Tcl score and C synthesiser](outward/conductor/) |

**Glasshouse and Cloudburst.** Build either soundtrack with `./music/build` for Glasshouse or `node sound/Cloudburst.cjs` for Cloudburst. The commands below render directly from the scene code. For Cloudburst change the first line to `sheet=sound/cut.json`. `tools/edl.py` lists the source frames in each cut. Glasshouse uses the output name `Showreel`.

```sh
sheet=music/cut.json
python3 -B tools/edl.py "$sheet"
python3 -B tools/master.py render --sheet "$sheet" --device all --build
python3 -B tools/master.py join --sheet "$sheet"
python3 -B tools/finish.py --sheet "$sheet"
```

For a 960-pixel preview from HD movies, run `python3 -B tools/batch.py --sheet "$sheet"` followed by `python3 -B tools/preview.py "$sheet"` with the soundtrack built.

**Relay.** Each player provides a melody, sound effects and a single note. The film joins the twenty original 4K selections without re-encoding their pictures. The first two commands make the HD references, native stills and 4K films.

```sh
python3 -B tools/batch.py --sheet relay/cut.json --prints
python3 -B tools/ultra.py --device all --build
python3 -B relay/players.py
python3 -B relay/mix.py
python3 -B tools/master.py join --sheet relay/cut.json
python3 -B tools/finish.py --sheet relay/cut.json --poster 2375
```

**Air Mail.** Start with `python3 -B outward/render.py -w 480` for a small loop, then `python3 -B tools/ending.py -w 480` for the [alternate lens](cinema/glsl/) and [musical ending](cinema/coda.tcl). For the full versions run `python3 -B outward/render.py -w 3840 --hd` and `python3 -B tools/ending.py -w 3840`. The [route notes](outward/README.md) explain how to work on a single transition. The compositor uses C++17 and the music uses Tcl, Bash and a C compiler.

## Studio guide

The complete set targets Apple silicon macOS. OpenGL, OpenCL and Metal require graphics device access. Several studios use a separate host or drawing library. Compiler, device and encoder differences can affect the result. Install third-party dependencies separately. For the two JavaScript picture studios run `npm install --no-save @napi-rs/canvas@0.1.100` here. TypeScript and the JavaScript scores use Node.js alone.

| Studio | Tools and rendering | Code lines |
|---|---|---:|
| [ARM64 assembly](studios/arm64/) | Apple silicon, Apple Clang and NEON. Assembly kernels describe the surfaces and animation. A C renderer projects and shades their output. | 7,454 |
| [C](studios/c/) | Clang and the maths library. Procedural animal forms and surfaces. | 4,934 |
| [C++](studios/cpp/) | Clang++ with C++20. Staged characters and articulated geometry. | 5,980 |
| [Fortran](studios/fortran/) | GNU Fortran. Terrain, water, weather and atmospheric projection. | 4,649 |
| [GLSL](studios/glsl/) | C host with macOS OpenGL. Offscreen shaders render the scenes and optical passes. | 4,150 |
| [Go](studios/go/) | Go 1.23 or later. The landscape renderer uses the standard library. Set `GO` for a different compiler. | 4,581 |
| [Java](studios/java/) | JDK with `javac` and headless Java. Flight models, perspective and weather. | 4,974 |
| [JavaScript](studios/javascript/) | Node.js 24 with `@napi-rs/canvas`. JavaScript draws moving cities on canvas. | 4,677 |
| [Kotlin](studios/kotlin/) | JDK 25 and Gradle with Kotlin compiler jars. Set `KOTLIN_LIB` to the Gradle `lib` directory. | 5,104 |
| [Lua](studios/lua/) | Lua, pkg-config and a C compiler. Lua builds the marine subjects. A C host handles rasterisation and depth. | 4,849 |
| [Metal Shading Language](studios/metal/) | macOS Metal, Foundation and Clang. The Objective-C driver dispatches the compute kernels. | 3,648 |
| [Objective-C](studios/objc/) | Apple Clang with Foundation and ARC. Botanical geometry and optics. | 5,211 |
| [OpenCL C](studios/opencl/) | Clang and the macOS OpenCL framework. A C host dispatches the food and material kernels. | 2,852 |
| [Perl](studios/perl/) | System Perl with ExtUtils::Embed, C compiler, pkg-config and Cairo. Perl composes and animates the stories through a local drawing extension. | 4,977 |
| [PostScript](studios/postscript/) | Ghostscript with its bitrgb device. Each frame is a fresh PostScript page. | 3,241 |
| [Python](studios/python/) | Python 3 with NumPy and Pillow. Array operations, geometric fields and optical filtering. | 2,707 |
| [R](studios/r/) | Base R with headers and a C11 compiler. R computes the form, light, camera and motion. C draws the primitives. | 2,939 |
| [Ruby](studios/ruby/) | Ruby, C compiler, pkg-config and Cairo. Ruby builds the animated forms and sends drawing instructions through a local bridge. | 5,735 |
| [Swift](studios/swift/) | Apple Swift with Darwin and simd. Geometric optics, mechanical motion and materials. | 4,242 |
| [TypeScript](studios/typescript/) | Node.js 24 with native TypeScript support. A software renderer draws the miniatures. | 6,584 |
