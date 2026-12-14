# Food in motion

Fifteen six-second studies in OpenCL C. All geometry, surface detail, colour, lighting and motion come from these source files. No outside media or data are needed.

## Render on a Mac

Use a Mac with Clang, the Apple OpenCL framework and access to an OpenCL GPU. Tested on M4 Pro. A sandbox that blocks GPU access can prevent the device from being found. Build once from this folder.

```sh
./build
./render 3 1920 1080 0 144 144 | ffmpeg -f rawvideo -pixel_format rgb24 \
  -video_size 1920x1080 -framerate 24 -i - -an -c:v libx264 -crf 15 \
  -pix_fmt yuv420p honey.mp4
```

FFmpeg is optional for encoding. The renderer writes packed, top-left RGB24 pixels to standard output. Arguments are shot ID (1–15), width, height, zero-based first frame, frame count to emit and total frames for the full action. For example, `./render 3 640 360 88 1 144` draws frame 88 alone. For a 12-frame proof spanning the action, use `0 12 12` as the last three arguments. The camera is composed for 16:9. Set `POLY_TIMING=1` to print timings to standard error.

## Construction

Each `shotNN.cl` defines its own scene, camera and time evolution. `lens.cl` supplies common mathematical, intersection and shading functions. `print.cl` samples subpixel positions and shutter times, adds halation and grain, and maps high dynamic range light to RGB. `camera.c` selects the GPU, compiles the three files together, submits work and writes the frames. The build puts its executable in `.work/`.

The scenes combine ray intersections, signed distance fields and projected layers. Refraction, shadows and scattering are selective approximations. The motion of the syrup, foam, icing and other fluids follows hand-shaped functions of time. These shots are designed for their own camera paths. Each frame can be rendered independently with repeatable sampling on the same device. Floating-point results may vary across GPU drivers.

See `catalog.json` for shot names, techniques and poster frames.
