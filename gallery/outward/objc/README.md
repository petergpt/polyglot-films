# The Courier Orchid

An entire gorge glints inside a bead of water on a wax seal. A scarlet and cream flower unwraps the envelope, then sends it up through a spray of pollen.

| Local frames | Sound cues |
| --- | --- |
| 6–26 | A glassy rim emerges and the waterfall recedes |
| 36–46 | A sun glint crosses the bead as it flattens |
| 48–62 | The inner ribbons spring apart to reveal the letter |
| 63–80 | A gust shakes loose the pollen and lifts the paper |
| 81–116 | A flutter toward the lens, then a suspended beat |
| 117–143 | The letter banks up and right |

Objective-C builds the meshes, painted surfaces, sunlight, optics and particle paths procedurally. The compositor supplies the earlier world through the straight alpha matte. The track follows the projected bead with a rigid image inside its refracting rim.

Run `./build` on macOS with Apple Clang, Foundation and SIMD. `./track` prints 48 transforms. `./render 1920 1080 72 1` writes a single raw RGBA frame to standard output. The full shot has 144 frames at 24 fps.
