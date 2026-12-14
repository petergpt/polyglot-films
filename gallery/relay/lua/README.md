# Cinnabar · The flooded reed

Run `./play music`, `./play world` or `./play note`. Each writes exactly eight seconds of headerless 48 kHz stereo PCM to standard output. Samples are signed 16-bit little endian, left then right. Redirect the output to a file or a mixer.

```sh
mkdir -p .work
./play music > .work/reed.pcm
./play world > .work/octopus.pcm
./play note > .work/d4.pcm
```

The shell launcher calls Lua 5.5. Lua computes every sample from equations and fixed seeds, mixes the stereo channels and writes the PCM. Playback needs no picture files, samples, external instruments or cache.

## Reed

`reed.lua` combines a pressure-sensitive reed with a short tube. At the open end a lossy negative reflection returns after half a period. A fractional delay sets the pitch. The opening pressure changes the balance of the odd and even harmonics. A moving water seal sweeps a resonance across them, and short unequal paths give the bell a little width.

The principal line over Am7 and Dm9 at 80 BPM begins on C4. The rising question reaches A4 before relaxing into D4. The isolated D4 uses 293.664768 Hz from 0.020 seconds and releases at 1.520 seconds. Only the phrase bends the pitch.

| Beat | Pitch | Stem seconds |
| --- | --- | --- |
| 0 | C4 | 0.750 |
| 1 | E4 | 1.500 |
| 1.5 | G4 | 1.875 |
| 3 | A4 | 3.000 |
| 4 | F4 | 3.750 |
| 5.5 | E4 | 4.875 |
| 6 | D4 | 5.250 |

## Octopus

`world.lua` gives the animal an imagined close hydrophone sound. The table uses picture time. Add 0.75 seconds for the corresponding stem time.

| Picture seconds | Cue |
| --- | --- |
| 0.23–1.56 | A few wet seals loosen on the left as the mantle stretches and the eyes open. |
| 0.85–3.32 | Tiny gas pockets ring outward from the eyes as the red pigment spreads. |
| 1.23–2.39 | The near arm rolls across stone and shifts grains underneath. |
| 2.24–3.45 | Cup releases alternate with a heavier sweep to the right. |
| 3.96 | A soft intake catches the brief narrowing of the eye. |
| 4.27–5.83 | The raised arm peels free from broad cups to the tip. A few bubbles trail it. |

Each seal has a pressure change before release, a short pitch sweep, turbulence, a low refill knock and small ringing bubbles. Their sizes and positions vary through the gesture. The pigment ripple is a fictional sound cue. The two stems leave accompaniment and room sound to the conductor.
