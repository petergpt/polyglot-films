# Herbarium

Fifteen silent six-second botanical studies made in Objective-C. Each shot has a beginning and an end, with 144 frames at 24 fps. I suggest starting with **9 · Sporelight** and **15 · One Turn of the Stream**.

## Build and render

Use macOS with Apple Clang, Foundation and the system SIMD headers. From this directory, build the native renderer and pipe its RGB output into an encoder. This example needs FFmpeg with libx264.

```sh
./build
./render 9 1920 1080 0 144 144 | ffmpeg -v error -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -framerate 24 -i - -an -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart Sporelight.mp4
```

Use `./render ID WIDTH HEIGHT FIRST COUNT TOTAL`. IDs run from 1 to 15 in `catalog.json`. FIRST is zero-based. TOTAL sets the duration of the complete event in frames, so a four-frame selection starting at frame 103 of a 144-frame film uses `103 4 144`. The output is packed RGB24 in top-to-bottom rows with no header. The resolution is set at the camera. A quick check with `./render 9 640 360 0 12 12 | wc -c` gives 8,294,400 bytes.

## Artwork and motion

Each shot is an Objective-C subclass with its own geometry, lighting and choreography. The source files follow the catalogue order in the build script after `Herbarium.m`. The C functions in the Objective-C translation units and headers handle vector math, materials and the CPU rasterizer. `Optics.h` contains mesh drawing, a depth buffer, lens blur, refraction, glow, grain and colour mapping. `Botany.h` supplies small reusable plant forms. Every mesh, texture, particle, ripple and camera path comes from the code. There are no external media, fonts, models or image generators.

A frame can be rendered in isolation. Fixed seeds and analytic timing place the subjects at each instant. Some scenes reconstruct an earlier state to place a detached petal, drop or snowflake at its release point. Shell scripts compile and launch the program. FFmpeg and Python are used for proof checks and encoding outside the renderer.

## Scope

The films use stylised lighting and accelerated natural events. Water, air, insect flight and growth use authored motion and optical approximations. Fine hairs, wings and glitter can shimmer at small preview sizes. The final framing is designed for 16:9.
