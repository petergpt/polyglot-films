# The Rain Carver · Perl

Run `./play music`, `./play world` or `./play note` and redirect stdout to a file. The three calls each write eight seconds of interleaved stereo PCM at 48 kHz, signed 16-bit little-endian, without a header. That is 384,000 sample frames or 1,536,000 bytes. The executable is self-contained Perl 5. It uses elementary math, the standard library, fixed random seeds and no samples, external synthesis tools or picture files.

## Instrument

A ceramic ocarina starts almost in a whisper. A turbulent jet excites the main cavity tone, with lip pressure shaping the weak upper harmonics. Separate filters shape the airy attack, the finger aperture and a higher ceramic resonance. Breath, pitch and intensity shift together as the player reaches A4 and relaxes through E4. The short reflections are local to the hands. Harmony and the larger acoustic space belong to the conductor.

At 80 BPM, the first bar over Fmaj9 plays A3, C4, G4 and A4 on beats 0, 1.5, 2 and 3.5. The second over Am7 plays E4 and C4 on beats 4 and 6. The isolated note uses the same instrument with a steady D4 centre of 293.664768 Hz from 0.020 s, releasing at 1.520 s.

## World

Picture and music start 0.750 s into the two performance stems. Times below are relative to that frame.

| Picture time | Cue |
| --- | --- |
| 0.000 s | Rain patters on leaves and a flock calls across the quieter falls on the left. |
| 0.625 s | The eyelid starts to move. A low granular scrape shifts through three resonances, with smaller cracks and a glint from the iris. |
| 1.708 s | The tear forms at frame 41. Accelerating drops thicken into a column as the rain clears. |
| 3.375 s | At frame 81 the column hits the pool. A low pressure pulse gives way to stereo spray and rising bubble tones. |
| 3.15–5.62 s | Twelve lotus cups unfold. Their individual positions, sizes and opening curves set the timing, pitch and stereo placement of the petal rustles. |

After listening, I rounded the ocarina attacks, reduced the upper harmonics and broadened the splash. Peak amplitudes are 0.718 for music and note and 0.764 for world. The water has a brief loud peak around 3.41 s of picture time.
