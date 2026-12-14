# The Rose Court · cpp-05

Run from this directory.

```sh
mkdir -p .work
./play music > .work/music.raw
./play world > .work/world.raw
./play note  > .work/note.raw
```

Each call writes 384,000 stereo frames of signed 16-bit little-endian PCM at 48 kHz, left then right, with no header. The shell script builds and launches `rosa.cpp` with Clang. All notes, gestures, noises, stereo placement and encoding are C++20 with fixed seeds. The program can rebuild from an empty cache and needs no samples, picture files or external assets.

## Guitar

Picture frame 0 starts at 0.75 s in the music and world files. The picture runs six seconds at 24 fps, leaving 1.25 s for the decay. The melody moves from Gm9 to C9 at 80 bpm. Times below are seconds from the first picture.

| Beat | 0 | 1.5 | 2 | 3.5 | 4 | 4.5 | 5.5 | 6 | 7 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Time | 0 | 1.125 | 1.5 | 2.625 | 3 | 3.375 | 4.125 | 4.5 | 5.25 |
| Pitch | G4 | D5 | A5 | B♭5 | G5 | E5 | D5 | C5 | G4 |

Two directions of string vibration feed the wooden soundboard. Flesh, nail, contact width and plucking position shape each attack. A fan of downstrokes and curling returns accelerates from A5 into the E5 release. The hand brushes muted strings and sometimes catches the lower octave. The isolated note is a single D4 at 293.664768 Hz, plucked 20 ms into its own file and left to decay.

## Courtyard

The supporting shoe takes weight at frames 13–14 as the free foot lifts. The sole shears across wet tile through the turns, brakes around frame 129, then the free shoe settles toe to heel around frames 141–142. Six flounces lag behind the hips, opening from frame 15, reaching full spread at 62 and folding in from 92. Wrist releases set gold bands ticking. The same 246 seeded petal flights as the picture drive close rustles and the taps as petals land on water. Short reflections come back from the two sides of the court.
