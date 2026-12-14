# A Sea Within

A bead of water holds the previous paper seascape. As it slips down the bottle, a little folded boat appears on a second sea made of paper. The tilting deck sends the bottle into turquoise water.

| Local frame | Sound cue |
| --- | --- |
| 33–43 | The bead slips past the seal and catches the light |
| 48–65 | A low scrape and the rattle of cork and cord |
| 66 | The bottle clears the lip of the deck |
| 78 | The heavy glass heel strikes the water |
| 85–91 | The splash peaks, then breaks into droplets |
| 96–116 | The bottle bobs and the cork catches sunlight at 107 |

On macOS with Swift installed, run `./build`, then `./track` for the 48 placements or `./render 1920 1080 78 1` for one straight RGBA frame on stdout. All build products stay in `.work`.

Swift generates the meshes, camera, surfaces, spray, optical effects and matte. It uses my earlier Swift geometry and rasterization routines. The splash follows timed wave sheets and ballistic arcs. Refraction samples the rendered scene, so offscreen detail and multiple internal reflections are approximated. No assets are loaded.
