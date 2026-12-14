# Microcosmos

Fifteen silent, six-second studies made in Python. The world ranges from a whole water bear to the moving parts of a single motor protein. All shapes, colours, optical fields and motion are generated at render time. These are artistic interpretations. Time, colour, scale and illumination are chosen to make the action visible.

## Run

Use Python 3 with NumPy and Pillow. The tested environment used CPython 3.12.14, NumPy 2.3.5 and Pillow 13.0.0. There is no build step. The shell launcher uses `python3` by default. Set `POLYGLOT_PYTHON` to choose another interpreter with those packages.

The arguments are `ID WIDTH HEIGHT FIRST COUNT TOTAL`. Frame indices start at zero. The output stream contains packed, top-down, 8-bit RGB pixels in row-major order. The full 24 fps print has 144 frames. A range can be rendered directly, without generating earlier frames.

For a single still of the butterfly wing at frame 52, run

```sh
./render 2 1920 1080 52 1 144 | ffmpeg -v error -f rawvideo -pix_fmt rgb24 -s 1920x1080 -i - -frames:v 1 wing.png
```

For a complete video of the comb jelly, run

```sh
./render 12 1920 1080 0 144 144 | ffmpeg -v error -f rawvideo -pix_fmt rgb24 -s 1920x1080 -framerate 24 -i - -an -c:v libx264 -threads 2 -crf 17 -pix_fmt yuv420p -movflags +faststart eight-oars.mp4
```


## Inside the renderer

`scope.py` maps each ID to its own Python module. It passes the exact frame index and normalised time through `optics.Film`. NumPy calculates the geometry, samples the procedural materials and composites the light. Pillow draws fine strands and performs optical filtering. The shell sets thread limits and starts Python. FFmpeg is only needed to save a PNG or MP4 from the raw output.

| ID | Source | Main construction |
|---:|---|---|
| 01 | valves.py | Projected silica valves, cylindrical girdles and staggered pores |
| 02 | wing.py | Individual iridescent scales and a rolling lens of water |
| 03 | frost.py | Time of arrival and prism height on a growing sixfold lattice |
| 04 | pulse.py | Visible surfaces of tilted biconcave blood cells |
| 05 | pollen.py | Depth envelopes for a rotating grain covered with tapered spines |
| 06 | cytokinesis.py | Point emissions through a thin focal section of a dividing cell |
| 07 | ciliate.py | A deforming membrane with coordinated ciliary strokes and feeding |
| 08 | lamella.py | Film thickness in a vortex field, spectral reflections and a moving tear |
| 09 | stoma.py | Interlocking leaf cells, two raised guard cells and emerging vapour |
| 10 | magnetic.py | Visible intersections and reflections on a rippling ferrofluid surface |
| 11 | mycelium.py | Branching tubes with a growth clock and a returning pulse |
| 12 | comb.py | Eight diffraction bands and two curved, filament-covered tentacles |
| 13 | spherulites.py | Competing crystalline fronts under a rotating polariser |
| 14 | carrier.py | Depth-tested molecular spheres with alternating planted heads |
| 15 | bear.py | A moving cuticle, four pairs of clawed legs and a bed of moss |

The shots are framed for 16∶9. Fine pores, wet highlights, cell filaments and narrow interference bands read best at full resolution. Optical point spread, tissue shading and the physical forces are approximations. The films depict individual events and have distinct endpoints.
