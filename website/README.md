# Film explorer

The player runs as a static site. Video and posters load on demand. The chart, table, gallery and film popups use the public CSVs. The **View code** button loads a single source file at a time from the local build.

## Try it without building

Extract [polyglot-explorer.zip](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/polyglot-explorer.zip) and open `index.html` in the extracted directory. A local server also works. There is no account, analytics service, build framework or database to set up. External links lead to the public source and downloads.

* **Compare** synchronises two clips, or shows every version in a single moving grid. Click either film to pause. Press Space to play and the left or right arrow to step one frame. Hide names draws two fresh clips. Your choice stays in the page and never changes the original scores.
* **Results** lets you change the scene, horizontal axis or unit, then sort each column in either direction. Hover or select a dot to see the corresponding film. Open a row for its four ratings.
* **Gallery** has the 300 earlier films, search, subject filters, language totals and a moving wall. Some sequences include bright flashes.
* **Cinema** includes the explainer, the frontier film and five scored edits. Select a chapter to jump to it. Subtitles identify the scores’ individual shots.
* **Method** shows the real SQL placements in sync with the foot, then lets you remove one brief from the quality ranking. The download section contains the underlying tables.

## Rebuild the site

Use Python 3.11 or newer. Copy the explorer ZIP’s `media` folder to the root of your clone, or use `--media` to point to that folder. Run from the repository root.

```sh
python3 -B tools/site.py
python3 -B tools/preview.py --port 8134
```

Open [the preview](http://127.0.0.1:8134/) or use any static web server that supports MP4 byte ranges. A different port works if 8134 is taken. The entire `dist/` directory can move as a unit. Use `--hardlink` to save space on the same disk with read-only source media. The `--partial` flag is for development while renders are missing.

To regenerate the motion study in the project README, install FFmpeg and the WebP command-line utilities and run `python3 -B tools/teaser.py`. See [the film editor](../film/) for full-resolution inputs and production cuts.

## Example routes

| Hash after the page URL | View |
| --- | --- |
| `#compare/pelican/sql+blender` | Two ways to draw the bicycle |
| `#compare/pelican/blind` | Fresh anonymous pair |
| `#compare/pelican/cpp+rust/all` | All 25 riders |
| `#results/0/three/estimated_usd/mean` | Six-film average with Three.js selected |
| `#gallery/wall` | The original 300 films at once |
| `#cinema/explainer/6` | The SQL chapter |
| `#downloads` | Data files |

The offline build has no embedded publication credentials or host settings. When hosting, serve the site at a stable path and use HTTPS. Keep `data.js`, `source/`, all caption files and `media/` beside `index.html`.
