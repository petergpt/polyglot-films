# Swift · Small Hours

Fifteen silent films about objects in motion. Each lasts six seconds at 24 fps. Start with the enamel beetle in shot 1, the wristwatch in 4 or the hourglass in 13. See [the catalogue](catalog.json) for all titles, poster frames and techniques.

## Render

Use Apple Swift on macOS. The code was tested with Swift 6.3.3 on Apple silicon. In this directory run the following to compile once, then encode shot 1 with FFmpeg.

~~~sh
./build
./render 1 1920 1080 0 144 144 | ffmpeg -v error -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 24 -i - -c:v libx264 -crf 15 -pix_fmt yuv420p -movflags +faststart enamel.mp4
~~~

To print a single native poster frame, keep the total at 144.

~~~sh
./render 13 1920 1080 69 1 144 | ffmpeg -v error -f rawvideo -pix_fmt rgb24 -s 1920x1080 -i - -frames:v 1 hourglass.png
~~~

The arguments are shot ID, width, height, first frame, count and total. Frames start at zero. Output is unpadded RGB24, top row first. Set the total and count both to 12 for a short proof of the whole action. Set `SWIFT_STUDIO_TIMING=1` for per-frame CPU timings on stderr.

## Construction

Swift authors the geometry, surface patterns, animation, camera, reflection environment and final colour response. The renderer uses Darwin maths and SIMD on one CPU thread. It imports no media, fonts, models or other assets. The shell scripts compile and launch it. FFmpeg is only needed to package the raw frames.

[Shots.swift](Shots.swift) maps the integer IDs to their scene functions. [Geometry.swift](Geometry.swift) and [Mechanics.swift](Mechanics.swift) build surface patches, turned profiles, wire sweeps and articulated parts. [Raster.swift](Raster.swift) resolves two visibility samples per pixel and projects a shadow map. [Light.swift](Light.swift) combines material shading with an environment generated from studio lights in [Reflectors.swift](Reflectors.swift). [Optics.swift](Optics.swift) handles glints, bloom, grain and focus.

The prism and diamond trace light through convex solids. Other transparent materials use individual approximations, including a curved glass shell over the hourglass. The water, spray, sand and crystal growth follow choreographed trajectories. Optical dispersion, time scales and the buoyancy of the pearl are intentionally exaggerated. The camera paths assume a 16∶9 image. Very small highlights can shimmer at reduced resolutions. The films have distinct beginnings and endings.
