# Cloud Harbour · Java 14

Run `./play music`, `./play world` or `./play note` here. Each writes 384,000 stereo frames of headerless signed 16-bit little-endian PCM at 48 kHz to stdout. The shell builds into `.work` and starts OpenJDK 25. All synthesis, timing, panning and output are in `Pipes.java`. It uses math, seeded noise and byte I/O, with no recordings, instrument libraries or picture dependencies.

## Wooden pipes

A stopped pipe carries the tune between two slightly detuned open pipes. Each takes a different time to speak. Breath pressure shapes pitch and harmonic colour while filtered turbulence excites the mouth and rim. A quiet pipe an octave lower warms the high notes. The D4 audition begins at 0.020 s and releases at 1.520 s.

## Picture cues

Times below start on the first picture, 0.750 s into both stems. The two bars move from Dm9 to C9 at 80 BPM.

| Seconds | Sound |
| --- | --- |
| 0, 1.125, 1.5, 2.625, 3, 3.75, 4.875 | D4, A4, E5, F5, E5, G5, D5 |
| 0.497 and every 0.993 | The stern oar reverses. Each successive catch follows 0.146 s later. |
| 0.978–1.490 and 3.957–4.469 | Three sails change tack. Rope slips on wooden blocks and the battens snap the cloth taut. |
| 1.918–3.122 | The flock crosses a moving wash of spray. |
| 4.488–5.425 | Eleven pairs of fine metal rings shimmer as the pier lights come on. |

Clean builds reproduced all three streams byte for byte. Peaks were 0.714 for music and the audition, and 0.737 for the ship.
