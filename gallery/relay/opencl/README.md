# The Bitter Sun

An eight-second performance in OpenCL C for the blood orange shot. Run from this folder on a Mac with Clang, the Apple OpenCL framework and an accessible GPU.

```sh
./play music > glass.pcm
./play world > juice.pcm
./play note > D4.pcm
```

Each command writes 384,000 stereo frames of raw signed 16-bit little-endian PCM at 48 kHz. The script builds into `.work` on demand. The C host in `device.c` compiles and dispatches the kernels and writes their output. All sound, timing, filtering and quantization run on the GPU in `pith.cl`. No media files, plug-ins or picture code are needed.

The glass marimba has a felt strike, a slight rebound, bending and twisting modes and a hollow resonator. The shorter bars sit a little to the right. A single D4 at 293.664768 Hz sounds 20 ms into the note stem and decays naturally.

Picture and music begin 0.75 seconds into the other two stems. Times below are seconds from that point.

| Picture time | Performance |
| --- | --- |
| 0, 0.75, 1.5, 1.875, 2.25 | G4, D5, A5, F5, D5 over Gm9 |
| 3, 4.125, 4.5, 5.25 | E5, B♭4, G4, C5 over C9 |
| 1.01 to 2.56 | The rind flexes. Bursts of friction and low pressure build to maximum compression. |
| 1.302 to 2.679 | The spray uses the same 115 release clocks and size seeds as the picture. Larger pockets pop lower and ring longer. |
| 3.292 to 5.915 | The near drops sweep to the right. Brief pairs of rising bubbles accent the largest glints as the finer fizz subsides. |

The world sounds are an imagined close microphone view of slow motion. The stems leave harmony, bass and room sound to the conductor. On an M4 Pro the absolute peaks were 0.767 for music, 0.607 for world and 0.690 for the isolated note. Driver math can differ slightly.
