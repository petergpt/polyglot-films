# Copper Air · Go 06

A low bronze bowl and the sound of prayer flags in *Vespers Above the Valley*.

```sh
./play music > music.s16
./play world > world.s16
./play note > note.s16
```

Each call writes eight seconds of interleaved stereo, signed 16-bit little-endian PCM at 48 kHz. There are 384,000 sample frames and no header. Use Go 1.21 or newer. Set `GO` to the compiler path, or let the shell use `go` on PATH. The first invocation builds under `.work`. The shell only handles the build and launch. All synthesis, timing, filtering, stereo placement and PCM conversion run in Go with the standard library. No recordings, score files, picture code or network connection are needed.

## Music

At 80 BPM the leather mallet strikes D4, C4, A3, G3 and F3 at picture times 0, 1.50, 2.25, 3.00 and 4.50 seconds. The conductor supplies B♭maj9 and Fmaj9 underneath. Pairs of slightly split bronze modes make the tone swell and recede. Upper modes fade at different rates, and a hand damps the preceding bowl at changes of pitch. The single-note mode strikes the same D4 bowl, with a 293.664768 Hz carrier at 0.020 seconds, then lets it ring.

## Picture sound

Picture time starts 0.75 seconds into the music and world files. Wind rolls from the cliff across both ropes. The first flags lift around 0.8–1.2 seconds. The strongest pull moves down the lines around 2.5–3.6 seconds, with short membrane sounds as loose corners fold back. The last flutter is near 5.4 seconds. Swift calls leave the eaves at 1.44 seconds, pass the sun near 4.5 seconds and disappear left. Two passing sets of wingbeats follow the animation rhythm. The whistles and cloth are imagined from the motion.
