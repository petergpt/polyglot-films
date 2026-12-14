# A Flock of Stars

A photograph recedes into an octagonal prism. The mirrored sky turns, and two dozen airmail letters take flight.

- Frames 10–30 reveal the moving reflections along the glass.
- Frames 43–48 turn a blue-white flash into the first letter.
- Frames 60–78 carry the flock around the bend and bring the lead letter forward.
- Frame 89 catches light on the red seal. The letter banks across the centre through frame 116, then climbs towards the stars.

R generates a nebula, folds it across nine pairs of mirror facets and animates curved paper meshes, printed fibres and moulded wax. A small C rasterizer draws triangles, strokes, light and the straight-alpha lens opening. All textures are made in memory.

Run `./build` with R, its development headers and a C11 compiler installed. `./track` prints the first 48 camera placements. `./render 1920 1080 89 1` writes a single raw RGBA frame to standard output. The opening needs the preceding picture through frame 44.
