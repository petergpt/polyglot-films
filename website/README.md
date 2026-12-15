# Film explorer

The player runs as a static site. Video and posters load on demand. Select a language to watch a film and read the code in the same view. The offline build contains the 450 shorts and 833 source files. The figures come from the public CSVs.

[![Cost per film vs. quality with scores from blind AI judging](../docs/cost-vs-quality.png)](https://github.com/petergpt/polyglot-films/releases/download/v1.3.0/polyglot-explorer.zip)

## Try it without building

Extract [polyglot-explorer.zip](https://github.com/petergpt/polyglot-films/releases/download/v1.3.0/polyglot-explorer.zip) and open `index.html` in the extracted directory. No installation or account is needed. External links lead to the public source and downloads.

* **Results** starts with mean AI cost per film and mean quality over six scenes. Four AI judges scored each film blind. Use the controls under the axis to switch to render time, AI time, lines or tokens. Use the scene menu for one brief or totals. Select a point to see the corresponding film and the roles of the scene code and renderer. Select that credit for the details.
* **Rankings** sorts in either direction. On small screens the last column’s menu also changes the chart. **Ratings** opens the four ballots. **All-round** lets you adjust the weight given to cost and render time. Set both weights to zero for quality alone.
* **Compare** synchronises two versions of the same scene. Choose **All 25** to see the whole set. **Hide names** hides the credits, symbols and source until you vote or reveal the pair. Your vote stays on your device. Space toggles playback and the arrows step through frames.
* **Films** opens a globe of 300 original animations. Pick a language to replace the globe with one player and 15 thumbnails. Use the arrows or choose a film directly. The play button between the arrows runs the whole set. **Details** shows the technique and coding credit. **Index** offers search and sorting. The gallery honours reduced motion.
* **Watch** opens the explainer. The frontier video and four creative films, including two cuts of *Air Mail*, are in the same player. Some clips include flashes and fast motion.

## Read the films

| [ARM64 assembly and C++](../comparison/pelican/arm64/) | [Go](../comparison/pelican/go/) |
|---|---|
| ![Pelican animated in assembly and rendered in C++](../docs/frames/pelican-arm64.jpg) | ![Pelican animated and rendered in Go](../docs/frames/pelican-go.jpg) |
| Assembly controls the movement. C++ draws the frames. | Go controls the movement and draws the frames. |

Choose **Code** to read a program while its film plays. The filename menu includes the supporting files. Line counts by file type describe the film, while the count by the filename covers that file alone. Shared libraries appear under **Studio files**. For SQL and Three.js the viewer also measures drawing or shader text embedded inside another language. The controls wrap lines, copy the file or open it on GitHub.

**Tokens** uses millions. Select a token count for fresh input, cache reads, cache writes and output, alongside estimated cost. Each read counts again. Reasoning is included in output once. CSVs keep exact counts.

**About the study** shows how SQL moves the pedal and how leaving out one brief changes the ranking. **Data** opens the tables and a 2400 × 1600 download of your current chart.

## Rebuild the site

Use Python 3.11 or newer. Copy the explorer ZIP’s `media` folder to the root of your clone, or use `--media` to point to that folder. Run from the repository root.

```sh
python3 -B tools/site.py
python3 -B tools/preview.py --port 8134
```

Open [the preview](http://127.0.0.1:8134/) or use any static web server that supports MP4 byte ranges. A different port works if 8134 is taken. The entire `dist/` directory can move as a unit. Use `--hardlink` to save space on the same disk with read-only source media. The `--partial` flag is for development while renders are missing.

For a static host with a small per-file limit, build into an empty folder with `python3 -B tools/site.py --stream --out dist-web`. This mode uses FFmpeg and ffprobe to split the explainer into short HLS segments without re-encoding. Other films remain single MP4s. Serve over HTTP or HTTPS with the standard file types for `.m3u8`, `.m4s` and `.mp4`. Browsers use native HLS or MediaSource, with a complete in-memory download as a last resort. For offline use, leave off `--stream`.

To check and archive a complete offline build, run `python3 -B tools/pack.py dist`. It verifies all 1,473 files as it builds `polyglot-explorer.zip`.

## Rebuild the media

If you already have the explorer ZIP, you can skip this step. To produce smaller screening copies directly from the original films, install FFmpeg and ffprobe with libx264, then extract the numbered [study and gallery archives](https://github.com/petergpt/polyglot-films/releases/tag/v1.0.0) at the repository root. Use [Twenty-Five Ways from v1.1.1](https://github.com/petergpt/polyglot-films/releases/download/v1.1.1/Twenty-Five-Ways-4K.mp4) with the six other 4K edits from v1.0.0. Place the seven cuts in `masters/cinema` under their release names, or supply their directory with `--cuts`. You only need the inputs for the item you choose.

```sh
python3 -B tools/media.py study/cpp-06
python3 -B tools/media.py wall/6
python3 -B tools/media.py gallery/c-01
python3 -B tools/media.py cinema/pareto
```

For the complete player, run `python3 -B tools/media.py all`, `python3 -B tools/languages.py` and `python3 -B tools/site.py` in that order. You can also request a section such as `study`, `gallery`, `wall` or `cinema`. Existing screenings are skipped unless you add `--replace`. A full pass reads all the source movies, including the 4K cuts. It saves only compressed output. The largest grid uses about 570 MiB of RAM plus decoder memory.

The globe samples one 20 × 15 movie. The language view uses one sharper movie per language, so a screen of 15 moving films needs only one decoder. `tools/languages.py` builds these sheets from the 300 smaller screening copies. If you are upgrading an older media folder, run that command before building the site. Without the sheets, the language views reuse the lower-resolution mosaic. The offline ZIP builder requires all 20 sheets.

The wall builder reads each master in turn and arranges the tiles using [the six layouts](wall.json) and [gallery order](mosaic.json). The published screens used intermediate montages. Expect the same framing and film order with small differences in scaling, compression and poster selection. Use the released ZIP for the exact screening files.

To rebuild the illustrated [results](../docs/results.md) and [gallery](../docs/gallery.md) from the supplied posters, install Pillow and run `python3 -B tools/index.py`. The `--check` option verifies the text and all 450 source links without Pillow or film downloads.

To regenerate the motion study in the project README, install FFmpeg and the WebP command-line utilities and run `python3 -B tools/teaser.py`. See [the film editor](../film/) for full-resolution inputs and production cuts.

## Example routes

| Hash after the page URL | View |
| --- | --- |
| `#compare/pelican/sql+blender` | Two ways to draw the bicycle |
| `#compare/pelican/blind` | Fresh anonymous pair |
| `#compare/pelican/cpp+rust/all` | All 25 riders |
| `#results/0/three/estimated_usd/mean` | Six-film average with Three.js selected |
| `#results/0/rust/estimated_usd/mean/0/0` | Adjustable ranking with no cost or time penalty |
| `#results/0/rust/tokens/mean` | Mean tokens per film with Rust selected |
| `#films` | Interactive globe with 20 languages |
| `#gallery/cpp/01` | A Wish Takes Flight with its C++ source |
| `#compare/pelican/sql+blender/code` | SQL and Blender with both programs open |
| `#results/0/rust/tokens/mean/code/6` | Token costs and the Rust pelican program |
| `#gallery/cpp` | All 15 C++ originals in motion |
| `#gallery/drift` | Floating film thumbnails |
| `#gallery/bubbles` | Circular previews |
| `#gallery/bubbles/cpp` | The C++ set in Bubbles |
| `#gallery/index` | Searchable language index |
| `#features` | The seven longer edits |
| `#gallery/wall` | The original 300 films at once |
| `#cinema/explainer/3` | Quality and render time |
| `#cinema/explainer/12` | The SQL chapter |
| `#method/sql` | Live SQL drawing demonstration |
| `#downloads` | Data files |

The offline build has no embedded publication credentials or host settings. When hosting, serve the site at a stable path and use HTTPS. Keep `data.js`, `source/`, all caption files and `media/` beside `index.html`.
