# The Orbital Post Office

Air Mail · cinema cut · world 16 · GLSL

A survey glass catches the moving solar sail. Two bows turn against each other as the camera retreats. The glass swings left, uncovering a tiny lunar courier in a vast brass orrery.

| Local frames at 24 fps | Sound cues |
| --- | --- |
| 4–19 | Gold rim enters. The pointers sweep the vernier. |
| 19–30 | The arm starts to swing. The courier nose appears at 26. |
| 31–39 | Peak the sweep at 31–33. The sail vanishes at 34. The arm clears at 39. |
| 52–74 | The cradle opens. |
| 67–79 | The engine lights. Acceleration starts at 72. |

`survey.glsl` traces the glass, gearing and moving highlights. The C host shares one pose between glass and track. From frame 47 the original launch shader takes over. The astronaut handoff is unchanged.

Run `./build` with Clang and offscreen OpenGL 4.1 on macOS. `./track` gives 48 placements for the incoming film. `./render WIDTH HEIGHT FIRST COUNT` streams straight RGBA8, top row first, for any range of frames 0–143 at 16∶9. The producer supplies the sail behind the transparent glass. Everything else is procedural.
