# A Second Seal

The red wax seal meets a curious harbour seal. Watch the pup tuck its chin, bump the floating bottle and follow the bubbles toward us.

- 10–31. The swell closes overhead and daylight breaks through the kelp.
- 34–48. The last silver seam runs up the glass toward the cork.
- 54–76. The pup slips between the fronds and lifts its nose.
- 78–80. A tiny tap on hollow glass.
- 81–97. The yacht tips into a roll and sheds a cloud of trapped air.
- 103–124. A softer breath of bubbles, a blink and a look straight into the lens.

Lua 5.5 generates the swimming spine and pelt, the articulated flippers, the folded letter, glass, kelp and wave opening. The C host rasterises those meshes and integrates light through the water. Glass uses screen-space transmission, so reflections outside the frame are approximated.

Run `./build` with Clang, Lua headers and `pkg-config`. Then `./render WIDTH HEIGHT FIRST COUNT` streams straight RGBA. `./track` prints the 48 incoming placements. No external assets.
