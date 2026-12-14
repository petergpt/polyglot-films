# Field Notes

Fifteen silent, six-second wildlife studies. Each numbered C file owns one performance and its setting. Every shape, movement, surface pattern, particle and reflection is computed locally from the source. There are no external assets.

## Run

Use a POSIX shell with Clang, a C17 standard library and libm. In this folder, run

```sh
./build
./render 14 1920 1080 64 1 144 > .work/cranes.rgb
```

Arguments are the scene ID, width, height, first frame, frame count and total frames in the shot. The example writes one packed RGB24 frame from a 144-frame shot. Frames are numbered from zero. The output is uncompressed, top row first, with three bytes per pixel. For a short proof of the whole gesture, use

```sh
./render 14 640 360 0 8 8 | ffmpeg -v error -f rawvideo -pixel_format rgb24 -video_size 640x360 -i - -vf tile=4x2 -frames:v 1 -y .work/cranes.png
```

The shell scripts only compile and launch the C program. FFmpeg is optional for inspecting output. The renderer has no dependency on FFmpeg, Python or the review images. Build on the intended machine because Clang optimises for the local CPU.

## Inside the renderer

- `wildlife.c` selects the scene and maps time across the requested range. `catalog.json` records the recommended poster and describes each performance.
- `field.h` supplies vectors, colour operations, curves and deterministic noise. `lens.h` handles camera projection, depth testing, shaded triangles, tapered fibres, highlights, soft occlusion and focus. `forms.h` builds curved skin, eyes, feathers and leaves.
- The reptile eye uses its own per-pixel calculation for the scale relief, radial iris fibres, canopy reflection and moving membrane. Other scenes combine articulated geometry with layered habitats. The crane duet couples feather fans to each wing joint, and the whale releases spray from the moving flukes.
- All shots target 16:9, 1920 × 1080 and 24 frames per second. They end deliberately and do not loop.

These are stylised performances. Anatomy and movement are hand-directed, distant scenery uses atmospheric layers and water uses animated surfaces with approximate optics. Fine plumage, hair and spray can shimmer at small output sizes. The hummingbird’s highest wing strokes can graze the frame edge.
