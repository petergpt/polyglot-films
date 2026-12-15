# Which program put the bird there?

We kept each film’s C++ renderer fixed and removed one call from the scene program. The pelican disappeared from both pictures. The bike, waves and coast stayed. Putting the call back restored every pixel of each original frame.

![R and ARM64 assembly at frame 72, before and after removing the call that adds the pelican](frames.jpg)

In [R](../../comparison/pelican/r/rider.R#L41), the call runs [the R routine that builds and poses the bird](../../comparison/pelican/r/plumage.R#L204). Its [C++ renderer](../../comparison/pelican/r/raster.cpp) turns the geometry into pixels. In [ARM64 assembly](../../comparison/pelican/arm64/rider.S#L68), the instruction `bl pelican` calls [a routine written in assembly](../../comparison/pelican/arm64/plumage.inc#L54). That version has [its own C++ renderer](../../comparison/pelican/arm64/raster.cpp).

The experiment isolates the role of the scene program in these two shots. It adds no entries to the scored set. The images are fresh 1280 × 720 renders of frame 72, three seconds into each animation.

## Repeat the test

On an Apple silicon Mac with Python 3.11+, R, the Xcode command line tools and FFmpeg, run this from the repository root. Choose an unused output directory.

```sh
python3 -B docs/pelican/replay.py --out example-frames
swift docs/pelican/figure.swift example-frames
```

The [script](replay.py) works in temporary copies of the two source folders. For each film, it compiles the C++ renderer once, checks that its bytes stay fixed, and renders the original, changed and restored versions. It checks the raw RGB bytes before compression and verifies the saved PNGs. The optional Swift step lays out the four PNGs as a single JPEG.

Add `--strict` to the Python command to check the [recorded 1280 × 720 hashes](frames.json) and the [320 × 180 reference frames](../../comparison/frame-checks.csv). Compiler and library versions can change pixels across machines. The test always requires the restored frame to equal the original on your machine.
