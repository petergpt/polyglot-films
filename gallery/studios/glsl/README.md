# GLSL · Fifteen moving worlds

The numbered fragments in `shaders/` make fifteen independent, silent six-second shots. Each one sets the lens, camera path, shapes, lighting, materials and timing. The source has no image files, scene models, external data or downloaded assets as inputs.

## Run on macOS

Use a Mac with an accelerated OpenGL 4.1 context and the Apple command line tools. The renderer runs offscreen. It was tested on an M4 Pro with GPU access. The example uses FFmpeg to encode the output.

```sh
./build
./render 15 1920 1080 0 144 144 | ffmpeg -v error \
    -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -framerate 24 \
    -i - -an -c:v libx264 -crf 15 -pix_fmt yuv420p -movflags +faststart \
    city.mp4
```

The positional arguments are `ID WIDTH HEIGHT FIRST COUNT TOTAL`. IDs run from 1 to 15. Frame numbers start at zero. A partial render uses the full timeline, so `./render 14 1920 1080 71 1 144` selects the glance in the clockwork eye. The stream is packed RGB24, top row first, with no header or padding. The shots use a 16∶9 frame and have distinct starts and endings.

## How it works

- `host.c` creates the CGL context, loads the GLSL source, fills a small 3D table with deterministic pseudorandom bytes, supplies frame and size uniforms, runs three offscreen passes and streams their pixels. The host draws a single triangle across the framebuffer. All scene content is in GLSL.
- `core.glsl` supplies procedural noise, geometry primitives, ray traversal, shadow tests and surface detail. Each numbered file builds a world and animates its own event, such as the refracting eye in 14 or the four legs, footfalls and spray in 15.
- `bright.glsl` extracts highlights. `grade.glsl` adds bloom, a horizontal flare and fine grain, compresses the highlights and flips the image into output row order.
- At output widths through 2048 the default scene pass uses twice the width and height, then filters to the requested size. Larger sizes render at native resolution. Set `LENS_SCALE=1` for a faster native pass or `LENS_DEBUG=1` to report the GPU on stderr.

## Limits

Shots are composed for their own camera paths. Reflections have a bounded number of bounces. Some clouds, water crests, flowers and distant animals use layered samples or silhouettes. Motion follows equations and key poses. The smoke and water are approximations of fluid motion. Film 05 includes a lightning flash. See `catalog.json` for the title, action, technique and poster frame of each film.
