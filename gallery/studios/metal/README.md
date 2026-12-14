# Metal · Fifteen moving skies

The camera goes from the scale of a sand grain to the meeting of two galaxies. Each film runs for six seconds at 24 fps. The shots are independent and have an ending.

## Render

On a Mac with Metal GPU access and Apple command line tools, run these commands from this directory. The first command builds the Objective-C host. The second writes the poster frame of *Second Image* as a PNG using FFmpeg.

```sh
./build
./render 3 1920 1080 78 1 144 | ffmpeg -v error -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -i - -frames:v 1 second-image.png
```

To encode the full *Daybreak Array* shot, use

```sh
./render 15 1920 1080 0 144 144 | ffmpeg -v error -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -framerate 24 -i - -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart daybreak-array.mp4
```

The arguments are `ID WIDTH HEIGHT FIRST COUNT TOTAL`. The first frame is zero. The output is tightly packed RGB24 in row order from the top left. For an eight-frame preview spanning an entire scene, pass `0 8 8` as the last three arguments. To extract frames from a final shot, keep the total at 144. Set `PRINT_TIME=1` for GPU timing on standard error. Exit status 78 means the host could not obtain a Metal device.

## Inside the renderer

Each `shotNN.metal` file defines its geometry, materials, lighting, camera and movement. The Metal shaders build every sample from equations and repeatable integer hashes. There are no input textures, meshes, recordings or other media. `sky.metal` supplies ray geometry, a generated 3D noise lattice, stars and common maths. `print.metal` filters bright light through seven resolutions, applies the tone curve and packs the finished pixels. Every scene starts at the requested raster size.

`driver.m` allocates GPU memory, loads the selected source, compiles it at runtime, dispatches the kernels and writes the pixels. Some shots generate lookup fields for atmosphere or geometry. Others accumulate light in integer bins to make particle order immaterial. FFmpeg is needed only for conversion or encoding.

## Limits

These are imagined astronomical events. Time, scale, colours and exposure are chosen for the camera. The galaxy encounter uses test particles and prescribed moving masses. The disk image traces light around a nonrotating black hole. The ring station is an original design. The finite volume samples and fine particulate effects can leave a little grain. GPU and compiler differences can affect individual pixels. The scenes were composed for 16∶9 and tested on an Apple M4 Pro.

`catalog.json` gives each title, shot description, method and recommended poster frame.
