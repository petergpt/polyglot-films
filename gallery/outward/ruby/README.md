# By Air to the Outer Isles

The living puffin becomes a perforated stamp. A brass handstamp descends, then the sorting hatch opens above a chain of islands. The letter turns over to show its wax seal as a red biplane banks through the mail.

| Local frames | Score cues |
|---|---|
| 0–19 | Wind gives way to the grain of paper and the scalloped edge |
| 30–41 | Brass canceller rushes in and lands at 41 |
| 46–55 | Lift of the handle and first sight of the printed bird |
| 52–76 | Brass runners slide apart and open onto the sea |
| 67–82 | Envelope turns edge-on at 71 and the engine comes into view |
| 83–110 | Letters spin past the lighthouse as the aircraft approaches |
| 111–143 | Rising propeller and a bank across the frame |

Run `./build` once on macOS with Ruby, Fiddle, a C compiler, pkg-config and Cairo. `./track` prints the incoming picture positions. `./render 1920 1080 87 1` writes one frame of straight RGBA. The first frame is entirely transparent. The previous studio’s moving picture must be placed behind the opening by the compositor.

Ruby models the bent paper, envelope, printing, weather, camera and aircraft geometry. A small C bridge batches Cairo calls, runs generic scalar field operations and exports pixels. The plane is projected in three dimensions with depth-sorted faces. The distant landscape is a layered illustration. All artwork is procedural.
