# Fifteen studies in light • Apple ARM64

Each numbered `.S` file describes one six-second shot. Try **12 Courser** for articulated light fibres or **13 The Folded Sea** for the paper theatre. `catalog.json` gives the subject, method and suggested still frame for every shot.

## Build and render

Use an Apple Silicon Mac with Apple Clang. The build and renderer run offline. The example uses FFmpeg to encode the raw frames.

```sh
./build
./render 12 1920 1080 0 144 144 | ffmpeg -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -framerate 24 -i - -an -c:v libx264 -crf 16 -pix_fmt yuv420p .work/courser.mp4
```

`./render ID WIDTH HEIGHT FIRST COUNT TOTAL` emits packed RGB24 on stdout, top row first. Frames are zero-based. Use `71 1 144` for one frame from the example above, or `0 12 12` for twelve poses across its full action. The intended framing is 16∶9. Every shot uses the full interval from 0 to 1 and has a distinct ending.

## Where the images come from

The assembly files define the camera, moving geometry, lights, pigments and shaders. `vector.inc` supplies AArch64 macros and four-lane NEON math. A lane can follow a filament, shade a pixel, position a surface vertex or trace a ray. Examples include the magnetic height field in 02, the moving membrane in 07, ray intersections with gemstone facets in 11, the footfall curves and joint solver in 12 and the delayed wrist positions that carry the veils in 15.

`lens.c` runs those programs on the CPU. It supplies sample coordinates, repeatable random numbers, perspective, triangle and line rasterisation, a depth buffer, surface normals and optical effects including defocus, motion blur, bloom and grain. `plates.inc` registers the 15 assembly entry points. The renderer reads no image, mesh, font, recording or other asset. Intermediate objects and the executable live in `.work/`.

## Limits

The optical materials, water, cloth and anatomy are artistic models. Transparent filaments add light through one another, and the dancer’s silk can cross itself. Very fine lines and distant window grids can shimmer during fast motion. The assembly uses the Apple object format and calling convention.
