# Go · Wild Light

Fifteen original six-second landscape shots, from passing whale sharks to an eclipse on a flooded salt flat. Each shot has a beginning and an end. The intended projection is silent, 1920 × 1080 at 24 fps.

## Build and render

Run from this folder with Go 1.23 or newer. Set `GO` to a Go executable or use `go` on your path. It works offline, disables cgo and keeps the binary and cache under `.work`.

```sh
./build
./render 15 1920 1080 47 1 144 | ffmpeg -v error -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -i - -frames:v 1 eclipse.png
```

`./render ID WIDTH HEIGHT FIRST COUNT TOTAL` writes packed RGB24 to standard output, left to right and top to bottom. The first frame is 0. Use `0 144 144` for the full film, `0 4 4` for four moments across the arc, or a single frame at the poster index in `catalog.json`. Choose a 16∶9 resolution. `WILD_STATS=1` prints setup and frame timings to standard error. `WILD_DRAFT=1` reduces the survey density for quick checks.

## Inside the renderer

All geometry, materials, illumination, motion, atmospheric effects and final pixels come from the original Go source and its standard library. No external textures, images, meshes, maps or other media are loaded. Shell scripts launch the compiler and renderer. Python and FFmpeg are used only for development checks, catalog entries and preview assembly.

- `film.go` selects each location, evaluates the camera and combines the terrain, atmosphere, mirror, water surface and bloom. `math.go` and `detail.go` synthesize the continuous fields, mip levels, foliage and texture detail.
- `terrain.go` samples a world grid more densely near the lens, carries a shadow horizon over the land and projects the visible column spans. `objects.go` adds depth-tested triangles and particles. Location files supply the subject motion, including flexing fins, rolling wheels and falling spray.
- Several views use their own projections. `reef.go` looks down through rippling water, `slot.go` traces canyon walls sideways and `eclipse.go` reflects the advancing lunar limb between raised salt ridges.

These are imaginary places. Atmospheric scattering, waves, reflections and optics are approximations. The eclipse uses enlarged apparent diameters and compressed timing. Thin wings, glints, spray and distant foliage can shimmer at small sizes. Use native resolution for a fair comparison.
