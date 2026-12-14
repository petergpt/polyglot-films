# A Letter for Lisbon

The reflected parachute gives way to a real envelope on a wet tram windscreen. The blade takes it for a ride, then releases it over the Tagus.

| Local frame | Sound and action |
| --- | --- |
| 4–9 | Rain beads and the brass rim appear |
| 9–27 | The wiper sweeps left and catches the letter |
| 44 | The linkage reverses above the headlamp |
| 59–71 | A gust lifts the letter, shaking out drops as it turns over |
| 84–86 | Closest flutter of paper and a glint on the seal |
| 97–143 | Petals lift and the tram climbs towards the camera |

Run `./track` for the 48 placements. `./render 1920 1080 84 1` writes one frame of straight RGBA. No build is needed. Tested with Node.js 24 and `@napi-rs/canvas` 0.1.100. Install it with `npm install --no-save @napi-rs/canvas@0.1.100` in the gallery folder.

JavaScript creates the illustration, projects the downhill street and trolley wire, bends the paper and samples an inverted view through wet cobblestones. Skia rasterises the drawings. The city is imagined and the moving reflection uses a tracked matte. No external assets are loaded.
