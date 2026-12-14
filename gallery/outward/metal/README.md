# Special Delivery

A courier dwindles to a glint in an astronaut’s sun visor. The letter arrives first in reflection, then in person. It taps the glass, shakes loose a fan of dust and springs back. A moment later the astronaut leans in for a closer look.

## Score cues

| Local frames | Action |
|---|---|
| 0–18 | Gold glass and the reflected lunar tender emerge around the incoming view |
| 37–46 | The reflected courier contracts into sunlight |
| 53–69 | Paper skims in from the upper right and turns broadside |
| 74–82 | The letter flexes against the visor. Dust breaks free and the astronaut flinches |
| 96–118 | A quizzical head tilt and a small nod follow the wax seal |
| 119–143 | The envelope drifts away while the helmet turns after it |

## Running the shot

Use a Mac with Metal access and the Xcode command line tools. Run `./build` or let the first command build the Objective-C host in `.work`. Use `./track` for the 48 incoming placements and `./render WIDTH HEIGHT FIRST COUNT` for straight RGBA8 on standard output. Frame numbers are zero-based at 24 fps.

The host shares the placement curve with the compositor and dispatches the shaders. Metal builds the lunar height field, traces the suit and the bent paper, reflects the lander in the gold coating and integrates a denser shutter on the fast envelope. The preceding world must be supplied by the compositor. No external assets are used.
