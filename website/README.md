# Film explorer

The player runs as a static site. Video and posters load on demand. The chart, table, gallery and film popups use the public CSVs. The **View code** button loads a single source file at a time from the local build.

[![A pair of pelicans in the film explorer](../docs/explorer.jpg)](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/polyglot-explorer.zip)

## Try it without building

Extract [polyglot-explorer.zip](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/polyglot-explorer.zip) and open `index.html` in the extracted directory. A local server also works. There is no account, analytics service, build framework or database to set up. External links lead to the public source and downloads.

* **Compare** synchronises two clips, or shows every version in a single moving grid. Click either film to pause. Press Space to play and the left or right arrow to step one frame. Hide names draws two fresh clips. Your choice stays in the page and never changes the original scores.
* **Results** lets you change the scene, horizontal axis or unit, then sort each column in either direction. Hover or select a dot to see the corresponding film. Open a row for its four ratings. **Adjust weights** lets you decide how many quality points you would trade for halving cost or render time. Set both to zero for pure quality, or use **Reset to study** to restore the published rule. Your settings travel in the URL.
* **Gallery** has the 300 earlier films, search, subject filters, language totals and a moving wall. Some sequences include bright flashes.
* **Cinema** includes the explainer, the frontier film and five scored edits. Select a chapter to jump to it. Subtitles identify the scores’ individual shots.
* **Method** shows the real SQL placements in sync with the foot, then lets you remove one brief from the quality ranking. The download section contains the underlying tables.

![Cost and quality chart with a moving preview and sortable rankings](../docs/rankings.jpg)

## Rebuild the site

Use Python 3.11 or newer. Copy the explorer ZIP’s `media` folder to the root of your clone, or use `--media` to point to that folder. Run from the repository root.

```sh
python3 -B tools/site.py
python3 -B tools/preview.py --port 8134
```

Open [the preview](http://127.0.0.1:8134/) or use any static web server that supports MP4 byte ranges. A different port works if 8134 is taken. The entire `dist/` directory can move as a unit. Use `--hardlink` to save space on the same disk with read-only source media. The `--partial` flag is for development while renders are missing.

For a static host with a small per-file limit, build into an empty folder with `python3 -B tools/site.py --stream --out dist-web`. This mode uses FFmpeg and ffprobe to split the explainer into short HLS segments without re-encoding. Other films remain single MP4s. Serve over HTTP or HTTPS with the standard file types for `.m3u8`, `.m4s` and `.mp4`. Browsers use native HLS or MediaSource, with a complete in-memory download as a last resort. For offline use, leave off `--stream`.

To check and archive a complete offline build, run `python3 -B tools/pack.py dist`. It verifies all 1,407 files as it builds `polyglot-explorer.zip`.

## Rebuild the media

If you already have the explorer ZIP, you can skip this step. To produce smaller screening copies directly from the original films, install FFmpeg and ffprobe with libx264, then extract the numbered [study and gallery archives](https://github.com/petergpt/polyglot-films/releases/tag/v1.0.0) at the repository root. Place the seven standalone 4K cuts in `masters/cinema` under their release names, or supply their directory with `--cuts`. You only need the inputs for the item you choose.

```sh
python3 -B tools/media.py study/cpp-06
python3 -B tools/media.py wall/6
python3 -B tools/media.py gallery/c-01
python3 -B tools/media.py cinema/pareto
```

For the complete player, run `python3 -B tools/media.py all`, then `python3 -B tools/site.py`. You can also request a section such as `study`, `gallery`, `wall` or `cinema`. Existing screenings are skipped unless you add `--replace`. A full pass reads all the source movies, including the 4K cuts. It saves only compressed output. The largest grid uses about 570 MiB of RAM plus decoder memory.

The new wall builder reads each master in turn and arranges the tiles using [the six layouts](wall.json) and [gallery order](mosaic.json). The published screens used intermediate montages. Expect the same framing and film order with small differences in scaling, compression and poster selection. Use the released ZIP for the exact screening files.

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
| `#gallery/wall` | The original 300 films at once |
| `#cinema/explainer/6` | The SQL chapter |
| `#downloads` | Data files |

The offline build has no embedded publication credentials or host settings. When hosting, serve the site at a stable path and use HTTPS. Keep `data.js`, `source/`, all caption files and `media/` beside `index.html`.
