# Meniscus · Python 02

Run `./play music`, `./play world` or `./play note`. Redirect stdout to a file for raw stereo PCM. Each call produces 384,000 interleaved frames at 48 kHz, signed 16-bit little endian, left channel first. The first picture is 0.75 s into the music and world files.

The shell launcher selects Python 3 and limits the math libraries to one thread. Set `POLYGLOT_PYTHON` to select another Python with NumPy. All synthesis, spatialisation and encoding are in `globes.py`. NumPy supplies array arithmetic, transforms and seeded random numbers. Nothing is sampled from a recording, and playback reads no picture files or caches.

## Instrument

Imagine a suspended globe of water tapped by a fingertip. A pressure pulse flattens the drop, the pitch rebounds, then a pair of slightly split resonances move through the meniscus. Faster capillary modes and tiny returning pulses brighten the attack. I varied touch and damping across the seven taps and softened the upper register after listening.

| Chord | Picture seconds | Notes in order |
| --- | --- | --- |
| Dm9 | 0, 1.125, 1.500, 2.625 | D5, A5, E6, F6 |
| B♭maj9 | 3.000, 4.125, 4.500 | D6, C6, A5 |

`note` strikes a single D4 at 0.020 s, with a resting frequency of 293.664768 Hz and a natural decay.

## Sound of the picture

I projected the rolling bead’s motion onto the rotating wing. Crossing a groove makes a tiny slip. Passing a free scale edge flexes it with a deeper sound. Three patches of chitin rustle independently around that moving contact.

The water gathers air, snaps into a liquid bridge, then recoils. The two impacts use the film’s small drop radii. The larger one rings about 1.58 times as long at a lower pitch. The sounds are an imagined close-up.

| Contact | Picture frame | Picture seconds | PCM frame |
| --- | --- | --- | --- |
| Smaller bead | 43 | 1.792 | 122,000 |
| Larger bead | 81 | 3.375 | 198,000 |
