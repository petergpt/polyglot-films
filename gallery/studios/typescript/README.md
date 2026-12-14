# Toyworks

Fifteen silent miniature films drawn from scratch in TypeScript. Each shot builds its own three-dimensional set, animates the moving parts and sets the lens and lighting. The production frame size is 1920 × 1080 at 24 fps for six seconds.

## Running a shot

Use Node.js 24 or later with built-in TypeScript support. Tested with Node.js 24.16.0. No build, package installation, network, GPU or browser is needed. The shell launcher changes to its own directory and starts Node.

```sh
./render ID WIDTH HEIGHT FIRST COUNT TOTAL
```

- Use an ID from 1 through 15 in [catalog.json](catalog.json). The catalog gives the poster frame and loop flag.
- Use 16∶9 dimensions. The first frame is zero. TOTAL is the length of the complete film, including when only one frame is requested.
- Standard output is packed RGB24, top row first, three bytes per pixel. Set `PROFILE=1` to send frame timings to standard error.

For a quick still of the dragon, pipe the stream through FFmpeg.

```sh
./render 15 960 540 130 1 144 |
  ffmpeg -v error -f rawvideo -pixel_format rgb24 -video_size 960x540 -i - -frames:v 1 dragon.png
```

To make a complete band loop for playback, use the following command.

```sh
./render 14 1920 1080 0 144 144 |
  ffmpeg -v error -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -framerate 24 -i - \
    -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart band.mp4
```

## How it works

[main.ts](main.ts) loads the requested shot, advances the normalized time and writes frames. IDs 2, 8 and 14 run on a repeating clock that omits the duplicate endpoint. The other twelve shots include the last pose. Each time sample can be made independently. FFmpeg handles encoding in the examples.

[math.ts](math.ts), [mesh.ts](mesh.ts) and [props.ts](props.ts) provide transforms, seeded variation, curved tubes, profiles of revolution, polygon extrusion, fillets and small constructions such as gears and window frames. The numbered shot files model the rest. No photographs, fonts, models, textures or prerecorded media enter the renderer.

[lens.ts](lens.ts) is a TypeScript software rasterizer. It computes visibility on a 2 × 2 subpixel grid per output pixel. Shading is shared on continuous surfaces and evaluated at individual samples across edges. A second depth pass from the light supplies soft cast shadows. Screen-space ambient occlusion, sky and floor illumination, lacquer reflections, metallic highlights, emissive lamps, selective focus, bloom and grain finish the image. The submarine also has a custom underwater light pass.

The movement follows cams, splines, wave functions and selected geometric constraints such as the domino contact angles and rally suspension. The models use exaggerated proportions and mechanical timing. Highlights and bounce light are approximations. The camera expects sets to remain in front of the projection plane. Screen-space effects can lose subtle detail near silhouettes. Production rendering is CPU intensive and the launcher processes one image at a time.
