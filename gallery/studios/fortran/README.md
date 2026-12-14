# Weather in Fortran

Fifteen silent six-second shots of moving air, water, light and rock, from a leaf landing on a pond to dawn crossing an entire cyclone. Every scene is drawn from scratch at the requested resolution. There are no imported assets, reference frames, fonts, data files or external drawing libraries.

## Run

The renderer was tested on Apple silicon with GNU Fortran 15.2. A POSIX shell runs the build and launches the program. From this directory, run `./build` once. For a six-second H.264 viewing copy of the meteor crossing the lighthouse, run

```sh
./render 12 1920 1080 0 144 144 | ffmpeg -v error -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 24 -i - -an -c:v libx264 -crf 16 -pix_fmt yuv420p .work/lighthouse.mp4
```

For a single full-size frame of the eruption, run

```sh
./render 1 1920 1080 69 1 144 | ffmpeg -v error -f rawvideo -pix_fmt rgb24 -s 1920x1080 -i - -frames:v 1 .work/eruption.png
```

The six arguments are film ID, width, height, first frame, frame count and total frames. Frames are zero-based. Time advances from the first pose at frame 0 to the final pose at frame `TOTAL-1`. The shots are composed for 16∶9. Standard output is packed RGB24 in top-to-bottom scanlines. FFmpeg is only used after rendering.

## Inside

The `.f90` files implement all geometry, noise, materials, shading, cameras, animation, image processing and byte packing. The only native interface calls POSIX `write` to stream the frames. Each scene has a module. `main.f90` maps IDs to scene routines, and `catalog.json` describes the shots and poster frames.

- `brush.f90` provides deterministic noise, depth-tested strokes and particles, exposure, highlight roll-off and multiscale bloom.
- `terrain.f90` projects sampled height fields front to back. `mesh.f90` rasterizes moving triangles for fractured ice and the breaking wave.
- `clouds.f90` builds eroded volume profiles with gradients for shading ash, spray and mist. Other scenes compute their own flow fields and optical effects.

These are stylized physical approximations. Some landscapes combine perspective geometry with painted depth layers. Clouds, water, wildlife and time-lapse lighting follow analytic curves and noise fields tuned for clarity. The films do not loop. Rendering is single-threaded and deterministic within a build. Native compiler optimizations may produce small differences between machines.
