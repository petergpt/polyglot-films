# Courser · ARM64

Use Apple Silicon macOS and Apple Clang. The shell launcher builds the executable inside `.work` on demand. All synthesis, scoring, stereo placement and PCM conversion live in `concert.S`. It uses NEON for four simultaneous oscillator samples and scalar floating-point instructions for the air and friction filters. The only external routine writes the finished bytes to stdout.

```sh
mkdir -p .work
./play music > .work/music.s16
./play world > .work/world.s16
./play note  > .work/note.s16
```

Each output contains 384,000 stereo frames of signed little-endian 16-bit PCM at 48 kHz. Music and world have 0.75 seconds before picture and 1.25 seconds after it. The isolated D4 starts at 0.020 seconds, with its main mode at 293.664768 Hz, and decays freely.

## Wooden bars

A felt mallet excites paired bending modes, shorter twisting modes, the rack and an air column that blooms under each bar. The harder strikes bring out the upper partials. Two very quiet returns on C5 and G4 build momentum between the principal notes. Times below are seconds from picture start.

| Principal pitches | Onsets |
| --- | --- |
| B♭3, F4, C5, D5 | 0, 1.125, 1.500, 2.625 |
| A4, B♭4, G4, D4 | 3.000, 3.750, 4.500, 5.250 |

## Footfalls and light

The actual stride clock sets the timing. The far hind, near hind, far fore and near fore strike in that order. Pressure builds before each contact, followed by a hollow rim, a delayed heel and 39 scattered ringing droplets. The clops grow sharper and stronger as the heel interval shortens. Brief pulses of filtered air give the muzzle a fluttering exhale after the front pairs. Narrow rising bands travel toward the head while the spray falls back to the left.

| Hind pair | Fore pair |
| --- | --- |
| 0.390, 0.604 | 1.150, 1.359 |
| 2.187, 2.401 | 2.948, 3.156 |
| 3.985, 4.199 | 4.745, 4.954 |
| 5.782, 5.996 | The last near hind lands just before the cut. |

A clean rebuild matched all three outputs byte for byte. Peak amplitudes were 0.784 for music, 0.735 for world and 0.679 for note. The Foley is an imagined close recording of the slow-motion picture.
