/** The paired shutters become feed rollers once the call ends. */
import { Model } from './mesh.ts'
import type { Section } from './mesh.ts'
import { cos, cubic, enamel, exp, glow, max, min, mix, PI, scale, sin, smooth, sqrt, TAU } from './math.ts'
import type { V } from './math.ts'
import { axle, brass, copper, gear, hoop, pin, wheel } from './props.ts'
import { bandBlue, dark, garnet, hematite, lamp, navy, pane, paper, petrol, pilot, red, rim, tin } from './palette.ts'
import { eye, slip } from './motion.ts'

export function pull(f: number) {
  const d = max(0, f - 43)
  return smooth(27, 43, f) * (1 - smooth(64, 81, f)) + .097 * sin(d * .683) * exp(-d * .248)
}
const rx = 1.127, ry = .724
function bezel(m: Model) {
  m.save(scale(rx, ry, 1), () => {
    wheel(m, 0, 0, -.196, 1.408, .307, petrol, 72, .084)
    hoop(m, 0, 0, -.023, 1.348, .039, rim, 86, 6)
    hoop(m, 0, 0, .032, 1.242, .127, rim, 84, 10)
    hoop(m, 0, 0, .082, 1.132, .056, garnet, 84, 7)
    hoop(m, 0, 0, .116, 1.041, .052, dark, 84, 7)
    hoop(m, 0, 0, .148, 1.024, .017, glow(0xffab43), 84, 5)
  })
  for (let j = 0; j < 32; j++) {
    const a = j * TAU / 32, x = 1.234 * rx * cos(a), y = 1.234 * ry * sin(a)
    wheel(m, x, y, .157, .047, .022, hematite, 12, .007)
    if (j % 4 === 0) {
      wheel(m, x, y, .176, .039, .025, tin, 8, .005)
      m.at(x, y, .193, () => m.box(0, 0, 0, .048, .008, .011, dark), 0, 0, a + .52)
    }
  }
}
function shutters(m: Model, f: number) {
  m.memo('bezel', () => bezel(m))
  const shut = smooth(29, 43, f)
  for (let j = 0; j < 32; j++) {
    const a = j * TAU / 32
    if (j % 4 === 0) continue
    const on = sin(4 * a - f * .356) > .233
    m.dot([1.234 * rx * cos(a), 1.234 * ry * sin(a), .186], .036, on ? (f > 42 ? pilot : lamp) : copper, 5)
  }
  if (f < 43) m.save(scale(rx, ry, 1), () => wheel(m, 0, 0, -.01, 1.036, .02, pane, 96))
  if (shut <= .001) return
  const gap = (1 - shut) * ry * 1.071
  for (const s of [-1, 1]) {
    const v = min(1, gap / (ry * 1.039))
    if (v < 1) {
      const a = Math.asin(v)
      const path: Section[] = []
      for (let i = 0; i <= 60; i++) {
        const u = a + (PI - 2 * a) * i / 60
        path.push([1.039 * rx * cos(u), s * 1.039 * ry * sin(u)])
      }
      m.panel(0, 0, .032, path, .046, navy)
      for (let i = 1; i <= 5; i++) {
        const y = gap + .133 * i
        if (y >= ry) continue
        const w = rx * sqrt(1 - (y / ry) ** 2)
        m.box(0, s * y, .054, w * 2, .021, .028, i % 2 ? 0x164160 : petrol, .01)
      }
    }
    const offset = gap + .082 + .091 * smooth(42, 49, f)
    const w = rx * sqrt(max(0, 1 - ((offset - .07) / ry) ** 2))
    if (w > .148) {
      m.at(
        0,
        s * offset,
        .079,
        () => {
          axle(m, 0, 0, 0, .084, 2 * w, copper, 20, .026)
          for (let i = -2; i <= 2; i++) axle(m, i * w * .374, 0, 0, .093, w * .306, brass, 18, .014)
          for (let i = 0; i < 6; i++) {
            const a = i * TAU / 6
            m.rod(
              [-w * .908, .094 * sin(a), .094 * cos(a)],
              [w * .908, .094 * sin(a), .094 * cos(a)],
              .009,
              0x88451f,
              .009,
              5,
            )
          }
        },
        0,
        s * slip(f) * 17.191,
      )
    }
  }
  if (f >= 43) m.box(0, 0, .012, 2.293, .288, .039, dark, .019)
}
function casing(m: Model) {
  m.box(0, -.448, -1.097, 3.87, 3.012, 1.994, garnet, .296, 3)
  m.box(0, -.461, -1.075, 3.791, 2.876, 2.044, red, .274, 3)
  m.box(0, -.428, -.147, 3.673, 2.731, .192, red, .087, 2)
  for (const s of [-1, 1]) {
    m.box(s * 1.779, -.452, -.037, .072, 2.346, .105, rim, .031)
    for (let i = 0; i < 6; i++) pin(m, 1.776 * s, .629 - i * .439, .029, .042, hematite)
    m.box(s * 1.633, -.362, -.023, .104, 2.111, .092, garnet, .046)
    for (let i = 0; i < 8; i++) pin(m, 1.634 * s, .497 - i * .241, .035, .04, rim)
  }
  m.box(0, 1.086, -1.037, 3.646, .128, 1.794, brass, .06)
  m.box(0, 1.203, -1.054, 3.515, .222, 1.66, red, .104, 2)
  m.box(0, -1.438, -.033, 2.946, .558, .238, petrol, .103, 2)
  m.box(0, -1.427, .081, 2.752, .393, .072, dark, .033)
  for (let i = -3; i <= 3; i++) m.box(i * .339, -1.424, .15, .251, .278, .127, navy, .044)
  m.box(0, -1.865, -.769, 3.92, .16, 2.136, brass, .078)
  // A small pressure vessel on the right feeds the chamber.
  m.tube(
    cubic([1.821, .424, -.869], [2.722, .408, -.872], [2.005, 1.653, -1.373], [1.225, 1.204, -1.166], 18),
    .116,
    copper,
    13,
  )
  m.box(2.207, -.823, -.819, .682, 1.728, 1.176, navy, .173, 2)
  for (let i = 0; i < 6; i++) m.box(2.187, -.251 - i * .21, -.263, .438, .083, .121, brass, .041)
  for (const j of [1.304, 1.402, 1.519]) m.cyl(-1.203, j, -.788, .296, .124, j === 1.402 ? navy : brass, .297, 20, .034)
  m.cyl(-1.203, 1.636, -.788, .082, .277, tin, .082, 14)
  m.cyl(1.202, 1.366, -.897, .308, .181, navy, .308, 20, .06)
  m.cyl(1.202, 1.474, -.897, .273, .102, brass, .273, 22, .024)
  for (let i = -2; i <= 2; i++) {
    const x = i * .239
    m.box(x, 1.137, -.135, .131, .124, .093, i % 2 ? bandBlue : paper, .012)
  }
}
const pivot: V = [-1.117, 1.021, 1.168]
export function knob(f: number): V {
  const a = .111 + 1.336 * pull(f)
  return [pivot[0] - .652 * sin(a), pivot[1] + .652 * cos(a), pivot[2]]
}
export function machine(m: Model, f: number) {
  m.at(...eye, () => {
    m.memo('body', () => casing(m))
    shutters(m, f)
    for (const s of [-1, 1]) {
      m.at(1.952 * s, -.331, -.733, () => {
        m.at(0, 0, 0, () => gear(m, .52, .166, brass, 14, 4), 0, 0, .036 * f + slip(f) * 2.786)
        m.at(.438, -.926, 0, () => gear(m, .439, .162, copper, 11, 5), 0, 0, -.045 * f - slip(f) * 3.509)
      }, s * PI / 2)
    }
    for (let i = -3; i <= 3; i++) {
      const on = f > 37 + i && f < 86 + i
      m.dot([i * .339, -1.416, .224], .075, on ? (f > 46 ? pilot : lamp) : (cos(.262 * f + i) > .45 ? lamp : copper), 6)
    }
    m.ball(
      1.202,
      1.654,
      -.897,
      .218,
      .246,
      .218,
      f > 39 && f < 72 ? pilot : (f < 72 || f >= 81) && cos(f * .388) > .131 ? glow(0xff5314) : rubyColor,
      10,
    )
    const a = f * .092 + slip(f) * 4.146
    m.at(-1.208, 1.796, -.791, () => {
      axle(m, 0, 0, 0, .041, .812, brass)
      m.dot([-.381, 0, 0], .092, lamp)
      m.dot([.381, 0, 0], .092, red)
      m.cyl(0, 0, 0, .066, .194, navy, .064, 12)
    }, a)
  })
  const hand = knob(f)
  wheel(m, ...pivot, .197, .348, petrol, 20, .044)
  wheel(m, pivot[0], pivot[1], pivot[2] + .182, .156, .079, brass, 18, .026)
  wheel(m, pivot[0], pivot[1], pivot[2] + .237, .069, .043, navy, 6)
  m.rod(pivot, hand, .071, tin, .061, 12)
  m.rod(mix(pivot, hand, .292), mix(pivot, hand, .412), .099, brass, .095, 12)
  m.dot(hand, .178, red, 9)
}
const rubyColor = enamel(0x90211b)
