# The Cloud Line

Through a brass carriage window, a sealed letter lifts off the sill. The camera races ahead of a scarlet mail train and turns towards the engine. The envelope rides the exhaust, dives past the lamp and sweeps across the lens over a green gorge.

| Local frames | Cue |
| --- | --- |
| 0–17 | Harbour behind glass, then the rumble of the wheels |
| 18–37 | Paper scraping the sill, a gust and the carriage sweeping left |
| 38–53 | Engine comes into view with a fresh exhaust pulse every second frame |
| 54–83 | A short release from the whistle, then the letter turns edge on |
| 84–116 | Near pass over the headlamp and across the boiler |
| 117–143 | The paper lifts again and the coaches emerge from a tunnel |

PostScript projects the bridge, carriages and a coupled set of three driving wheels through a turning pinhole camera. Individual puffs expand behind the chimney. A curved paper surface carries the edging and seal through each turn.

Run `./track` for the 48 placements or `./render 480 270 100 1` for one frame of raw RGBA. Ghostscript draws the image and FFmpeg unpacks the pixels. The transparent glass clears at frame 37. From that point the renderer can pass raw RGB straight to the opaque RGBA packer. Tested with Ghostscript 10.07.1.
