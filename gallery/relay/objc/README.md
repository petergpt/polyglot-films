# Spring on the Far Bank · objc-07

Run `./play music`, `./play world` or `./play note` in this directory. Redirect stdout to a PCM file. Each invocation sends eight seconds of 48 kHz stereo signed 16-bit little-endian audio, left channel first, without a header. The shell wrapper builds into `.work` with Apple Clang and Foundation when needed.

All synthesis, spatial placement, envelopes and sample output live in `Orchard.m`. The Objective-C classes use local C functions for arithmetic and filter state. The renderer needs no recordings, image files, audio libraries or other programs at playback. FFmpeg wrapped the raw samples for listening. Python measured the outputs and compared a fresh build.

## Silk zither

The instrument combines the modes of a plucked silk string with a second travelling wave carrying the rasp of the pick. Moving the pluck toward the bridge brings out higher partials. Finger pressure changes both the modal pitch and the wave’s return time. A bank of short resonances colours the wooden top. The conductor supplies the harmony.

At 80 BPM the Gm9 bar plays G4, D5, A5 and B♭5 at 0, 1.125, 1.5 and 2.625 seconds of picture time. The Am7 bar answers G5, E5, C5 and A4 at 3, 4.125, 4.5 and 5.25 seconds. The longer notes bend after the attack. The single-note stem plucks D4 at 293.664768 Hz, 20 ms into the file, with a natural decay.

## The orchard

Picture frame zero in the music and world stems is at 0.75 seconds. The branch creaks on the left near picture times 0.25 and 1.12 seconds. The petal releases use the film’s seeded timing between 0.88 and 3.35 seconds. Filtered air and short fluttering brushes sweep right around the 2.58-second gust. A small twig ticks at 2.47 seconds. As the focus moves past the branch, low ripples and short air bubbles carry the lake through the last two seconds.

The world is deliberately close in peak level to the instrument. A starting mix about 12 dB below the music leaves room for the plucks.
