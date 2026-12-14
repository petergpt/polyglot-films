# Flight studies in Java

Fifteen silent six-second shots built for 1920 × 1080 at 24 fps. Start with **06 The Pollinator** for a mechanical insect among the stamens, or **12 The Ivory Courier** for a crane in flight through a sunlit arcade. Films 10 and 12 loop. Film 10 has brief lightning flashes.

## Render

Tested headless with OpenJDK 25.0.2 on macOS. The scripts look in `JAVA_HOME`, then use the locally installed Java tools. The renderer needs only the JDK. FFmpeg is optional for viewing or encoding the pipe.

```sh
./build
./render 6 1920 1080 86 1 144 | ffmpeg -v error -f rawvideo -pix_fmt rgb24 -s 1920x1080 -i - -frames:v 1 .work/pollinator.png
./render 12 1920 1080 0 144 144 | ffmpeg -v error -f rawvideo -pix_fmt rgb24 -s 1920x1080 -framerate 24 -i - -an -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart .work/courier.mp4
```

`./render ID WIDTH HEIGHT FIRST COUNT TOTAL` writes packed RGB24, top row first, to standard output. Shots are numbered 1–15. FIRST is zero-based. Keep TOTAL at 144 to seek within the six-second film. For a short preview across the complete motion, set FIRST to 0 and COUNT and TOTAL to the same smaller number. The composition assumes 16:9.

## What the code makes

Each `ShotN.java` defines its own geometry, materials, camera and animation. `Flight.java` supplies transforms, repeatable noise and the frame clock. `Hangar.java` shapes the machinery. `Weather.java` and `Orbit.java` generate terrain and skies. `Optics.java` projects triangles into a four-sample depth buffer, shades metal, paint, cloth and glass, adds atmospheric particles and resolves highlights to RGB. Selected models also cast shadows using a second projection from the light.

Every picture is computed from Java source. No imported meshes, images, footage, fonts, learned models or downloaded assets are used. Shell scripts start the compiler and JVM.

The art direction is stylised. Flight, machinery, plumes and reflections use designed paths, analytic intersections, procedural fields and particles. Their timing and scale are artistic choices. Fine wires and distant highlights can shimmer. First-frame setup includes noise generation and, for the alpine airship, construction of the mountain relief.
