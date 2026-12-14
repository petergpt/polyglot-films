# Film explorer

The player runs as a static site. Video and posters load on demand. Select a language to watch a film and read the code in the same view. The offline build contains the 450 shorts and 833 source files. The figures come from the public CSVs.

[![SQL and Blender with their films and source side by side](../docs/explorer.jpg)](https://github.com/petergpt/polyglot-films/releases/download/v1.2.2/polyglot-explorer.zip)

## Try it without building

Extract [polyglot-explorer.zip](https://github.com/petergpt/polyglot-films/releases/download/v1.2.2/polyglot-explorer.zip) and open `index.html` in the extracted directory. A local server also works. There is no account, analytics service, build framework or database to set up. External links lead to the public source and downloads.

* **Results** plots cost against blind quality. Each film’s score averages four independent AI ratings. Switch to render time, AI authoring time, lines or tokens. The default is the mean per film over six scenes. The credit beneath the preview follows the selected film and identifies its coding model and reasoning setting. The scene menu also lets you choose an individual film or six-film totals. The play icon beside the frontier opens the related film or chapter. Select the renderer credit under a pelican to see which parts of the work the coder and the drawing engine each handled. The link beside **Read the code** opens the related film chapter.
* **Rankings** sorts in both directions. On a phone, the last column’s menu changes the measure in the table and chart. Tap the arrow to reverse the sort. On wide screens, move the pointer down the rows to see each version at the same point on the page. Select a row to see its film and source. Choose **Ratings** to read the four ballots. **All-round** opens the weights for cost and render time. Set them to zero for blind quality alone. The URL preserves your weights.
* **Compare** plays two versions of the same scene in sync. The link beneath a preview brings that film into the pair. Choose **All 25** for the full grid. Click a film to pause. Press Space to play and the arrow keys to step through individual frames. **Code** shows both programs under the films. On narrow screens, switch between them using the two language names. **Hide names** draws a fresh pair and hides the source until you vote or reveal the names. Your vote stays on the device.
* **Tokens** uses millions throughout. Select a number for a breakdown of fresh input, cache reads, cache writes and output, with estimated cost alongside. Each read counts again. Output includes reasoning once. Select **Token breakdown** below the chart title to see the totals for all 25 versions. CSV files retain exact counts.
* **Films** groups the 300 originals by language. Drag to turn the globe or switch to Bubbles and Drift. Select a language to narrow the globe to 15 films. The strip below shows every film in the set. Switch layouts or shuffle while keeping that language selected. **Index** groups the films by language for search and sorting. The seven longer edits follow the gallery. Some films include flashes and rapid movement.

<p><img alt="Fifteen C++ films on a smaller globe, with a moving strip below" src="../docs/language-globe.jpg" width="49%"> <img alt="A Wish Takes Flight and its cost, source size, time and tokens" src="../docs/original-player.jpg" width="49%"></p>

Open a film and use the arrows to step through the set. Select the play button between them to run all 15. Choose **Details** for the technique and coding credit, or the token count for its cost breakdown. Select the language next to the film title to change sets. The program follows the film, below it on narrow screens and beside it on wide screens. The gallery honours reduced motion. Press **Space** on the canvas to pause, **J** to shuffle or **F** to expand. The arrow keys select a film and **Enter** opens it. With a language selected, use the arrows by its name to change languages. The **1**, **2** and **3** keys select Globe, Bubbles and Drift.

Use **Code** to show or hide the source while the film plays. Click the filename to choose another file when a project has several. The number beside the filename counts that file alone. The film statistics count all files assigned to the film. Shared libraries appear under **Studio files**. The controls wrap long lines, copy the file or open it on GitHub.

Open **About the study** for the SQL pedal demonstration or to see how omitting one brief changes the result. **Data** opens the original tables and a 2400 × 1600 download of the current chart, including the scene and metric you selected.

![Cost and blind quality, the Perl film and its source, and the sortable rankings](../docs/rankings.jpg)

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
