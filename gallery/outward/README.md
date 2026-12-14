# Air Mail

A wave breaks against the lighthouse on Black Skerry. The whole tower recedes into the eye of a puffin, which turns out to be a picture on a stamp. Follow the letter to the Moon and home again.

This is a separate 80-second short written in the same twenty languages as the individual studies. Every scene, surface, character, light, optical effect and sound is generated in code. The work is self-contained. It uses none of the 300 gallery films.

## Render it

Run these commands from the folder that contains `outward`. The first makes a small 480 × 270 screening copy at `build/outward/Air-Mail-480.mp4`. The second makes the 3840 × 2160 master `Air-Mail-4K.mp4`, then an HD edition `Air-Mail.mp4`, a cover and the scene thumbnails.

```sh
python3 -B outward/render.py
python3 -B outward/render.py -w 3840 --hd
```

The scripts build the scene programs, play the score, render the camera moves and check the result. Each completed transition can be reused if you interrupt the run. Use `--force` to replace an assembled version, or add `--fresh` as well to recompute every frame. Allow several GB for the full build and at least 4 GB of available RAM for the rendering processes. The source packages omit rendered media and compiled programs.

The second command also makes twenty 4K prints directly from the scene programs in `air-prints` and collects them on a 6400 × 2880 contact sheet, `Air-Mail.jpg`. To make just the island mail plane and the solar sail, use

```sh
python3 -B outward/prints.py ruby arm64 --build
```

For a smaller experiment try just the first pullback. The output in `build/outward/960/fortran--c.mp4` is four seconds long and silent. Try changing the colours of the waves in the Fortran program or the feathers in the C program, then run the command again.

```sh
python3 -B outward/compose.py fortran c --build -w 960
```

## How the shot works

Each scene has 144 local frames at 24 fps. A new world enters every 96 frames. For its first 48 frames it supplies a moving opening, the lighting around it and the exact position, scale and rotation of the world inside. That earlier scene keeps playing, including its last gestures. The next 48 frames belong entirely to the new scene. In the final 48 it becomes the picture inside the next world.

The first and last scenes meet in the glass of the lighthouse. To begin on a clear view of the sea, the edit starts on the 49th frame of the Fortran transition. The first 48 frames of that transition close the film. The two audio bars also wrap around. The [score notes](conductor/README.md) explain how to hear the music and the effects separately.

Each studio has an executable `track` and `render`. From a studio folder, build first with `./build` if present. Then `./track` writes 48 lines of four numbers. They give the normalised centre, relative image size and clockwise angle in degrees. `./render 1920 1080 60 1` writes one frame of straight RGBA8 to standard output. The last two arguments are the first local frame and the number to emit. Frame indices start at zero.

[compose.py](compose.py) runs the two programs for each transition and feeds their output directly to [window.cpp](window.cpp). The compositor checks that every transparent pixel has a picture underneath it, filters the moving image at several levels of detail and mixes the light in linear colour. [join.py](join.py) assembles the encoded footage without recompressing the 4K picture. It checks the encoded slices of every frame, the presentation clock, motion through all the joins, the stereo timing, the loudness and the HD reduction. [route.json](route.json) sets the order, the suggested code file for each scene and the thumbnail frame.

## The route

| Start | World | Language |
| --- | --- | --- |
| 0:00 | [The Light on Black Skerry](fortran/README.md) | Fortran |
| 0:02 | [Sea Thrift](c/README.md) | C |
| 0:06 | [By Air to the Outer Isles](ruby/README.md) | Ruby |
| 0:10 | [The Brass Iris](java/README.md) | Java |
| 0:14 | [A Letter for Lisbon](javascript/README.md) | JavaScript |
| 0:18 | [The Cloud Line](postscript/README.md) | PostScript |
| 0:22 | [The River Takes Flight](go/README.md) | Go |
| 0:26 | [The Courier Orchid](objc/README.md) | Objective-C |
| 0:30 | [The Tidal Herbarium](kotlin/README.md) | Kotlin |
| 0:34 | [A Sea Within](swift/README.md) | Swift |
| 0:38 | [A Second Seal](lua/README.md) | Lua |
| 0:42 | [A Sea of Ice](opencl/README.md) | OpenCL C |
| 0:46 | [Last light on silver](python/README.md) | Python |
| 0:50 | [A Flock of Stars](r/README.md) | R |
| 0:54 | [Heliotrope](arm64/README.md) | ARM64 assembly |
| 0:58 | [The Orbital Post Office](glsl/README.md) | GLSL |
| 1:02 | [Special Delivery](metal/README.md) | Metal |
| 1:06 | [The Night Clerk](typescript/README.md) | TypeScript |
| 1:10 | [The Lantern Fleet](perl/README.md) | Perl |
| 1:14 | [The Light We Kept](cpp/README.md) | C++ |
| 1:18 | [Return through the lens](fortran/README.md) | Fortran |

## Build environment

The full version was made on an Apple silicon Mac. The ARM64, OpenGL, Metal, OpenCL and Apple framework programs target that platform. The graphics scenes require access to the graphics device. Some studios use C or Objective-C for the drawing surface, compilation, or GPU host. Each scene's notes explain what that language generates and which components help it draw.

* Use Python 3.11 or newer with NumPy and Pillow, FFmpeg with libx264, FFprobe, a C++17 compiler for composition, Tcl and a C compiler for the sound. When running the Python scene with a different interpreter, set `POLYGLOT_PYTHON` to its path.
* Use the Apple command line developer tools, Swift, a C++20 compiler, GNU Fortran, Ghostscript, Go 1.23 or later, a recent JDK and the Kotlin compiler. Set `KOTLIN_LIB` to the library directory of a local Gradle installation. Set `JAVA`, `JAVA_HOME` and `GO` for nonstandard paths.
* Use Node.js 24 or later with `@napi-rs/canvas` available to JavaScript. TypeScript runs directly. Also use Lua with development headers, Ruby with Fiddle, Perl with ExtUtils::Embed, R with development headers, pkg-config and Cairo.
* To experiment with a pair of worlds, you need only those two toolchains, the compositor and the encoding tools. No network lookup or downloaded media are involved.
