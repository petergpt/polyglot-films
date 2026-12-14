# The Tidal Herbarium

Follow the centre of a tropical blossom into a gilt botanical book. A page curls over a shoal of engraved fish. On the new spread a harbour rises and a sealed letter folds itself into a boat.

| Local frames | Sound cues |
|---|---|
| 5–37 | Gilt stamens draw inward around the shrinking view |
| 38–64 | Paper curls, brushes the binding and lands |
| 54–81 | Two pleated blue panels open, followed by cottages and a lighthouse |
| 62–87 | The envelope sides bend and the flap splits into two sails |
| 89–96 | The boat lifts off, lands in spray and leaves a wake |
| 97–143 | Fluttering pennant, gulls and rolling paper surf |

Run `./build` once. `./render WIDTH HEIGHT FIRST COUNT` writes straight RGBA8 frames to stdout. `./track` writes 48 placements in the producer’s format. Set `KOTLIN_LIB` to the Gradle library directory with the Kotlin compiler and standard library. Use `JAVA` to override the Java executable.

All models, surfaces and movement come from Kotlin. I adapted my studio’s CPU rasterizer for the alpha aperture and curved sheet. The scenery uses cut-paper layers, a bending grid and articulated folds. The folds are choreographed and the water is a moving paper surface. The preceding picture and soundtrack are supplied by the producer.
