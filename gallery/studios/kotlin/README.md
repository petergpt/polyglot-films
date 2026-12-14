# Rooms in motion

Fifteen silent, six-second films made in Kotlin. The shots follow one event in each room. Every model, texture, movement and light is built from code in this folder. Rendering uses the CPU and writes RGB pixels to a pipe. No images, fonts, models, footage, network connection or display are needed.

## Make a film

Run in this directory. The original build used OpenJDK 25.0.2 and Kotlin 2.3.20. Set `KOTLIN_LIB` to the Gradle library directory containing the compiler, standard library and dependency jars. The launcher uses `java` on your path unless `JAVA` or `JAVA_HOME` is set. The compiler targets JVM 17 bytecode. The build writes to `.work/`.

```sh
./build
./render 6 1920 1080 0 144 144 | ffmpeg -hide_banner -v error \
  -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -framerate 24 -i - \
  -c:v libx264 -crf 17 -pix_fmt yuv420p -movflags +faststart wing-atlas.mp4
```

`./render ID WIDTH HEIGHT FIRST COUNT TOTAL` emits COUNT packed RGB24 frames from the top left in row order, starting at zero-based FIRST. Time runs from 0 through 1 using the absolute frame index divided by TOTAL minus one. Use `./render 6 640 360 0 12 12` to sample the whole action in twelve frames. Stick to 16∶9 for the intended composition. FFmpeg only encodes the rendered pixels. Set `PROFILE=1` to print CPU timings on stderr.

## Inside the renderer

- `Stage.kt` handles camera projection, local coordinate frames, triangle clipping, shadow maps and perspective-correct interpolation.
- `Math.kt`, `Shapes.kt`, `Props.kt`, `Contraptions.kt` and `China.kt` supply procedural materials and reusable forms. Revolved profiles, splines and custom surface grids build the scenery and articulated models.
- `Light.kt` shades visible surfaces with a directional key, coloured lamps, specular response, depth-based occlusion and haze. `Film.kt` integrates shafts of light, projects particles, blooms highlights, filters the focus plane and maps colour to RGB.
- `Main.kt` selects each room. All animation is a function of the requested frame, including the wakes, curtains, machines and creatures. `catalog.json` lists the event and poster frame for each film.

| ID | Source | ID | Source | ID | Source |
|---|---|---|---|---|---|
| 1 | Voyage.kt | 6 | Folio.kt | 11 | Furnace.kt |
| 2 | Railway.kt | 7 | Night.kt | 12 | Bamboo.kt |
| 3 | Observatory.kt | 8 | Vault.kt | 13 | Chocolate.kt |
| 4 | Breakfast.kt | 9 | Verdure.kt | 14 | Guardian.kt |
| 5 | Chapel.kt | 10 | Porcelain.kt | 15 | Alchemy.kt |

## Limits

These are stylised miniature sets. Light transport, shadows from the key, lens blur and fluid motion are approximations. Fine edges and specular highlights can shimmer under movement. The primary camera renders at the requested resolution. The pond uses an additional mirrored view at 40% linear scale, and the light shafts and bloom use lower-resolution buffers. Each film has a beginning and an end. None is designed as a seamless loop.
