# The Lantern Fleet

The lunar post office is tucked inside a full moon. A paper crane escapes its glow, skims a dark fleet and lights the sails in a wave. Over the roofs it folds back into a letter.

| Local frame | Sound cue |
| --- | --- |
| 8–24 | A wide harbour opens around the lunar rim |
| 32–40 | A flash releases the crane |
| 48, 64, 80, 96 | Wingbeats crest |
| 59–84 | A splash sends light across the fleet |
| 108–116 | Wings tuck into the envelope around the red seal |
| 119–121 | Warm mist hides the crossing into the brass porthole |

Run `./build` once on macOS with system Perl 5.34, a C compiler, pkg-config and Cairo. `./track` prints 48 placements. `./render 1920 1080 96 1` writes one straight RGBA frame to stdout.

Perl projects the moving paper facets, animates the harbour and places the circular opening. The C binding supplies Cairo primitives, paper grain, bloom, water reflection and RGBA output. The producer supplies the earlier film behind the opening and the final sound.
