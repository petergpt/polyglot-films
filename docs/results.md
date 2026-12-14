# All 25 results

Choose an approach to see its six films and open the code that drew each one. The [interactive explorer](https://github.com/petergpt/polyglot-films/releases/download/v1.2.1/polyglot-explorer.zip) also plays them in sync and lets you change the scoring weights.

Quality is the mean of 24 blind AI ratings per approach, out of 100. Estimated AI cost, authoring time and render time are means per six-second film. Lines cover all six films, including shared helpers. The [all-round score](../data/README.md#blind-comparison) rewards lower cost and faster rendering.

| Rank | Approach | Quality | AI cost | Authoring | Render | Lines | All-round |
| ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | [Rust](#1-rust) | **86.88** | $4.45 | 27m 50s | 4m 20s | 7,310 | 80.04 |
| 2 | [PyTorch](#2-pytorch) | 86.47 | $4.26 | 20m 24s | 2m 49s | 6,079 | 81.12 |
| 3 | [Three.js](#3-threejs) | 85.66 | $3.83 | 20m 54s | 55s | 6,350 | 84.19 |
| 4 | [Blender](#4-blender) | 82.66 | $4.13 | 23m 23s | 7m 25s | 5,996 | 74.70 |
| 5 | [Objective-C](#5-objective-c) | 82.35 | $2.79 | 11m 59s | 1m 00s | 5,358 | 82.45 |
| 6 | [SQL](#6-sql) | 82.16 | $4.39 | 22m 22s | 14m 02s | 4,699 | 72.00 |
| 7 | [GLSL](#7-glsl) | 81.75 | $2.49 | 11m 08s | 26s | 4,316 | **84.93** |
| 8 | [C++](#8-c) | 81.73 | $2.34 | 10m 01s | 1m 20s | 4,319 | 81.99 |
| 9 | [TypeScript](#9-typescript) | 80.86 | $2.25 | 10m 07s | 1m 14s | 3,634 | 81.59 |
| 10 | [Fortran](#10-fortran) | 80.78 | $2.32 | 9m 28s | 1m 19s | 4,498 | 81.15 |
| 11 | [Go](#11-go) | 80.60 | $2.38 | 12m 14s | 1m 08s | 6,153 | 81.23 |
| 12 | [Lua](#12-lua) | 80.51 | $2.36 | 10m 29s | 1m 43s | 5,018 | 80.00 |
| 13 | [R](#13-r) | 80.20 | $2.43 | 10m 23s | 1m 41s | 4,045 | 79.58 |
| 14 | [Java](#14-java) | 80.00 | $2.59 | 10m 21s | 57s | 4,548 | 80.65 |
| 15 | [Kotlin](#15-kotlin) | 79.99 | $2.92 | 12m 21s | 1m 17s | 4,679 | 79.08 |
| 16 | [Ruby](#16-ruby) | 79.82 | $1.94 | 9m 27s | 1m 27s | 4,734 | 80.95 |
| 17 | [C](#17-c) | 79.60 | $2.62 | 10m 24s | 1m 18s | 4,580 | 79.28 |
| 18 | [Perl](#18-perl) | 79.51 | $2.62 | 10m 55s | 2m 04s | 4,417 | 77.86 |
| 19 | [Swift](#19-swift) | 79.32 | $3.06 | 12m 32s | 1m 22s | 4,613 | 77.99 |
| 20 | [Python](#20-python) | 78.31 | $2.53 | 11m 07s | 1m 43s | 4,712 | 77.41 |
| 21 | [PostScript](#21-postscript) | 77.99 | $3.74 | 12m 43s | 1m 25s | 4,386 | 75.40 |
| 22 | [JavaScript](#22-javascript) | 77.77 | **$1.79** | **8m 26s** | 1m 45s | **3,201** | 78.79 |
| 23 | [ARM64 assembly](#23-arm64-assembly) | 76.97 | $2.57 | 11m 00s | 1m 52s | 6,866 | 75.73 |
| 24 | [OpenCL](#24-opencl) | 76.23 | $2.37 | 11m 05s | 16s | 3,892 | 81.02 |
| 25 | [Metal](#25-metal) | 75.91 | $2.21 | 10m 37s | **16s** | 3,840 | 81.12 |

The panels use each film’s selected still. Read left to right across each row. The links below each panel open the main scene file. See [the full credits](../data/credits.csv) for individual renderer details and [the run guide](../comparison/) for dependencies.

## 1. Rust

![Rust versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/rust.jpg)

Each Rust program builds the scene, moves its parts, decides which surfaces are visible and calculates their colours. Rust writes every pixel directly into an RGB buffer on the CPU using only the standard library.

[Horse](../comparison/engines/studios/rust-01/scene.rs) · [Cinema](../comparison/engines/studios/rust-02/scene.rs) · [Butterfly](../comparison/engines/studios/rust-03/scene.rs) · [Wave](../comparison/engines/studios/rust-04/scene.rs) · [Dancer](../comparison/engines/studios/rust-05/scene.rs) · [Pelican](../comparison/engines/studios/rust-06/scene.rs) · [Back to results](#all-25-results)

## 2. PyTorch

![PyTorch versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/torch.jpg)

Python scripts use PyTorch to calculate shapes, motion, light and colour across arrays of numbers without a trained model. PyTorch operations on the CPU produce the finished RGB pixels, which the Python driver passes through NumPy and Pillow to FFmpeg.

[Horse](../comparison/pair/studios/torch-01/scene.py) · [Cinema](../comparison/pair/studios/torch-02/scene.py) · [Butterfly](../comparison/pair/studios/torch-03/scene.py) · [Wave](../comparison/pair/studios/torch-04/scene.py) · [Dancer](../comparison/pair/studios/torch-05/scene.py) · [Pelican](../comparison/pair/studios/torch-06/scene.py) · [Back to results](#all-25-results)

## 3. Three.js

![Three.js versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/three.jpg)

JavaScript builds and animates the 3D scenes in Three.js, with custom GLSL shaders for surfaces, light and camera effects. Three.js sends the geometry and shaders to Chromium’s WebGL renderer, which draws each frame on the GPU.

[Horse](../comparison/engines/studios/three-01/scene.js) · [Cinema](../comparison/engines/studios/three-02/scene.js) · [Butterfly](../comparison/engines/studios/three-03/scene.js) · [Wave](../comparison/engines/studios/three-04/scene.js) · [Dancer](../comparison/engines/studios/three-05/scene.js) · [Pelican](../comparison/engines/studios/three-06/scene.js) · [Back to results](#all-25-results)

## 4. Blender

![Blender versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/blender.jpg)

Python uses Blender’s bpy interface to build and animate meshes, materials, lights and cameras, with NumPy helping calculate geometry in every film except the butterfly. Blender’s EEVEE renders the horse, wave and pelican, while Cycles traces light for the street, butterfly and dancer.

[Horse](../comparison/engines/studios/blender-01/scene.py) · [Cinema](../comparison/engines/studios/blender-02/scene.py) · [Butterfly](../comparison/engines/studios/blender-03/scene.py) · [Wave](../comparison/engines/studios/blender-04/scene.py) · [Dancer](../comparison/engines/studios/blender-05/scene.py) · [Pelican](../comparison/engines/studios/blender-06/scene.py) · [Back to results](#all-25-results)

## 5. Objective-C

![Objective-C versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/objc.jpg)

Objective-C methods coordinate each frame, with C functions in the same files doing much of the geometry, motion and shading. Cairo draws the rickshaw, street and courtyard architecture, while custom code draws the horse, butterfly and wave directly and checks triangle depth for the dancer and pelican.

[Horse](../comparison/five/objc/Courser.m) · [Cinema](../comparison/five/objc/Matinee.m) · [Butterfly](../comparison/five/objc/Wing.m) · [Wave](../comparison/five/objc/Offshore.m) · [Dancer](../comparison/five/objc/Court.m) · [Pelican](../comparison/pelican/objc/Pelican.m) · [Back to results](#all-25-results)

## 6. SQL

![SQL versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/sql.jpg)

DuckDB runs SQL that calculates motion, sorts shapes by depth and combines rows with embedded SVG to make one drawing per frame. Python calls resvg through resvg-py to draw paths and gradients, soften droplet shadows on the butterfly’s wing and distort textures on the wave.

[Horse](../comparison/pair/studios/sql-01/scene.sql) · [Cinema](../comparison/pair/studios/sql-02/scene.sql) · [Butterfly](../comparison/pair/studios/sql-03/scene.sql) · [Wave](../comparison/pair/studios/sql-04/scene.sql) · [Dancer](../comparison/pair/studios/sql-05/scene.sql) · [Pelican](../comparison/pair/studios/sql-06/scene.sql) · [Back to results](#all-25-results)

## 7. GLSL

![GLSL versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/glsl.jpg)

GLSL shaders build and animate the shapes, from strands of light on the horse to feathers and wheels on the pelican, and calculate their colours. A C program sets up each draw and builds the pelican’s triangle grids, then OpenGL runs the shaders on the GPU to fill and blend the triangles.

[Horse](../comparison/five/glsl/courser.glsl) · [Cinema](../comparison/five/glsl/matinee.glsl) · [Butterfly](../comparison/five/glsl/butterfly.glsl) · [Wave](../comparison/five/glsl/offshore.glsl) · [Dancer](../comparison/five/glsl/court.glsl) · [Pelican](../comparison/pelican/glsl/rider.glsl) · [Back to results](#all-25-results)

## 8. C++

![C++ versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/cpp.jpg)

C++ choreographs the gallop, splash and turn, models the droplet and breaker, and synchronises the pelican’s legs with the bicycle. Custom C++ code draws paths for the horse and street, calculates wing and wave colours pixel by pixel, and shades triangles for the dancer and pelican without a graphics library.

[Horse](../comparison/five/cpp/courser.cpp) · [Cinema](../comparison/five/cpp/monsoon.cpp) · [Butterfly](../comparison/five/cpp/butterfly.cpp) · [Wave](../comparison/five/cpp/offshore.cpp) · [Dancer](../comparison/five/cpp/rose.cpp) · [Pelican](../comparison/pelican/cpp/rider.cpp) · [Back to results](#all-25-results)

## 9. TypeScript

![TypeScript versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/typescript.jpg)

TypeScript running in Node draws the dancer triangle by triangle, computes the butterfly pixels directly and sends coloured triangles for the pelican to a separate renderer. Canvas draws the horse, street, wave and courtyard. The horse, street and courtyard include SVG-style paths passed to Canvas. The butterfly uses direct colour calculations. Custom C++ turns the pelican triangles into shaded pixels.

[Horse](../comparison/five/typescript/courser.ts) · [Cinema](../comparison/five/typescript/monsoon.ts) · [Butterfly](../comparison/five/typescript/butterfly.ts) · [Wave](../comparison/five/typescript/offshore.ts) · [Dancer](../comparison/five/typescript/court.ts) · [Pelican](../comparison/pelican/typescript/rider.mts) · [Back to results](#all-25-results)

## 10. Fortran

![Fortran versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/fortran.jpg)

Fortran moves the horse and rickshaw, models droplets and surf, and poses the dancer and the pedalling bird. Fortran draws paths, computes the butterfly’s colours directly and shades Pelican’s triangles at four samples per pixel, using a C interface only to write the finished bytes.

[Horse](../comparison/five/fortran/courser.f90) · [Cinema](../comparison/five/fortran/monsoon.f90) · [Butterfly](../comparison/five/fortran/scales.f90) · [Wave](../comparison/five/fortran/wind.f90) · [Dancer](../comparison/five/fortran/court.f90) · [Pelican](../comparison/pelican/fortran/rider.f90) · [Back to results](#all-25-results)

## 11. Go

![Go versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/go.jpg)

Go times the hoof contacts, rickshaw splash, rolling bead and breaking wave, then poses the dancer and drives the bicycle and bird. Go draws strokes and fills, calculates light on scales and water, and uses its own triangle renderers for the dancer and pelican without an external graphics package.

[Horse](../comparison/five/go/courser.go) · [Cinema](../comparison/five/go/matinee.go) · [Butterfly](../comparison/five/go/wing.go) · [Wave](../comparison/five/go/swell.go) · [Dancer](../comparison/five/go/court.go) · [Pelican](../comparison/pelican/go/shot.go) · [Back to results](#all-25-results)

## 12. Lua

![Lua versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/lua.jpg)

Lua sets the timing, shapes the figures and maps reflections, then builds the 3D rider and links the pedals to the wheels for Pelican. Cairo draws the first five films through a C module that blurs and warps layers, while a custom C++ renderer turns Pelican’s triangles into shaded pixels and adds glow.

[Horse](../comparison/five/lua/courser.lua) · [Cinema](../comparison/five/lua/matinee.lua) · [Butterfly](../comparison/five/lua/rain.lua) · [Wave](../comparison/five/lua/offshore.lua) · [Dancer](../comparison/five/lua/court.lua) · [Pelican](../comparison/pelican/lua/rider.lua) · [Back to results](#all-25-results)

## 13. R

![R versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/r.jpg)

R calculates joint positions, water motion and reflections, then builds the 3D surfaces for Pelican and keeps the bird’s feet on the turning pedals. R calls C to draw paths with Cairo and resample layers in the first five films, while a custom C++ renderer turns Pelican’s surface grids into triangles and computes shadows, shading and blur.

[Horse](../comparison/five/r/courser.R) · [Cinema](../comparison/five/r/monsoon.R) · [Butterfly](../comparison/five/r/wing.R) · [Wave](../comparison/five/r/offshore.R) · [Dancer](../comparison/five/r/rose.R) · [Pelican](../comparison/pelican/r/rider.R) · [Back to results](#all-25-results)

## 14. Java

![Java versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/java.jpg)

Java choreographs the gallop and rickshaw, calculates how water bends light and builds the dancer and bicycle rider from moving 3D surfaces. Java2D draws the horse, street, sea spray and courtyard, while Java calculates the butterfly and sea colours directly and draws the nearest visible triangles for the dancer and pelican.

[Horse](../comparison/five/java/Courser.java) · [Cinema](../comparison/five/java/Matinee.java) · [Butterfly](../comparison/five/java/Wing.java) · [Wave](../comparison/five/java/Offshore.java) · [Dancer](../comparison/five/java/Rose.java) · [Pelican](../comparison/pelican/java/Pelican.java) · [Back to results](#all-25-results)

## 15. Kotlin

![Kotlin versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/kotlin.jpg)

Kotlin runs on the Java virtual machine and controls the poses, camera, reflections, folding silk and individual feathers. Java2D draws the horse, street and much of the dancer and court, while Kotlin colours the butterfly and wave pixel by pixel and checks triangle depth for the skirt and the pelican scene.

[Horse](../comparison/five/kotlin/Courser.kt) · [Cinema](../comparison/five/kotlin/Monsoon.kt) · [Butterfly](../comparison/five/kotlin/Butterfly.kt) · [Wave](../comparison/five/kotlin/Offshore.kt) · [Dancer](../comparison/five/kotlin/Rose.kt) · [Pelican](../comparison/pelican/kotlin/rider.kt) · [Back to results](#all-25-results)

## 16. Ruby

![Ruby versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/ruby.jpg)

Ruby poses the figures, maps how drops bend the wing image and builds the bird, bicycle, moving coast and camera for Pelican. Ruby calls C through Fiddle to draw the first five films with Cairo and warp or blur layers, then calls a custom C++ renderer for Pelican’s triangles, shadows and lens blur.

[Horse](../comparison/five/ruby/courser.rb) · [Cinema](../comparison/five/ruby/monsoon.rb) · [Butterfly](../comparison/five/ruby/butterfly.rb) · [Wave](../comparison/five/ruby/offshore.rb) · [Dancer](../comparison/five/ruby/rose.rb) · [Pelican](../comparison/pelican/ruby/rider.rb) · [Back to results](#all-25-results)

## 17. C

![C versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/c.jpg)

C animates the horse’s glowing fibres and the rickshaw, bends light through droplets, and builds moving surfaces for the wave, dancer and pelican. The C code uses Clang vector types to draw strokes, sample colours and shade triangles on the CPU, with its own shadow maps for Pelican and no graphics library.

[Horse](../comparison/five/c/courser.c) · [Cinema](../comparison/five/c/monsoon.c) · [Butterfly](../comparison/five/c/wing.c) · [Wave](../comparison/five/c/offshore.c) · [Dancer](../comparison/five/c/court.c) · [Pelican](../comparison/pelican/c/rider.c) · [Back to results](#all-25-results)

## 18. Perl

![Perl versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/perl.jpg)

Perl choreographs each scene, sends drawing commands and writes the formulas for wet streets, wing ridges, water lenses, waves and reflected ripples. C and Cairo draw the five HD films, compiled C filters run Perl’s formulas in films two to five, and a custom C++ renderer builds and shades Pelican’s triangles.

[Horse](../comparison/five/perl/courser.pl) · [Cinema](../comparison/five/perl/matinee.pl) · [Butterfly](../comparison/five/perl/butterfly.pl) · [Wave](../comparison/five/perl/offshore.pl) · [Dancer](../comparison/five/perl/court.pl) · [Pelican](../comparison/pelican/perl/rider.pl) · [Back to results](#all-25-results)

## 19. Swift

![Swift versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/swift.jpg)

Swift sets the poses, projects the moving rickshaw, calculates the optics of the drops and wave, and models the dress, bicycle and feathers. Apple’s Core Graphics draws the horse, street, spray and courtyard, while Swift colours the butterfly and sea directly, checks depth for the dancer and tests four points per pixel for the pelican.

[Horse](../comparison/five/swift/Courser.swift) · [Cinema](../comparison/five/swift/Matinee.swift) · [Butterfly](../comparison/five/swift/Wing.swift) · [Wave](../comparison/five/swift/Offshore.swift) · [Dancer](../comparison/five/swift/Court.swift) · [Pelican](../comparison/pelican/swift/Pelican.swift) · [Back to results](#all-25-results)

## 20. Python

![Python versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/python.jpg)

Python and NumPy calculate motion, model the curling wave and water lenses, and build the dancer and cycling pelican from 3D surfaces. NumPy and Pillow produce the five HD images with Cairo drawing paths in all but the butterfly film, while a custom C++ renderer shades Pelican’s triangles and applies lens blur.

[Horse](../comparison/five/python/courser.py) · [Cinema](../comparison/five/python/monsoon.py) · [Butterfly](../comparison/five/python/rain.py) · [Wave](../comparison/five/python/offshore.py) · [Dancer](../comparison/five/python/rose.py) · [Pelican](../comparison/pelican/python/rider.py) · [Back to results](#all-25-results)

## 21. PostScript

![PostScript versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/postscript.jpg)

PostScript defines animated paths and image distortions for the first five films, then sends 3D shapes, movement, camera and lighting instructions for Pelican. Ghostscript draws the first five films in layers that C warps, blurs and blends, while for Pelican Ghostscript only interprets the instructions and C++ builds the surfaces, casts shadows and draws every pixel.

[Horse](../comparison/five/postscript/courser.ps) · [Cinema](../comparison/five/postscript/matinee.ps) · [Butterfly](../comparison/five/postscript/butterfly.ps) · [Wave](../comparison/five/postscript/offshore.ps) · [Dancer](../comparison/five/postscript/rose.ps) · [Pelican](../comparison/pelican/postscript/rider.ps) · [Back to results](#all-25-results)

## 22. JavaScript

![JavaScript versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/javascript.jpg)

JavaScript running in Node draws and animates the scenes, including its own code to fill triangles for the dancer and the pelican. The native `@napi-rs/canvas` library draws and combines shapes for the horse, cinema, wave and courtyard, while JavaScript computes the butterfly and pelican pixels directly.

[Horse](../comparison/five/javascript/courser.js) · [Cinema](../comparison/five/javascript/matinee.js) · [Butterfly](../comparison/five/javascript/butterfly.js) · [Wave](../comparison/five/javascript/wind.js) · [Dancer](../comparison/five/javascript/rose.js) · [Pelican](../comparison/pelican/javascript/rider.js) · [Back to results](#all-25-results)

## 23. ARM64 assembly

![ARM64 assembly versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/arm64.jpg)

Assembly controls the shapes, motion and camera, calculates colours directly for the butterfly and wave, and builds the pelican and bicycle in 3D. For the first five, C calls Cairo to draw paths and runs assembly code per pixel, while a custom C++ renderer lights, shades and blurs the triangles in Pelican.

[Horse](../comparison/five/arm64/1-courser.s) · [Cinema](../comparison/five/arm64/2-monsoon.s) · [Butterfly](../comparison/five/arm64/3-butterfly.s) · [Wave](../comparison/five/arm64/4-offshore.s) · [Dancer](../comparison/five/arm64/5-court.s) · [Pelican](../comparison/pelican/arm64/rider.S) · [Back to results](#all-25-results)

## 24. OpenCL

![OpenCL versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/opencl.jpg)

OpenCL C calculates the shapes, movement and lighting, from the butterfly’s overlapping scales to the pelican’s pose, feathers and shadows. A C program launches OpenCL code that calculates each pixel on the default device for the first five films and fills triangles on a GPU for the pelican.

[Horse](../comparison/five/opencl/courser.cl) · [Cinema](../comparison/five/opencl/matinee.cl) · [Butterfly](../comparison/five/opencl/butterfly.cl) · [Wave](../comparison/five/opencl/offshore.cl) · [Dancer](../comparison/five/opencl/rose.cl) · [Pelican](../comparison/pelican/opencl/rider.cl) · [Back to results](#all-25-results)

## 25. Metal

![Metal versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/metal.jpg)

Metal Shading Language code animates and lights each scene, from the horse’s glowing fibres to the pelican’s moving wings. An Objective-C program runs Metal on the GPU, using compute shaders for the first five films and adding triangle drawing and a shadow map for the pelican.

[Horse](../comparison/five/metal/scene1.metal) · [Cinema](../comparison/five/metal/scene2.metal) · [Butterfly](../comparison/five/metal/scene3.metal) · [Wave](../comparison/five/metal/scene4.metal) · [Dancer](../comparison/five/metal/scene5.metal) · [Pelican](../comparison/pelican/metal/rider.metal) · [Back to results](#all-25-results)
