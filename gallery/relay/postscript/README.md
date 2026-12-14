# The Stone Breath

The PostScript part for *Alignment at Giza* starts with A3 over B♭maj7. As the crescent closes, a low D gives up its air. G3 enters at totality and swells into the returning light over Csus2.

Run from this directory with Ghostscript on the path.

```sh
./play music > flute.pcm
./play world > avenue.pcm
./play note > D4.pcm
```

Each file is 384,000 interleaved stereo frames at 48,000 Hz, signed 16-bit little endian, with no header. The shell only chooses the program and launches Ghostscript. PostScript generates every sample, mixes the two channels, removes DC and sets a single gain for the take. No input assets or picture files are needed.

## Flute

In `flute.ps`, the same breath pressure shapes six harmonics and a turbulent jet. Damped resonators pick out the hollow bore, the rough stone edge and a small puff at the finger holes. Two short reflections give the ends of the tube slightly different colours. The D4 test speaks at 0.020 s and releases at 1.520 s.

| Film frame | Stem time in seconds | Pitch |
| --- | --- | --- |
| 0 | 0.750 | A3 |
| 36 | 2.250 | F3 |
| 54 | 3.000 | D3 |
| 72 | 3.750 | G3 |
| 117 | 5.625 | D4 |
| 126 | 6.000 | C4 |

## Avenue

`avenue.ps` gives the fluted columns two slightly different wind resonances. Grains tap the paving, then skip to the right. Four birds use the illustrated wing phases and screen positions, with calls crossing the pyramid between frames 11 and 122. The air draws inward as the sun closes. Two clusters of stone-like overtones follow the last bright bead on the left at frame 69 and its return on the right at frame 74. The brief hush between them marks the centre of the eclipse.
