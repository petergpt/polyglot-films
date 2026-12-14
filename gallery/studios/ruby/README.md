# Ruby atelier

Fifteen silent six-second films, each built from a different decorative tradition. Start with **01 The Peacock Window** for rippling stained glass or **15 A Whale Among Stars** for a copperplate engraving that comes to life. The full list, techniques and recommended poster frames are in [catalog.json](catalog.json).

## Run on macOS

The tested setup uses Ruby 2.6.10 with Fiddle, a C11 compiler, pkg-config and Cairo 1.18.4. FFmpeg is only needed for converting the pixel stream to a movie or still. From this directory, build once.

```sh
./build
```

Render the star atlas at native resolution and 24 fps.

```sh
./render 15 1920 1080 0 144 144 | ffmpeg -hide_banner -loglevel error \
  -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -framerate 24 -i - \
  -an -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart whale.mp4
```

Save the peacock poster as a PNG.

```sh
./render 1 1920 1080 96 1 144 | ffmpeg -hide_banner -loglevel error \
  -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -i - \
  -frames:v 1 -update 1 peacock.png
```

The interface is `./render ID WIDTH HEIGHT FIRST COUNT TOTAL`. Frames start at zero. The last argument is the duration in frames of the entire piece. Changing it retimes the action. The output is packed 8-bit RGB, top row first, with no header or padding. Set `PROFILE=1` to log frame times to stderr. Only 02, **The Silk Pond**, is designed for seamless looping.

## How the images are made

Each `filmNN.rb` contains its own Ruby drawing, motion, camera and material equations. For example, the peacock fans out curved panes over several beats, the train turns in perspective, and the gilt scales of the dragon follow a moving spine. Ruby also determines the surface response, from thread highlights and cracked glaze to the change in brightness at each hinge of the gold folding screen.

`atelier.rb` supplies the Ruby drawing vocabulary and builds scalar image expressions. The small C helper in `bridge.c` runs generic Cairo commands, creates noise fields, blurs surfaces, evaluates those expressions in blocks and copies pixels to RGB24. `./build` puts the helper in `.work/`. The renderer does not read photographs, fonts, models, cached frames or other artwork. All variation uses fixed seeds.

The compositions use 1600 × 900 design coordinates. Cairo paths and image fields are evaluated at the requested resolution. Use 16∶9 to preserve the intended proportions. The pieces use stylised illustration, layered projection and simulated material cues. Very fine hatching can disappear at small preview sizes. The native build script targets macOS dynamic libraries.
