# The miniature theatre

Fifteen six-second performances, built in C++20. Each numbered file contains the set, blocking, camera and lighting for one shot. All geometry and motion come from source. There are no textures, models, fonts, motion captures, image sequences or precomputed lookups to download. The films are silent.

## Rebuild and render

Run these commands in this folder. The renderer requires a C++20 compiler and its standard library. The build script invokes Clang and writes the executable under `.work/`. FFmpeg packages the output frames in the two examples.

```sh
./build
./render 1 1920 1080 0 144 144 | ffmpeg -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -framerate 24 -i - -an -pix_fmt yuv420p -c:v libx264 -crf 16 lantern.mp4
./render 1 3840 2160 73 1 144 | ffmpeg -f rawvideo -pixel_format rgb24 -video_size 3840x2160 -i - -frames:v 1 poster.png
```

The six arguments after the executable are the film ID, width, height, first frame, count and total number of frames in the shot. The frame index starts at zero. The renderer emits packed RGB pixels, left to right and top to bottom. It is single-threaded. Set `STAGE_TIMINGS=1` to send performance measurements to stderr. The shell launchers only build or run the executable. The image is complete before it leaves C++.

## Inside a shot

- `form.hpp` defines coordinates, material colours, noise and parametric surface builders.
- `stage.hpp` projects triangles, rasterises a depth map from the key light, stores perspective-correct hits and shades the visible surfaces. The lens combines several scales of defocus and light spill before the film curve and grain.
- `costume.hpp` places the torso, head, eyes, hands, individual digits and boots, solving elbows and knees from their targets. Clothes use separate shaped meshes with pleats and travelling folds.
- `world.hpp` builds skies and terrain. `reflect.inl` duplicates the geometry across a horizontal surface for the court, ice, pool and wet road.
- The numbered files define the performances. Examples include a refracting jellyfish dome in `12_abyss.cpp`, individually timed stalks of grain in `14_swath.cpp` and a pottery wheel with a wall thickness solver in `15_wheel.cpp`. `studio.cpp` dispatches frames by number.
- `catalog.json` lists the films and representative frame indices.

The style is sculpted and painterly. The cloth and prop motion are directed functions of time, and the atmospheric and optical effects are visual approximations. The renderer uses a single key shadow map and screen-space ambient occlusion. Fine wires and metallic edges can shimmer at reduced resolution. The rigs use approximate contact, so cloth, fingers and props can intersect slightly. The shots follow short arcs with distinct starts and endings.
