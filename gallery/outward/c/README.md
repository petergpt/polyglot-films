# Sea Thrift

A lighthouse lives in the eye of an Atlantic puffin. One blink later the bird hears the colony, turns into the wind and calls from a cliff of pink sea thrift.

| Local frames | Sound cues |
|---|---|
| 8–32 | Let the surf thin as the amber iris and cheek feathers come into focus. |
| 38–48 | A glint crosses the cornea. The lids meet at 42 and open to a different reflection. |
| 56–75 | The puffin dips its head and turns. A gust stirs the crown and flowers. |
| 80–95 | The bill parts, widest at 86. A wave breaks beneath the rock arch at 94. |
| 119–130 | A quick second blink and a last small bill movement. |

Run `./render WIDTH HEIGHT FIRST COUNT` for straight RGBA bytes or `./track` for the lighthouse placement. The scripts build with Clang, C17 and libm. No image assets are needed.

A software camera draws a deforming skin, feather shafts, overlapping wing feathers, articulated bill plates and webbed toes. The iris uses a projected tangent plane. Clouds, waves and eroded headlands are shaded in angular coordinates. The producer supplies the lighthouse through the transparent pupil.
