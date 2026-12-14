# Fifteen small marvels

A silent storybook in Perl 5. Each shot is a six-second event with a beginning and an ending. The fifteen scripts in `stories/` provide the art direction, geometry, light, timing, motion and particle trajectories. The procession starts with a dragon relighting a lantern. A paper lotus sends the last spark into the sky.

## Run on macOS

Run these commands here. The build uses the system Perl and its development headers, a C compiler, pkg-config and Cairo. Tested with /usr/bin/perl 5.34.1 and Cairo 1.18.4. FFmpeg handles the optional still and movie export.

```sh
./build
```

Use the poster frame in `catalog.json` for a still.

```sh
./render 14 1920 1080 128 1 144 |
  ffmpeg -v error -f rawvideo -pix_fmt rgb24 -s 1920x1080 -i - \
    -frames:v 1 .work/firebird.png
./render 15 1920 1080 0 144 144 |
  ffmpeg -v error -f rawvideo -pix_fmt rgb24 -s 1920x1080 -framerate 24 -i - \
    -an -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart .work/garden.mp4
```

`./render ID WIDTH HEIGHT FIRST COUNT TOTAL` writes COUNT packed RGB24 frames from zero-based FIRST. TOTAL determines the length of the full arc. For example, `./render 3 640 360 0 12 12` samples the whole event at twelve times.

## How it works

- Perl constructs each image in a 1600 × 900 coordinate system. `Atelier.pl` supplies shared brushes, curves, colours and lighting. Each story defines its own moving subjects and choreography, from flexing feather shafts to the pins on an engine's coupling rod.
- `Pigment.c` supplies a small native binding to Cairo and generic pixel operations for paper grain, edge texture, pigment variation, reflected water, bloom and output. The native bundle and all proofs stay under `.work/`.
- All surfaces, shapes and textures are created locally from code. No images, fonts, models, music, video, external artwork or network resources are needed.

The scenes use layered illustration, perspective and hand-shaped curves. They have a fixed viewpoint or a scripted camera. The chosen camera and lighting are part of each composition. Render at 16:9 to preserve those proportions. Each native frame is painted at output resolution, with some stationary layers cached in memory. The films have no audio and are designed to play once.
