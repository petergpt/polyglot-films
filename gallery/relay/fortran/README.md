# Offshore Wind · Fortran

Run `./play music`, `./play world` or `./play note`. Redirect standard output to a file or a raw audio consumer. Each stream contains 384,000 interleaved stereo frames at 48 kHz, signed 16-bit little-endian PCM, with no header. The shell launcher builds into `.work` as needed with GNU Fortran. All synthesis, timing, stereo placement and PCM conversion live in `score.f90`. POSIX `write` handles binary output. There are no sampled sounds, external instruments or picture dependencies.

## Two bars of D minor

Two basses and a cello bow D3 and A3 together. The cello climbs to E4, leans into F4 and settles on D4 with a single octave doubling below it. The last two beats carry only the release and the sound of breaking water.

| Pitch | D3 | A3 | E4 | F4 | D4 |
| --- | --- | --- | --- | --- | --- |
| Picture seconds | 0 | 1.125 | 1.500 | 2.625 | 3.000 |
| Picture frame | 0 | 27 | 36 | 63 | 72 |

Each bow drives travelling waves on two lengths of string. Friction, pressure, vibrato and the onset of bow noise vary over the stroke. Fourteen body resonances and short differences in travel time between the instrument's upper and lower bouts give each player a distinct placement. The separate note is the cello alone, centred on 293.664768 Hz from file time 0.020 s, with the bow lifting at 1.520 s.

## Breaking water

Music and water start the picture at sample frame 36,000. Foreground chop and airborne spray give way to a deepening cavity resonance under the curling lip. The first slap reaches the left edge around picture frame 44. The largest impacts fall near frames 93 and 105, with a final break to the right near frame 123. A moving line of 113 overlapping bursts follows the wave phase used in the picture. Small air pockets ring briefly as they collapse. This is a designed sound for the apparent scale of the shot.

All three streams passed clean-build byte comparisons, bounds and floating-point checks, and in-tool listening. Absolute peaks are 0.762 for music, 0.794 for water and 0.716 for the isolated note. Both channels begin and end at zero.
