# Sunday Editions

Fifteen silent travel prints made with PostScript. Each is a single six-second view with a little event of its own. In the Alpine pass the boiler whistles. At Göreme the burner lights the silk. In the last print the observatory above the clouds catches the light of a passing star.

## Run locally

The only rendering dependency is Ghostscript with the `bitrgb` device, 8-bit colour and the transparency operators. I used Ghostscript 10.07.1 on Apple silicon. There is no build step. From this directory, render a chosen frame into a PNG with FFmpeg.

```sh
./render 15 1920 1080 60 1 144 |
  ffmpeg -v error -f rawvideo -pix_fmt rgb24 -s 1920x1080 -i - -frames:v 1 meridian.png
```

The arguments in order are the print number, width, height, first frame, number of frames and total frames in the cut. Use ordinary decimal integers without leading zeroes. Frames start at zero. To make the whole film, pipe the stream into an encoder.

```sh
./render 12 1920 1080 0 144 144 |
  ffmpeg -v error -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 24 -i - \
    -an -c:v libx264 -threads 2 -crf 17 -pix_fmt yuv420p -movflags +faststart scarlet.mp4
```

For a quick check of the full arc, use `./render 4 640 360 0 12 12` and play the result at two frames per second. Each page is exactly width × height × 3 bytes, in top-down RGB order.

## How the prints work

- The numbered `.ps` files hold the actual scenes, animation and palettes. Each defines a `plate` procedure. Change these to direct a new take.
- `press.ps` holds the drawing tools, ink gradients and paper texture. Two arrays of procedural noise provide the fine tooth of the page. Fine fibres and hatching sit on top. All art comes from these programs, including the grain, stars, individual feathers, drops and structural details. No fonts, images, meshes, external data or other assets enter the scene.
- `expose.ps` isolates each page with PostScript save and restore. The time variable `t` runs from 0 to 1 across the entire cut, so a partial range retains its proper position. Every random field has a fixed seed.
- `render` is a small shell launcher. Ghostscript draws at the requested resolution with the setting `-dGraphicsAlphaBits=4`. The alpha washes and screen blends use Ghostscript's PDF transparency operators, so a generic printer or another PostScript interpreter may lack support.
- `catalog.json` gives the titles, techniques and chosen frame numbers.

## Scope

The views are imagined compositions, including those named for real places. Their changing silhouettes, paper grain, angled light and deliberately compressed time belong to an illustrated edition. The geography and historical engineering are interpretive. The prints are composed at 16:9. Other aspect ratios stretch the plate. Each has a beginning and an ending, with no loop or audio track.
