# Polyglot Films

**Can you put a pelican on a bicycle in SQL?** We asked AI coders to make the same six films in 25 languages and tools. They could write programs, use graphics libraries and build their own renderers. They had to create every picture from code.

[![Six winning entries playing together. A copper horse, a cycling pelican, a breaking wave, a butterfly wing, a rainstorm outside a cinema and a dancer.](docs/six-films.webp)](https://github.com/petergpt/polyglot-films/releases/tag/v1.0.0)

[Watch the 4K explainer](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/Twenty-Five-Ways-4K.mp4) · [22.5 seconds on the frontier](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/Pareto-4K.mp4) · [Get the interactive explorer](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/polyglot-explorer.zip) · [See all 150 comparisons](docs/results.md) · [Browse the data](data/)

## Why we made it

Our [first 300 films](docs/gallery.md) ranged from a reptile’s eye to a train at dusk. Twenty coders each chose their own subjects. We loved the variety, but we couldn’t tell what the tools contributed. How would a graphics shader and a database query tackle the same shot?

So we fixed the [briefs](comparison/prompts/), duration and frame rate. Each of the 150 comparison films lasts six seconds. Five scenes are HD. The pelican is 4K. Four AI judges scored each film without seeing its name, cost or code. The animation above shows the six scene winners.

## Results

**Rust** earned the highest mean blind score. **JavaScript** cost the least to author. **Metal** rendered fastest. **GLSL** led when we put a price on both AI work and render time. For a project that calls for moving a camera around a 3D scene, we’d start with **Three.js**. It came third on quality and second on the combined score.

| Selected approach | Blind quality / 100 | AI cost per film | Render per film | Lines for six films | All-round |
| --- | ---: | ---: | ---: | ---: | ---: |
| Rust | 86.88 | $4.45 | 259.9 s | 7,310 | 80.04 |
| PyTorch | 86.47 | $4.26 | 169.4 s | 6,079 | 81.12 |
| Three.js | 85.66 | $3.83 | 54.7 s | 6,350 | 84.19 |
| Blender | 82.66 | $4.13 | 445.0 s | 5,996 | 74.70 |
| SQL | 82.16 | $4.39 | 841.8 s | 4,699 | 72.00 |
| GLSL | 81.75 | $2.49 | 25.8 s | 4,316 | 84.93 |
| C++ | 81.73 | $2.34 | 80.4 s | 4,319 | 81.99 |
| JavaScript | 77.77 | $1.79 | 105.3 s | 3,201 | 78.79 |
| Metal | 75.91 | $2.21 | 16.3 s | 3,840 | 81.12 |

[All 25 approaches in pictures](docs/results.md) · [Full ranking data](data/studios.csv) · [Per-film costs and scores](data/films.csv) · [Rendering credits](data/credits.csv) · [All 600 ratings and comments](data/ballots.csv)

![Mean AI cost per generation versus mean blind quality, with all 25 approaches labelled.](docs/cost-vs-quality.png)

The red line connects the nine approaches that improved on every cheaper option. We estimated **$428.37** for 5,127 authoring requests, including revisions and shared work. Hardware, electricity, judging and editing are excluded. The combined score deducts four points for doubling cost and two for doubling render time, relative to the original 20 approaches’ medians. Try your own trade-off under **Results → Adjust weights** in the explorer.

The lead is narrow. Drop the butterfly or the pelican and PyTorch wins. The four AI judges per scene used the same model family, GPT-6.3 Astra, and viewed sampled motion in anonymous groups of five. We ran one production per scene and toolset on a shared Mac. These results describe those implementations. [Method, prices and sensitivity tests](data/README.md)

## What exactly did SQL draw?

The [SQL program](comparison/pair/studios/sql-06/scene.sql) calculates where to place the rider and bike, puts the numbers into hand-authored SVG and orders the shapes. At frame 91 it combined 7,170 rows into one SVG drawing. **resvg** turned the drawing into pixels. Of the source characters, 70.3% were SQL, 15.3% SVG and 14.4% other strings, excluding whitespace and comments.

The [Blender program](comparison/engines/studios/blender-06/scene.py) built a 3D scene in Python and EEVEE rendered it. [PyTorch](comparison/pair/studios/torch-06/scene.py) computed the colour of each pixel directly. Eight approaches besides C++ used a C++ renderer for the pelican. What the programs had in common was the handoff to FFmpeg, a sequence of 144 colour images.

## Try it

Download the [explorer ZIP](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/polyglot-explorer.zip), extract it and open `index.html`. Compare two films in sync, hide their names, explore all 25 together or inspect a point on the chart. The gallery and cinema are included. [Local server and build instructions](website/)

To check the data or render a frame, clone this repository. The data check uses only the Python standard library. Use Python 3.11 or later. The two render examples also require Clang, Bash and FFmpeg. The second also uses Node.js 24.

```sh
git clone https://github.com/petergpt/polyglot-films.git
cd polyglot-films
python3 -B tools/check.py
python3 -B data/analyze.py
python3 -B comparison/render.py c-01 --frame 72 --width 640 -o horse.png
python3 -B comparison/render.py javascript-06 --movie --width 640 -o pelican.mp4
```

### Recreate what a judge saw

Extract [study-01.zip](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/study-01.zip) at the repository root. Then run `python3 -B tools/boards.py A1 1` to make the first anonymous panel of five galloping horses. The [builder](tools/boards.py) checks the panel against its original SHA-256. All 120 panels matched when we rebuilt them on the study machine. Encoder versions can affect the compressed bytes. With all six sets present, `--verify-all` rebuilds and checks each of the 120 panels, keeping only one at a time. Use `--check-seating` to verify the design with no movie downloads.

### What’s inside

| Directory | What you can do |
| --- | --- |
| [comparison](comparison/) | Read the six prompts, render any of the 150 entries or [check a sample frame](comparison/README.md#replay-a-frame). |
| [data](data/) | Recompute every score, estimate and rank from anonymised votes and token counts. |
| [film](film/) | Rebuild the explainer, score and Pareto film or inspect the SQL, compiler and 3D demonstrations. |
| [gallery](gallery/) | Browse 300 original programs, the 20 extra Air Mail scenes and the soundtracks. |
| [website](website/) | Build the offline explorer from the tables and film sources. |

The [release](https://github.com/petergpt/polyglot-films/releases/tag/v1.0.0) keeps large movies and production inputs separate from this repository. The complete rendering setup targets Apple silicon and macOS. Some renderers need a GPU or platform-specific libraries.

## Credits and licence

A project by [Peter](https://github.com/petergpt) with AI coding agents and AI judges. The pictures and musical scores were made in code. The explainer uses AI-generated narration with OpenAI’s Cedar voice. Some sequences contain bright flashes and fast motion.

[MIT](LICENSE). Third-party tools, libraries and system fonts are installed separately and retain their own licences.
