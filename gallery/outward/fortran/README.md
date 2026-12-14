# The Light on Black Skerry

A tiny world glows inside a Fresnel lens. Slip past its brass cage to find the keeper’s tower on an Atlantic rock. A comber hits the stack and a gannet banks through the falling spray.

For the score, catch the glass at frame 14, the first sweep at 44, open wind at 54, the impact at 66 and its highest jet at 85. A second flash near 92 carries the gannet past the camera at 100–112. The outer reef answers at 125.

GNU Fortran computes the optical matte and camera track, intersects the tower and sea, traces airborne water and animates the gannet’s wing surfaces. Waves and optics use procedural approximations. The incoming scene is supplied at composition time. No asset files are needed.

Run `./build` with gfortran and a POSIX shell. `./track` prints the first 48 placements. `./render WIDTH HEIGHT FIRST COUNT` streams unpremultiplied RGBA8 for the requested range within 144 frames at 24 fps.
