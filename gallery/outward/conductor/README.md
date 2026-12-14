# A waltz for a letter

The keeper hears a tune in the sound of the sea. It passes through a puffin call, a train whistle and the bright clink of a glass, then turns up again on the far side of the Moon.

The tempo is 90 quarter notes a minute. A beat lasts 16 frames and two bars take four seconds. Each new bar pair belongs to one world, including the two seconds in which that world and its predecessor are moving together. The first bar of the lighthouse music plays at the very end of the film.

## Listen separately

From the folder that contains `outward`, run

```sh
mkdir -p build/outward
outward/conductor/play build/outward/Air-Mail.wav 20 48 3.8
outward/conductor/play build/outward/Theme.wav 20 48 3.8 score
outward/conductor/play build/outward/Foley.wav 20 48 3.8 action
```

The arguments after the output name are the number of worlds, the rotation in frames, gain in dB and an optional choice of layer. The mix, music and effects each pass through the same soft limiter, so the isolated versions are for listening and editing. Use the first command to rebuild the released mix. The files are stereo 24-bit PCM at 48 kHz. Each WAV has an accompanying text file ending in `.notes` with all sound events in score order, before rotation.

## Change the sound

In [score.tcl](score.tcl), `note` takes its time in quarter notes and its pitch in MIDI note numbers. The `effect` procedure takes fractional local picture frames and a centre frequency in hertz. The three opening scenes are in that file. The rest of the music and effects are in [flight.tcl](flight.tcl) and [foley.tcl](foley.tcl).

The [C instrument builder](synth.c) takes the resulting list of notes as text. It produces the paired reeds, bowed voices, wooden notes, glass, sea, bubbles and small sounds of paper and machinery from oscillators, filtered noise, short excitations and resonances. The reverberation uses eight different delay lengths. Starting the room with the end of the performance lets its sound continue when the picture loops.

A POSIX shell, Tcl, Bash and a C compiler with the standard maths library are enough to make the soundtrack. There are no sampled instruments or recordings.
