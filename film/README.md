# Twenty-Five Ways

[![Twenty-Five Ways](../docs/cover.jpg)](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/Twenty-Five-Ways-4K.mp4)

[4K film](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/Twenty-Five-Ways-4K.mp4) · [Subtitles](Twenty-Five%20Ways.srt) · [22.5-second frontier film](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/Pareto-4K.mp4)

The explainer begins with one pelican and pulls back to all 25. The first five chapters cover the money, work and blind comparison. The remaining seven show how the programs turn a scene into pictures. The 4K movie runs 6:01 at 24 frames per second, with optional English subtitles and chapter markers. The narration is AI-generated speech using OpenAI’s Cedar voice. The score, effects and pictures were made in code.

## Reproduce the cut

Use the [release downloads](https://github.com/petergpt/polyglot-films/releases/tag/v1.0.0). Extract the archives at the repository root so the folders merge. The original media are separate from the source checkout.

| Archive | Extracts to | Purpose |
| --- | --- | --- |
| `study-06.zip` | `masters/study/` | The 25 original 4K pelican entries. Enough for the Pareto short. |
| `study-01.zip` through `study-05.zip` | `masters/study/` | The other 125 original HD entries. |
| `film-inputs.zip` | `film/inputs/` and `film/voice/` | Ten extra picture sources and the 19 original voice takes used in the cut. |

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

* [clock.py](src/clock.py) places the narration, pauses, subtitle cues and chapter boundaries on a shared clock. The [C++ opening line](src/cpp-opening.wav) replaces the first 3.3 seconds of take 07. It was recorded with the same AI voice to clarify the pronunciation. [music.cpp](src/music.cpp) builds the soundtrack. [film.cpp](src/film.cpp) directs the picture.
* [facts.py](src/facts.py) checks the on-screen measurements against the released tables, including the five anonymous films on the voting screen. It generates the C++ data tables for both edits.
* [The SQL query](../comparison/pair/studios/sql-06/scene.sql) computes the position of a fixed [foot drawing](evidence/foot.svg). [pedal.json](evidence/pedal.json) contains all 144 placements and the finer samples used for the close view. At three instants the re-created frames matched the production RGB exactly.
* [triangles.py](src/triangles.py) highlights the edges processed by the TypeScript entry’s C++ renderer. The [compiler experiment](src/test.py) rebuilt the C++ pelican from a 68,137-line assembly listing. All 144 raw frames and the encoded movie matched. Another run fed the first 48 frames from C++, 48 from Java and 48 from assembly into one encoder.
* [Rust](src/borrows.py), [Three.js](orbit/orbit.py), [Blender](mesh/model.py) and [PyTorch](src/lens.py) have separate demonstration programs. These extra views were made for the explanation and were excluded from voting.

The scripts in [src](src/) that rerender demonstrations require the appropriate [studio dependencies](../comparison/README.md). Run experiments in a separate copy. Some scripts write their own evidence or refuse to overwrite existing files. The main editor reads the already rendered demonstrations by their short names in [inputs.json](inputs.json).

## Verification

Run `bash src/build.sh` and `bash frontier/build.sh` before `python3 -B verify.py --samples`. The release rebuild matched the original editor on one raw 3840 × 2160 BGRA frame in each of the 12 chapters and each of the nine frontier stops. Both full stereo PCM mixes also matched. [Reference checksums](evidence/rebuild.json) are from this production environment. Fonts, rasterisation, codecs and compilers can change exact bytes on another machine. The sampled check does not establish full-film byte identity.
