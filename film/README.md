# Twenty-Five Ways

[![Twenty-Five Ways](../docs/cover.jpg)](https://github.com/petergpt/polyglot-films/releases/download/v1.1.1/Twenty-Five-Ways-4K.mp4)

[4K film](https://github.com/petergpt/polyglot-films/releases/download/v1.1.1/Twenty-Five-Ways-4K.mp4) · [Subtitles](Twenty-Five%20Ways.srt) · [22.5-second frontier film](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/Pareto-4K.mp4)

Twenty-Five Ways runs 5:29 at 24 frames per second in 4K, with optional English subtitles and 16 chapter markers. The narration uses OpenAI’s Cedar AI voice. The pictures, score and effects were made in code.

One pelican becomes 25. GPT-6.3 Astra wrote all 25 pelican programs in Codex with reasoning set to Persistent. The [coding credits](../data/README.md#who-wrote-the-code) cover all 150 films. The first chart arrives at 0:18. The same 25 points move from AI cost to render time, authoring time and source lines while their blind scores stay fixed. At 1:43 the film starts taking the renderers apart. The last comparison shows what happens to the ranking when the pelican leaves.

## Reproduce the cut

Extract the [study archives from v1.0.0](https://github.com/petergpt/polyglot-films/releases/tag/v1.0.0) and [film inputs from v1.1.0](https://github.com/petergpt/polyglot-films/releases/download/v1.1.0/film-inputs.zip) at the repository root so the folders merge.

| Archive | Extracts to | Purpose |
| --- | --- | --- |
| `study-06.zip` | `masters/study/` | The 25 original 4K pelican entries. Enough for the Pareto short. |
| `study-01.zip` through `study-05.zip` | `masters/study/` | The other 125 original HD entries. |
| `film-inputs.zip` | `film/inputs/` and `film/voice/` | Nine extra picture sources and 15 voice takes used in the cut. |

The film editor targets Apple silicon and macOS. Install Apple Clang with C++20, the system Core Graphics, Core Text and Core Foundation frameworks, pkg-config, Cairo with Quartz, FFmpeg with libx264, libavformat, libavcodec, libavutil and libswscale, and Python 3.11+ with NumPy. No speech account or model connection is needed. Use a working copy. Reprinting replaces the destination.

```sh
cd film
python3 -B verify.py --frontier-only
bash frontier/print.sh
```

The short reads native frames 45–104 from each of the nine frontier films in ascending cost order. Graphics run at 48 fps, footage at 24. The nine points use all six films per approach. The right side always shows the pelican.

```sh
python3 -B verify.py
bash src/print.sh --study
bash src/print.sh
bash src/cover.sh
```

The small study goes to `build/study.mp4`. The full print goes to `Twenty-Five Ways.mp4`. To try the editor without the full 150 masters, install the explorer’s `media/` at the repository root, extract `film-inputs.zip` and run `SCREENING_COPIES=1 bash src/print.sh --study`. This uses smaller pictures where full-size masters are missing.

## How the film is built

* [The edit](src/edit.json) holds the spoken text, recorded takes, cuts and captions. [clock.py](src/clock.py) aligns them on a 24 fps timeline. [music.cpp](src/music.cpp) builds the stereo soundtrack. [film.cpp](src/film.cpp) directs the picture.
* [facts.py](src/facts.py) checks the on-screen figures against the public tables, including the order of five anonymous entries on the voting screen. [graphs.hpp](src/graphs.hpp) moves the 25 points and recomputes each frontier at full precision. The time axis doubles at each tick on the render chart. To refit the labels after a font or data change, run `build/film --measure | node src/labels.cjs` and rebuild.
* [The JavaScript experiment](src/visibility.py) switches off the camera depth test while leaving the shadow pass alone. [The feather mask](src/wing.py) marks where the far wing would show through the bird. The control, variant and sample hashes are in [visibility.json](evidence/visibility.json).
* [The Java timing test](src/runtime.py) runs the same compiled Java program on one 4K pelican frame, with the runtime compiler enabled and disabled. The medians were 1.11 and 54.77 seconds. All six raw RGB outputs matched. [Measurements and hashes](evidence/runtime.json) include a separate trace confirming that the virtual machine compiled the triangle routine. The film holds on the corresponding frame of the study master.
* [The SQL query](../comparison/pair/studios/sql-06/scene.sql) computes the position of a fixed [foot drawing](evidence/foot.svg). [pedal.json](evidence/pedal.json) contains all 144 placements and the finer samples used for the close view. At three instants the re-created frames matched the production RGB exactly.
* [triangles.py](src/triangles.py) highlights the edges processed by the TypeScript entry’s C++ renderer. The [compiler experiment](src/test.py) rebuilt the C++ pelican from a 68,137-line assembly listing. All 144 raw frames and the encoded movie matched. The separate encoder test is available in the same script.
* [Rust](src/borrows.py), [Three.js](orbit/orbit.py), [Blender](mesh/model.py) and [PyTorch](src/lens.py) have separate demonstration programs. These extra views were made for the explanation and were excluded from voting.

The scripts in [src](src/) that rerender demonstrations require the appropriate [studio dependencies](../comparison/README.md). Run experiments in a separate copy. Some scripts write their own evidence or refuse to overwrite existing files. The main editor reads the already rendered demonstrations by their short names in [inputs.json](inputs.json).

To repeat the one-frame Java test, put a HotSpot JDK on your path and run `python3 src/runtime.py` from this folder. The test uses OpenJDK 17 here. Each measurement starts a fresh JVM and runs through exit, including startup and the RGB output pipe. The three pairs alternate which mode runs first. Compiling the source to bytecode, hashing and movie encoding are outside this timer. The timings illustrate a single frame on one machine. They do not enter the six-film averages.

## Verification

Run `bash src/build.sh` and `bash frontier/build.sh` before `python3 -B verify.py --samples`. The release rebuild matched the original editor on 17 raw 3840 × 2160 BGRA frames across the 16 chapters, including the model credit, and one frame from each of the nine frontier stops. Both full stereo PCM mixes also matched. [Reference checksums](evidence/rebuild.json) are from this production environment. Fonts, rasterisation, codecs and compilers can change exact bytes on another machine. The sampled check does not establish full-film byte identity. The 1.1.1 master updates the opening credit. We re-encoded frames 95 through 237, counting from zero, and copied all other picture packets, the complete soundtrack and the subtitles from 1.1.0. The print script renders every frame from source.
