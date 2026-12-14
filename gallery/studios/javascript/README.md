# Port of Light

Fifteen silent, six-second city studies in JavaScript. All are single shots with distinct beginnings and endings. The cities are imagined, and the geography and scale take liberties for composition. Film 10 includes one lightning flash.

## Run locally

No build step is needed. The tested environment is Node.js 24.16.0 and `@napi-rs/canvas` 0.1.100 with its matching native Skia binding. Install it with `npm install --no-save @napi-rs/canvas@0.1.100` in the gallery folder or use `NODE_PATH`. No network connection or asset directory is used.

Run from this folder. The six arguments select film, width, height, first frame, number of frames and full timeline length. Frame indices start at zero. The renderer writes consecutive packed RGB24 frames to standard output, top row first. FFmpeg is optional for saving the stream. Here is the poster for film 1.

```sh
./render 1 1920 1080 60 1 144 | ffmpeg -v error -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -i - -frames:v 1 Tokyo.png
```

For a six-second movie use all 144 frames at 24 fps.

```sh
./render 1 1920 1080 0 144 144 | ffmpeg -v error -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -framerate 24 -i - -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart Tokyo.mp4
```

Each time sample is the absolute frame index divided by the final frame index. A partial range uses the same clock and seeds as the full shot. Use 16 by 9 for the intended framing. Small proofs can lose fine details and bloom differs slightly with resolution.

## Artwork and motion

The numbered modules draw their own geometry, surface detail and animation. Skia rasterises the JavaScript paths, gradients and generated layers. The films combine layered illustrations, projected surfaces and depth-specific motion. They include analytical wingbeats, a swinging censer, perspective vehicles, wind and dust. Lighting is art-directed. No imagery, meshes, fonts, recordings or other external assets enter the pictures.

- `cinema.cjs` supplies canvas coordinates, projection helpers, seeded noise, highlight bloom, vignette, grain and the output stream.
- `air.cjs` paints cloud fields, terrain and distant detail. `water.cjs` distorts reflections in moving water.
- `catalog.json` names the films and poster frames.
