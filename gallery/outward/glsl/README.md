# The Orbital Post Office

The sail appears through a tiny lens set in the letter’s red seal. Pull back past the gold teeth and two sprung arms release a courier toward the Moon.

- **0–30** A soft whir turns inside the seal.
- **31–43** The red iris closes.
- **52–74** The jaws swing apart on paired brass pistons.
- **67–79** The engine lights. Acceleration begins at 72.
- **96–143** The blue plume carries the letter into the astronaut’s visor shot.

Run `./build`, then `./track` for the 48 incoming placements or `./render 1920 1080 86 1` for one raw, top-down, straight RGBA8 frame. The arguments are width, height, first frame and count. The previous film is supplied by the compositor.

GLSL traces the ship, paper, gearing and three moving tracks, shades the Moon and generates the exhaust. The C host sets up offscreen OpenGL, computes track placements and streams pixels. Build on macOS with Clang and accelerated OpenGL 4.1. The lens uses four samples per output pixel through 2048 pixels wide and native resolution above that. Lunar relief and exhaust are procedural approximations.
