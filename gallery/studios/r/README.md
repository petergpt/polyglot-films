# R · Mathematics in motion

Each film is a standalone score in `scenes/NN.R`. Edit a score, then run `./render` again. The renderer reads no media or internet resources.

## Replay

The only dependencies are base R with its headers and a C11 compiler. I tested R 4.5.3 and Apple Clang on macOS arm64. FFmpeg is optional for encoding. Build from this folder.

```sh
./build
./render 1 1920 1080 0 144 144 | ffmpeg -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -framerate 24 -i - -an -c:v libx264 -crf 17 -pix_fmt yuv420p current.mp4
```

The arguments are film ID, width, height, first frame starting at zero, number of frames, and total frames in the shot. For a still, pass a count of 1 and leave the total at 144. For previews, use a smaller image or `SAMPLES=1`. The default evaluates four geometry samples per output pixel. `RENDER_PROFILE=1` prints timings to stderr. All films are silent.

## How it works

R defines every model, material, light, optical path, camera and animation curve. Each score generates coloured vertices from its equations at the requested instant. The helper functions in `motion.R` transform those vertices, sample studio lights into diffuse and specular reflectance tables, and build the sky and exposure curve. Some movements use a fixed sequence of pseudorandom numbers for repeatable detail.

`draw.c` is a general software graphics device loaded by R through its C interface. It projects and rasterises the supplied points, strokes and triangles into a depth buffer, filters a directional shadow map, applies ambient occlusion, focus, glow, film response and dithering, and writes packed RGB bytes. It has no film IDs, scene geometry, animation paths or asset loaders.

This is a stylised renderer. It uses local reflectance and depth-based optics. Reflections come from the designed lighting environment. Very fine strands can shimmer as their width approaches a pixel. Frame composition is designed for 16 by 9.

## Timing and detail

Films 1, 10 and 12 close a continuous cycle. Their sample times divide the frame number by the total count, so the next cycle supplies the exact endpoint. The other twelve include the end of the action at the last frame. A fixed seed keeps each take repeatable, even if you request a single frame.

For a quick tour, render frame 90 of film 8 to see the dandelion release its seeds, or frame 140 of film 15 to see the peacock display. Film 9 is the heaviest because hundreds of overlapping threads cross the same pixels. Film 14 contains a bright lightning strike.
