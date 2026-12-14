/** Each turn of the table indexes one cake. The nozzle and the cream
 * follow the same Archimedean spiral in three dimensions. */
import { Lens } from './lens.ts'
import { Model } from './mesh.ts'
import {
  abs,
  add,
  cos,
  cubic,
  enamel,
  exp,
  floor,
  fract,
  hash,
  lerp,
  max,
  mul,
  PI,
  ring,
  sat,
  seed,
  sin,
  smooth,
  TAU,
  tone,
  velvet,
} from './math.ts'
import type { V } from './math.ts'
import { axle, brass, copper, gear, ivory, steel, studs, wheel } from './props.ts'

export const loop = true
const pink = enamel(0xf47880), mint = enamel(0x33a99c), cream = velvet(0xffe6bc), cocoa = 0x572a28
const pitch = 3.56, left = -pitch / 2, right = pitch / 2
const syrup = [0xf84b56, 0xffffff, 0x48dbd9, 0xff9092, 0xffb444, 0x983b4d]
function frosting(a: number): V {
  const r = .668 * (1 - a * .914), phi = a * TAU * 2.47 + .86
  return [r * cos(phi), 1.259 + .927 * a + .159 * a * a * a, r * sin(phi)]
}
function pastry(m: Model, flavour: number) {
  const paper = flavour ? 0x30aa9d : 0xe76673
  m.cyl(0, .166, 0, 1.238, .112, brass, 1.32, 48, .039)
  m.cyl(0, .232, 0, 1.26, .061, ivory, 1.26, 48, .019)
  m.cyl(0, .608, 0, .733, .714, paper, .937, 40)
  for (let j = 0; j < 32; j++) {
    const angle = j * TAU / 32
    m.rod(ring(.73, angle, .292), ring(.93, angle, .949), .055, tone(paper, .96 + .22 * (j % 2)), .077, 8)
  }
  m.ring(0, .908, 0, .954, .041, brass, 40)
  m.ball(0, .981, 0, 1.001, .293, 1.001, 0xd77b3b, 14)
  m.cyl(0, 1.068, 0, .941, .185, cocoa, .971, 36, .06)
  for (let i = 0; i < 21; i++) {
    const ang = TAU * i / 21
    m.ball(.925 * cos(ang), 1.062, .925 * sin(ang), .083, .073 + .132 * hash(531 + i), .089, enamel(cocoa), 5)
  }
  m.cyl(0, 1.145, 0, .89, .09, cream, .892, 32, .041)
}
function whirl(m: Model, flavour: number, f: number) {
  if (f < .003) return
  const path: V[] = [], r: number[] = []
  const n = max(2, Math.ceil(94 * f))
  const col = flavour ? 0xffc1b3 : 0xffecca
  for (let i = 0; i <= n; i++) {
    const u = f * i / n, p = frosting(u)
    path.push(p)
    r.push((.299 - .088 * u) * (1 - .767 * smooth(.913, 1, u)))
  }
  m.tube(path, r, velvet(col), 18, true)
  // Twisting strands along the outside make the flutes in the buttercream.
  for (let i = 0; i < 5; i++) {
    const strand = path.map((p, j) => {
      const a = f * j / n, t = a * TAU * 2.47 + .86, d = TAU * i / 5 + 1.79 * a, rr = r[j] * .86
      return add(p, [rr * cos(t) * cos(d), rr * sin(d), rr * sin(t) * cos(d)])
    })
    m.tube(strand, r.map((v) => v * .213), velvet(tone(col, i % 2 ? 1.03 : .964)), 7)
  }
  const rand = seed(flavour ? 781 : 31)
  for (let i = 0; i < 66; i++) {
    const a = rand() * .917, angle = a * TAU * 2.47 + .86, u = rand() * 1.712 - .255, v = .296 - .086 * a
    const visible = a <= f * .948
    const p = add(frosting(a), [cos(angle) * cos(u) * v, sin(u) * v, sin(angle) * cos(u) * v])
    const c = enamel(syrup[floor(rand() * syrup.length)])
    const yaw = rand() * TAU, pitch = rand() * PI, roll = rand() * PI
    if (visible) m.at(...p, () => m.cyl(0, 0, 0, .026, .122, c, .026, 7, .018), yaw, pitch, roll)
  }
}
function cherry(m: Model, squash = 0) {
  m.ball(0, 0, 0, .275 + .024 * squash, .274 - .049 * squash, .27 + .028 * squash, enamel(0xca071a), 14)
  m.ball(.118, .023, 0, .176, .23, .219, enamel(0xd81124), 9)
  m.tube(cubic([.026, .218, 0], [-.096, .398, .012], [-.03, .592, .03], [.227, .674, 0], 9), .023, 0x5f7434, 8)
  m.at(.15, .55, .019, () => m.ball(0, 0, 0, .198, .059, .102, 0x57a553, 7), 0, 0, .435)
}
function frostPress(m: Model, f: number, a: number) {
  const raised = 1 - smooth(0, .079, f) + smooth(.544, .663, f)
  let p = frosting(a)
  const centre = 1 - smooth(.594, .789, f) + smooth(.82, 1, f)
  p = mul(p, centre)
  const y = frosting(a)[1] + .074 + .987 * raised + 1.086 * (1 - a) * raised
  m.at(left + p[0], y, p[2], () => {
    m.cyl(0, .212, 0, .212, .428, brass, .384, 30, .025)
    m.ring(0, .031, 0, .218, .026, copper, 24)
    m.cyl(0, .511, 0, .408, .221, copper, .408, 32, .031)
    m.cyl(0, 1.839, 0, .327, 2.718, steel, .327, 32)
    for (let j = 0; j < 3; j++) m.ring(0, .655 + j * .122, 0, .331, .041, brass, 24)
  })
  m.cyl(left, 4.802, 0, 1.058, 1.767, mint, 1.058, 44, .162)
  m.ring(left, 3.972, 0, .969, .109, brass, 44)
  m.ring(left, 4.157, 0, 1.065, .051, cream, 42)
  m.ring(left, 4.741, 0, 1.063, .052, cream, 42)
  for (let i = 0; i < 12; i++) m.dot([left + cos(i * TAU / 12) * 1.036, 4.443, sin(i * TAU / 12) * 1.036], .084, brass, 5)
}
function pick(m: Model, f: number) {
  const opened = smooth(.099, .228, f) - smooth(.606, .742, f)
  const lift = smooth(.211, .496, f) - smooth(.79, 1, f)
  const y = 3.456 + .719 * lift
  m.cyl(right, y + 1.075, 0, .222, 2.15, steel)
  m.cyl(right, y + .395, 0, .635, .588, pink, .636, 32, .119)
  m.ring(right, y + .159, 0, .588, .059, brass)
  for (const s of [-1, 1]) {
    const a = .353 + .386 * opened
    m.rod([right + s * .4, y + .21, 0], [right + s * a, y - .43, 0], .074, brass, .074, 12)
    m.at(
      right + s * a,
      y - .429,
      0,
      () => {
        m.box(0, 0, 0, .155, .286, .358, mint, .069)
        m.box(-s * .084, -.084, 0, .111, .131, .334, ivory, .04)
        wheel(m, 0, .037, .185, .065, .04, brass, 10)
      },
      0,
      0,
      s * .235 * opened,
    )
  }
  if (f > .487) {
    const load = smooth(.487, .61, f)
    m.at(right, y - .434 + (1 - load) * .839, 0, () => cherry(m))
  }
}
function factory(m: Model) {
  m.box(0, -.265, 0, 29, .721, 2.96, 0x423539, .076)
  m.box(0, -.708, 0, 25, .907, 2.62, mint, .149)
  for (const s of [-1, 1]) {
    m.box(0, -.102, s * 1.481, 27, .148, .171, brass, .06)
    m.box(0, -.761, s * 1.481, 27, .14, .171, copper, .058)
  }
  for (let i = -8; i <= 8; i++) {
    m.box(i * 1.785, -1.177, 1.343, 1.428, .504, .227, pink, .105)
    studs(m, i * 1.785, -1.177, 1.462, 1.119, .23, .043)
  }
  m.box(0, 2.197, -5.43, 25, 13, .24, 0xb37466)
  for (let j = -8; j < 9; j++) {
    for (let i = 0; i < 9; i++) {
      m.box(j * 1.1, -1 + i * 1.11, -5.12, 1.083, 1.087, .35, (i + j) % 2 ? 0xffae9e : 0xffc4ad, .076)
    }
  }
  for (const x of [-6.47, -4.04, .12, 4.048, 6.422]) {
    m.box(x, 2.128, -2.924, .426, 9, .674, mint, .127)
    m.cyl(x - .268, 2.719, -2.392, .16, 9.359, copper)
    for (let j = 0; j < 3; j++) m.cyl(x - .268, j * 2.19, -2.392, .214, .163, brass, .214, 20, .039)
  }
  for (const y of [.38, 4.998, 5.358]) {
    axle(m, 0, y, -3.674, .17, 21, copper, 24)
    for (let j = -4; j <= 4; j++) axle(m, j * 2.4, y, -3.674, .246, .213, brass, 20, .032)
  }
  for (const x of [-5.17, -1.629, 2.054, 5.692]) {
    m.cyl(x, 1.006, -3.714, .813, 3.95, ivory, .813, 24, .116)
    m.ball(x, 2.822, -3.714, .813, .694, .813, pink, 8)
    m.cyl(x, 3.62, -3.714, .26, .392, brass, .233, 22, .033)
    m.ring(x, .649, -3.714, .823, .11, copper)
    m.ring(x, 2.842, -3.714, .819, .103, brass)
  }
}
export function film(lens: Lens, t: number) {
  const a = t * TAU, u = t * 2 + .036, n = floor(u), f = fract(u), move = smooth(.675, .977, f)
  const m = lens.begin({
    target: [.05, 1.605, .037],
    span: 10.65 + .29 * cos(a),
    yaw: -.235 + .093 * sin(a),
    pitch: .165 + .063 * cos(a),
    distance: 22,
    sun: [-.64, 1, .75],
    ambient: [1, .867, 1.021],
    direct: [1.02, 1, .92],
    bounce: [1.25, .75, .69],
    ao: .849,
    softness: .075,
    fog: 0xffb59e,
    haze: .044,
    hazeStart: -1.9,
    focus: .44,
    slab: .723,
    aperture: 1.452,
    contrast: 1.043,
    glow: .7,
  })
  m.memo('bakery', () => factory(m))
  const rail = (n + move) * pitch
  for (let j = -20; j <= 20; j++) {
    const x = j * pitch / 8
    m.at(
      x,
      -.417,
      1.453,
      () => {
        wheel(m, 0, 0, 0, .218, .25, steel, 16, .025)
        wheel(m, 0, 0, .141, .117, .04, copper, 12, .014)
        m.box(0, 0, .181, .039, .18, .037, brass, .012)
      },
      0,
      0,
      -rail / pitch * TAU * 3,
    )
    m.box(x + move * pitch, .072, 0, .414, .081, 2.89, 0x493032, .026)
  }
  for (let j = -3; j <= 3; j++) {
    const x = j * 3.47
    m.at(x, 1.969, -2.98, () => gear(m, 1.051, .285, copper, 17, 6), 0, 0, a * 2)
    m.at(x + 1.721, 1.966, -2.982, () => gear(m, .738, .274, brass, 12), 0, 0, -a * 3)
  }
  const ice = smooth(.066, .548, f)
  for (let k = -5; k <= 3; k++) {
    const s = k + n, x = (s + move) * pitch + left, flavour = (k + 12) % 2
    if (abs(x) > 8.7) continue
    m.at(x, 0, 0, () => {
      m.memo('cake' + flavour, () => pastry(m, flavour))
      if (s > 0) m.memo('cream' + flavour, () => whirl(m, flavour, 1))
      else if (s === 0) whirl(m, flavour, ice)
      if (s === 1) {
        const drop = sat((f - .173) / .223), bounce = max(0, f - .396)
        const off = bounce < .17 ? .119 * abs(sin(bounce * PI / .17)) * exp(-bounce * 5) : 0
        const y = lerp(3.022, 2.492, drop * drop) + off
        m.at(0, y, 0, () => cherry(m, exp(-bounce * 27) * drop * drop), 0, 0, .107 * sin(drop * PI))
      } else if (s > 1) m.at(0, 2.492, 0, () => cherry(m))
    })
  }
  frostPress(m, f, ice)
  pick(m, f)
}
