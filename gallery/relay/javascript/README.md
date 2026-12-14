# Monsoon Matinee · JavaScript

Run `./play music`, `./play world` or `./play note` from this directory. Each command writes eight seconds of interleaved stereo signed 16-bit little-endian PCM at 48 kHz to stdout, exactly 1,536,000 bytes. Redirect the stream to a file to keep it.

The shell launcher starts Node.js. JavaScript performs all synthesis, timing, stereo placement, filtering and PCM conversion. Only Node’s built-in filesystem module is needed for output. No build, cached data, picture files, samples or external instruments are required.

## Instrument

A virtual electric piano couples a steel tine to a slightly detuned bar. The hard offbeats drive a nonlinear pickup further, bringing out the short bark. Inharmonic strike modes, felt contact, a moving secondary pickup and shallow stereo tremolo colour the sustain. A damper catches each key as it lifts.

The two measures run at 80 BPM over Gm9 and C9. The melody is D4, F4, G4, D4, B♭3, G3, E3, G3. The first key falls at 1.125 seconds in the stem. The standalone note strikes D4 at 0.020 seconds, starts damping at 1.520 seconds and decays to silence.

## Street

Picture frame zero is 0.750 seconds into the music and world stems. These cue times are measured from that frame.

| Picture time | Cue |
| --- | --- |
| 0.000 s | Rain on the close umbrella at left and awnings across the street, with a second small motor holding to the right |
| 1.726 s | A muffled horn from the queue |
| 3.792 s | The first detached spray at frame 91 |
| 4.292 s | The front wheel reaches the centre of the puddle at frame 103 |
| 4.891 s | The main motor sweeps past the left ear |
| 5.000 s | The auto clears the picture at frame 120 and the remaining droplets fall |

The motor uses uneven combustion pulses, valve ticks, rattling panels and a falling pass-by pitch. The seeded spray follows the picture’s launch times and ballistic arcs. Air bubbles ring on impact. The street and engine are stylised, with an imagined listening position under the umbrella.

All three modes were checked for duration, repeatability, silent endpoints and stereo levels. Music and note peak at 0.73, world at 0.76. The street is quieter on average to leave room for the wet pass.
