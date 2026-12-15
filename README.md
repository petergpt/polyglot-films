# Polyglot Films

**Can you put a pelican on a bicycle in SQL?** We gave AI coders six scenes to animate in 25 different ways. In the SQL version, a query moves the rider and assembles an SVG drawing for each frame. A separate program turns that drawing into pixels. **GPT-6.3 Astra wrote all 25 pelican programs** in Codex with reasoning set to Persistent.

[![Six winning entries playing together. A copper horse, a cycling pelican, a breaking wave, a butterfly wing, a rainstorm outside a cinema and a dancer.](docs/six-films.webp)](https://github.com/petergpt/polyglot-films/releases/tag/v1.1.1)

[Watch the 4K explainer · 5:29](https://github.com/petergpt/polyglot-films/releases/download/v1.1.1/Twenty-Five-Ways-4K.mp4) · [22.5 seconds on the frontier](https://github.com/petergpt/polyglot-films/releases/download/v1.0.0/Pareto-4K.mp4) · [Get the interactive explorer](https://github.com/petergpt/polyglot-films/releases/download/v1.3.0/polyglot-explorer.zip) · [See all 150 comparisons](docs/results.md) · [Browse the data](data/)

## Why we made it

Our [first 300 films](docs/gallery.md) ranged from a reptile’s eye to a train at dusk. Twenty coders each chose their own subjects. We loved the variety, but we couldn’t tell what the tools contributed. How would a graphics shader and a database query tackle the same shot?

So we fixed the [briefs](comparison/prompts/), duration and frame rate. Each of the 150 comparison films lasts six seconds. Five scenes are HD. The pelican is 4K. Helio Alpha wrote the first 100 programs and GPT-6.3 Astra the remaining 50. Four AI judges scored each film without seeing its name, cost or code. The animation above shows the six scene winners.

## Results

**Rust** earned the highest mean blind score. **JavaScript** cost the least to author. **Metal** rendered fastest. **GLSL** led when we put a price on both AI work and render time. **Three.js** came third on quality and second on the combined score.

Each row averages six films. AI time includes writing, testing and waiting for the results. Render time covers the final render and encode.

| Approach | Quality / 100 | AI cost | AI time | Render | Lines | All-round |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Rust | 86.88 | $4.45 | 27m 50s | 259.9 s | 1,218.3 | 80.04 |
| PyTorch | 86.47 | $4.26 | 20m 24s | 169.4 s | 1,013.2 | 81.12 |
| Three.js | 85.66 | $3.83 | 20m 54s | 54.7 s | 1,058.3 | 84.19 |
| Blender | 82.66 | $4.13 | 23m 23s | 445.0 s | 999.3 | 74.70 |
| Objective-C | 82.35 | $2.79 | 11m 59s | 59.8 s | 893.0 | 82.45 |
| SQL | 82.16 | $4.39 | 22m 22s | 841.8 s | 783.2 | 72.00 |
| GLSL | 81.75 | $2.49 | 11m 08s | 25.8 s | 719.3 | 84.93 |
| C++ | 81.73 | $2.34 | 10m 01s | 80.4 s | 719.8 | 81.99 |
| JavaScript | 77.77 | $1.79 | 8m 26s | 105.3 s | 533.5 | 78.79 |
| Assembly | 76.97 | $2.57 | 11m 00s | 112.4 s | 1,144.3 | 75.73 |
| Metal | 75.91 | $2.21 | 10m 37s | 16.3 s | 640.0 | 81.12 |

[All 25 approaches in pictures](docs/results.md) · [Full ranking data](data/studios.csv) · [Per-film costs and scores](data/films.csv) · [Coding and rendering credits](data/credits.csv) · [All 600 ratings and comments](data/ballots.csv)

![Mean AI cost per generation versus mean blind quality, with all 25 approaches labelled.](docs/cost-vs-quality.png)

See quality against [render time](docs/render-time-vs-quality.png), [authoring time](docs/authoring-time-vs-quality.png), [lines of code](docs/code-length-vs-quality.png) or [tokens](docs/tokens-vs-quality.png).

C++ and GLSL are almost tied on quality. Both took about 720 lines per film, including helpers. C++ averaged 80.4 seconds to render and GLSL took 25.8. In these entries, the C++ program worked out the colours on the CPU. The GLSL program ran on the GPU, with C code setting up the scene. The timings cover the whole render, including encoding.

The red line connects the nine approaches that improved on every cheaper option. We estimated **$428.37** for 5,127 authoring requests, including revisions and shared work. Hardware, electricity, judging and editing are excluded. The combined score deducts four points for doubling cost and two for doubling render time, relative to the original 20 approaches’ medians. Try your own trade-off under **Rankings → All-round** in the explorer.

Why do the token counts look so high? Of **485.73M tokens**, **474.10M were cache reads**. Reading the same context again adds to the count each time. Cache reads made up 97.6% of the tokens but only 44.3% of estimated cost. Select a token value in the explorer to see both breakdowns.

The lead is narrow. Drop the butterfly or the pelican and PyTorch wins. The four AI judges per scene used the same model family, GPT-6.3 Astra, and viewed sampled motion in anonymous groups of five. We ran one production per scene and toolset on a shared Mac. The coding model changed during production, so the rankings measure the complete implementations. [Method, prices and sensitivity tests](data/README.md)

## What does “made in R” mean?

In *Pelican Express*, [R](comparison/pelican/r/plumage.R#L204) positions the rider, bends its wings and keeps its feet on the pedals. [C++](comparison/pelican/r/raster.cpp) turns that geometry into pixels. We removed one call in R and repeated the test in [ARM64 assembly](comparison/pelican/arm64/plumage.inc#L54). Each film kept its own C++ renderer. The bird disappeared and the bicycle stayed. Putting the call back restored every pixel.

[![Two original pelican frames beside the same frames with the bird removed in R and assembly](docs/pelican/frames.jpg)](docs/pelican/)

[Repeat the test](docs/pelican/) or inspect the [credits for every film](data/credits.csv). The division of work can change with the scene. Here are four versions of the pelican, with the short shell scripts [counted separately](data/source-lines.csv).

| Scene code | Renderer | Lines for this film |
|---|---|---:|
| [R](comparison/pelican/r/) | [C++](comparison/pelican/r/raster.cpp) | 1,010 R + 352 C++ |
| [ARM64 assembly](comparison/pelican/arm64/) | [C++](comparison/pelican/arm64/raster.cpp) | 3,087 assembly + 329 C++ |
| [Go](comparison/pelican/go/) | [Go](comparison/pelican/go/raster.go) | 2,062 Go |
| [Swift](comparison/pelican/swift/) | [Swift](comparison/pelican/swift/Raster.swift) | 1,874 Swift |

## What exactly did SQL draw?

The [SQL program](comparison/pair/studios/sql-06/scene.sql) calculates where to place the rider and bike, puts the numbers into hand-authored SVG and orders the shapes. At frame 91 it combined 7,170 rows into one SVG drawing. **resvg** turned the drawing into pixels. Of the source characters, 70.3% were SQL, 15.3% SVG and 14.4% other strings, excluding whitespace and comments.

The [Blender program](comparison/engines/studios/blender-06/scene.py) built a 3D scene in Python and EEVEE rendered it. [PyTorch](comparison/pair/studios/torch-06/scene.py) computed the colour of each pixel directly. Eight approaches besides C++ used a C++ renderer for the pelican. All 25 approaches produced 144 colour images that FFmpeg could encode as a movie.

Even the same program can take two very different routes. In a [separate test](film/src/runtime.py), one 4K Java frame took **1.11 seconds** with the runtime compiler on and **54.77 seconds** with it off. Those are medians of three fresh launches each, including startup. [All six outputs matched](film/evidence/runtime.json) down to the last pixel.

## Try it

Download the [explorer ZIP](https://github.com/petergpt/polyglot-films/releases/download/v1.3.0/polyglot-explorer.zip), extract it and open `index.html`. Compare two films in sync, hide their names, explore all 25 together or inspect a point on the chart. Every dot leads to the six films behind it. [Local server and build instructions](website/)

Select a point on the chart to see the film, the scene language and the renderer. Choose **Code** to read the program underneath. In **Compare**, choose **Code** to see both programs. The filename menu includes supporting files. For example, the C++ pelican starts in [rider.cpp](comparison/pelican/cpp/rider.cpp), draws the bird in [bird.h](comparison/pelican/cpp/bird.h) and builds the bicycle in [velo.h](comparison/pelican/cpp/velo.h).

In **Films**, turn the globe to browse 300 original animations. Pick a language to open one player with its 15 films. Switch films in place or play the set in sequence. **Watch** holds the explainer, the frontier video and the creative edits.

[![The interactive film globe with 20 languages, showing a preview of Rain Singer in C](docs/film-globe.jpg)](https://github.com/petergpt/polyglot-films/releases/download/v1.3.0/polyglot-explorer.zip)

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

The [explorer](https://github.com/petergpt/polyglot-films/releases/tag/v1.3.0), [explainer and data](https://github.com/petergpt/polyglot-films/releases/tag/v1.1.1), [editing inputs](https://github.com/petergpt/polyglot-films/releases/download/v1.1.0/film-inputs.zip) and the [original masters and other edits](https://github.com/petergpt/polyglot-films/releases/tag/v1.0.0) are available as release downloads. The complete rendering setup targets Apple silicon and macOS. Some renderers need a GPU or platform-specific libraries.

## Credits and licence

A project by [Peter](https://github.com/petergpt) with AI coding agents and AI judges. The pictures and musical scores were made in code. The explainer uses AI-generated narration with OpenAI’s Cedar voice. Some sequences contain bright flashes and fast motion.

[MIT](LICENSE). Third-party tools, libraries and system fonts are installed separately and retain their own licences.
