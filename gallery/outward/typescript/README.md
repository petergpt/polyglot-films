# The Night Clerk

The astronaut is calling a post office on the Moon. A clockwork hare pulls the lever. The call screen closes into a pair of feed rollers and out comes a letter that folds itself into a crane. The red seal stays on its breast.

| Local frames at 24 fps | Sound cues |
| --- | --- |
| 27–43 | Ratchet the lever. Latch the two shutters at 43 and let the ears spring. |
| 43–59 | Spin the brass rollers. The envelope tips up between 53 and 65. |
| 67–85 | Three quick paper creases open into flight. |
| 88, 104, 120 | Soft downstrokes. The wings lift high at 96, 112 and 128. |
| 123–130 | A glint grows from the seal. Pass the crane to the harbour at 128. |

Use Node 24 or later. No build step or packages. Run `./render WIDTH HEIGHT FIRST COUNT` for straight RGBA on stdout and `./track` for the first 48 placements. Supply the incoming film in the compositor. The shot is opaque from frame 43.

TypeScript builds the meshes and animates the paper facets by hand. A local version of my Toyworks software renderer handles shadows, depth of field and bloom. Earth uses a stylised procedural surface.
