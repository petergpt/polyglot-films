# The Wishing Pearl

The TypeScript part of Relay pairs a bright bowed fiddle with the sound of a lacquer dragon carrying a pearl over the rooftops. Node.js 24 runs the TypeScript directly. The shell launcher only selects the directory and starts Node. All oscillators, filters, envelopes, timing and stereo placement live in sound.mts. There are no samples, libraries, external assets or build steps.

## Play

Run one command per part. Each writes eight seconds of raw stereo PCM, 48 kHz, signed 16-bit little-endian, 1,536,000 bytes. Redirect the stream to a file or a mixer.

    ./play music > music.pcm
    ./play world > world.pcm
    ./play note > note.pcm

## Music

Two bars at 80 BPM run from Dm9 into Am7. A rounded travelling corner on the string excites resonances of a small skin soundboard. The bow reverses, grabs and releases. Its contact point, pressure, rosin noise and finger vibrato vary over each stroke. Fast slides and turns decorate the nine lead pitches. The separate D4 starts at 0.020 s, uses a nominal 293.664768 Hz and releases at 1.520 s.

## World

Picture and music start 0.750 s into their files. The times below are relative to picture frame zero. Timing comes from the picture source and frame proofs. The sound runs independently.

| Frames | Seconds | Cue |
| --- | --- | --- |
| 0–143 | 0–6 | Ceramic clicks travel down the 29 scale collars with the body wave. Air sweeps follow the paws and whiskers. |
| 28–54 | 1.167–2.250 | Three glass rings gather, then the pearl springs out. |
| 44, 122 | 1.833, 5.083 | Two quiet hinge clicks mark the blinks. |
| 54–103 | 2.250–4.292 | A moving whistle and a trail of small sparks climb away from the closing jaw. |
| 103, 108, 119, 130 | 4.292, 4.500, 4.958, 5.417 | Gold, rose, blue and gold shells open in turn. Each has a pressure front, two roof echoes and 109 panned sparks. |

The fiddle and effects are stylised acoustic models. I auditioned the parts separately and together, then revised the bow attack, scale balance and firework tails. No accompaniment is embedded in the stems.
