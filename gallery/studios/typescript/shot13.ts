/** Red Rock Run. Split ramps share their tangent with the flight parabola. */
import { Lens } from './lens.ts'
import { Model } from './mesh.ts'
import type { Section } from './mesh.ts'
import {
  abs,
  atan2,
  cos,
  cubic,
  enamel,
  exp,
  fract,
  glass,
  glow,
  hash,
  ink,
  max,
  PI,
  scale,
  seed,
  sin,
  smooth,
  sqrt,
  TAU,
  velvet,
} from './math.ts'
import type { V } from './math.ts'
import { axle, brass, cloud, coal, crest, hoop, ivory, pebble, pin, steel, wheel } from './props.ts'

const gap = 4.27, L = 4.719, k = .0731, ramp = gap + L, hmax = k * L * L, height = hmax + gap * L * k
const yellow = 0xffce4d,
  race = enamel(0xed3f1c),
  turquoise = enamel(0x00aeb7),
  white = 0xffecd3,
  sand = 0xe69855,
  maroon = 0x743330
const surface = (x: number) => abs(x) < gap ? height - (x * x / gap) * L * k : k * max(0, ramp - abs(x)) ** 2
function bluff(m: Model, x: number, y: number, z: number, h: number, r: number, style: number) {
  const rng = seed(style), sides = 7 + (style & 3)
  m.at(x, y, z, () => {
    for (let i = 0; i < 8; i++) {
      const w = r * (1 - .071 * i + .076 * rng()),
        c = [0xac4731, 0xd87347, 0xe27b4a, 0xbd5035, 0x993e34, 0xdb7142, 0xd56944, 0xe9955d][i]
      m.cyl(0, (i + .5) * h / 8, 0, w, h / 8 + .046, c, w * .972, sides)
    }
    m.cyl(0, h - .012, 0, r * .578, .11, 0xf4ae72, r * .567, sides)
    for (let j = 0; j < 7; j++) {
      const a = TAU * j / 7, d = r * .63, b = .25 * h + .316 * rng() * h
      m.cyl(d * cos(a), b * .5, d * sin(a), r * .234, b, j % 2 ? 0xba553c : 0xd36c42, r * .19, 6)
    }
  }, .11 * style)
}
function succulent(m: Model, x: number, y: number, z: number, h: number) {
  const c = 0x4b894b
  m.cyl(x, y + h * .435, z, h * .101, h * .878, c, h * .091, 12)
  m.dot([x, y + h * .868, z], h * .093, c, 6)
  for (const s of [-1, 1]) {
    const b = .54 + .087 * s
    m.tube(
      cubic([x, y + h * b, z], [x + s * h * .256, y + h * b, z], [x + s * h * .26, y + h * b, z], [
        x + s * h * .26,
        y + h * (b + .205),
        z,
      ], 8),
      h * .064,
      c,
      7,
    )
    m.dot([x + s * h * .26, y + h * (b + .205), z], h * .064, c, 5)
    m.dot([x + s * h * .26, y + h * (b + .268), z], h * .039, 0xff5640, 5)
  }
  for (let i = 0; i < 6; i++) {
    m.cyl(x + .095 * h * cos(i * TAU / 6), y + .44 * h, z + .095 * h * sin(i * TAU / 6), .011, .756 * h, 0x80ac47, .011, 5)
  }
}
function canyon(m: Model) {
  const rng = seed(87809)
  m.box(0, -7.76, 0, 77, 1, 36, 0x3c93a1)
  for (let j = -7; j <= 7; j++) {
    const x = j * 5.616, z = -15.112 - rng() * 8
    bluff(m, x, -4.276, z, 6.298 + rng() * 9.189 - 6.6 * exp(-x * x / 44), 3.215 + rng() * 2.867, j + 979)
    cloud(m, x + 1.369, 8.78 + rng() * 4.334, z - 3.583, rng() * 1.527 + 2.04, 0xffe6c4, j + 4)
  }
  for (const s of [-1, 1]) {
    m.box(s * (gap + 15), -3.742, 0, 29.992, 7.2, 16, 0xbf5835, .172)
    for (let j = 0; j < 9; j++) {
      m.box(s * (gap + 15.117), -.58 - j * .834, 0, 30.107 + .201 * rng(), .691, 15.68, j % 2 ? 0xe08b59 : 0xc86543, .113)
    }
    for (let j = 0; j < 9; j++) {
      bluff(m, s * (gap + .281 + rng() * .237), -7.619, j * 1.818 - 7.3, 5.483 + rng() * 1.411, 1.879 + rng() * .581, j + 712)
    }
    for (let j = 0; j < 13; j++) {
      const x = s * (4.945 + j * 2.123), z = -4.883 - rng() * 4.38
      if (j % 3) bluff(m, x, -.127, z, 1.366 + rng() * 4.8, 1.511 + rng() * 2.113, j + 998)
      succulent(m, x, -.072, -2.514 - rng() * .742, .996 + 2.381 * rng())
      if (j % 4 === 0) succulent(m, x, -.061, 4.177 + rng(), .947 + 1.41 * rng())
    }
    const path: Section[] = [[s * gap, -.36], [s * 32, -.36], [s * 32, 0]]
    for (let j = 0; j <= 24; j++) path.push([s * (ramp - j * L / 24), surface(ramp - j * L / 24)])
    m.panel(0, 0, 0, path, 4.082, sand)
    // Exposed riveted braces carry each launch plank over the softer sandstone.
    for (let j = 0; j < 9; j++) {
      const x = s * (gap + .506 * j), y = surface(x) + .081
      m.box(x, y * .448 - .068, 2.086, .136, y + .31, .153, maroon, .014)
      if (j < 8) {
        const b = x + s * .506
        m.beam([x, -.09, 2.09], [b, surface(b) - .052, 2.09], .096, .083, 0xae5b32, .011)
        m.beam([x, surface(x) - .091, 2.139], [b, surface(b) - .091, 2.139], .133, .113, j % 2 ? coal : yellow, .014)
      }
      pin(m, x, y - .263, 2.177, .039, brass)
    }
    m.box(gap * s, -.197, .073, .139, .337, 4.27, maroon, .017)
    for (let j = 0; j < 3; j++) {
      m.box(gap * s, .522, j * 1.57 - 1.57, .173, 2.257, .146, maroon, .019)
    }
    m.box(gap * s, hmax - .173, 0, .168, .316, 4.198, race, .032)
    for (let j = -7; j <= 7; j++) m.box((gap - .09) * s, hmax - .177, j * .267, .044, .282, .248, j % 2 ? white : race, .013)
    for (let j = 0; j < 68; j++) {
      const x = s * (gap + .442 + j * .407), y = surface(x)
      const slope = atan2(surface(x + .216) - surface(x - .216), .432)
      for (const z of [-.79, .79]) m.at(x, y + .003, z, () => m.box(0, 0, 0, .456, .017, .461, 0xd78548), 0, 0, slope)
      if (j % 2 === 0) {
        for (const z of [-1.978, 1.978]) {
          m.at(
            x,
            y + .013,
            z,
            () => m.box(0, 0, 0, .858, .061, .144, j % 4 ? white : race, .019),
            0,
            0,
            slope,
          )
        }
      }
      for (let j = 0; j < 3; j++) {
        const z = rng() * 3.721 - 1.858
        m.ball(x + rng() * .107, y + .016, z, .032 + rng() * .116, .017, .047, j % 2 ? 0xf8b563 : 0xa1563e, 4)
      }
    }
    for (let j = 0; j < 179; j++) {
      const x = s * (4.339 + rng() * 25.346), z = (j % 2 ? 1 : -1) * (2.269 + 4.54 * rng())
      pebble(m, [x, -.105, z], .059 + rng() * .387, j % 3 ? 0xce6541 : 0xfbb767, j)
    }
    for (let j = 0; j < 3; j++) {
      const x = s * (gap + 1.091 + j * 1.468)
      m.box(x, surface(x) + .851, -1.927, .076, 1.673, .077, maroon)
      m.box(x, surface(x) + 1.466, -1.923, 1.223, .85, .127, 0x382c35, .054)
      for (const k of [-1, 1]) {
        for (const u of [-1, 1]) {
          m.at(
            x + u * .281,
            surface(x) + 1.466 + k * .13,
            -1.844,
            () => m.box(0, 0, 0, .411, .129, .046, yellow, .022),
            0,
            0,
            -k * .687,
          )
        }
      }
    }
  }
  m.box(14.878, 3.523, 0, .343, .277, 5.102, maroon, .047)
  for (const s of [-1, 1]) {
    m.cyl(14.878, 1.788, s * 2.343, .113, 3.634, maroon, .113, 8)
    m.cyl(14.878, .688, s * 2.343, .222, 1.649, yellow, .217, 10)
    m.dot([14.878, 3.68, s * 2.343], .166, brass, 6)
  }
  for (let i = -7; i <= 7; i++) {
    for (let j = 0; j < 3; j++) m.box(14.878, 3.471 - j * .297, i * .302, .117, .295, .3, (i + j) % 2 ? coal : white, .015)
  }
}
function tire(m: Model, side: number) {
  wheel(m, 0, 0, 0, .514, .486, ink(0x201b27), 24, .083)
  for (let j = 0; j < 18; j++) {
    const a = TAU * j / 18
    m.at(0, 0, 0, () => m.at(0, .504, 0, () => m.box(0, 0, 0, .126, .064, .437, 0x35282b, .018), .163), 0, 0, a)
  }
  wheel(m, 0, 0, .254 * side, .368, .041, 0x171926, 22, .021)
  wheel(m, 0, 0, .279 * side, .293, .058, race, 18, .025)
  hoop(m, 0, 0, side * .303, .286, .023, ivory, 20, 5)
  for (let j = 0; j < 6; j++) {
    const a = TAU * j / 6
    wheel(m, .172 * cos(a), .172 * sin(a), .309 * side, .053, .016, coal, 9)
  }
  wheel(m, 0, 0, side * .327, .111, .078, steel, 12, .024)
  pin(m, 0, 0, side * .369, .061, coal)
}
function shell(m: Model) {
  m.box(0, .216, 0, 3.487, .356, 1.518, 0x282532, .087)
  m.box(.016, .493, 0, 3.586, .612, 1.669, race, .152, 2)
  m.box(.031, .691, 0, 3.408, .132, 1.701, turquoise, .058)
  m.box(.358, .829, 0, 2.664, .191, 1.668, race, .091, 2)
  m.box(-.126, 1.153, 0, 1.837, .876, 1.486, glass(0x224358), .191, 2)
  m.box(-.192, 1.581, 0, 2.116, .173, 1.656, race, .083, 2)
  m.box(-.277, 1.648, 0, 1.232, .081, 1.046, turquoise, .041)
  for (const s of [-1, 1]) {
    m.box(.903, .918, s * .422, 1.333, .047, .123, white, .023)
    m.box(-.172, 1.671, s * .432, 1.966, .031, .172, white, .014)
    m.rod([.97, .861, s * .731], [.636, 1.584, s * .75], .076, race)
    m.rod([-1.087, .819, s * .73], [-1.043, 1.566, s * .722], .079, race)
    m.rod([-.277, .853, s * .742], [-.263, 1.576, s * .74], .063, race)
    m.box(-.04, .541, s * .856, .798, .582, .044, turquoise, .021)
    wheel(m, -.051, .544, s * .909, .234, .046, ivory, 22, .021)
    for (let k = 0; k < 5; k++) {
      m.at(
        -.051,
        .544,
        s * .946,
        () => m.panel(0, 0, 0, [[-.062, .045], [.063, .037], [0, .192]], .031, race),
        0,
        0,
        TAU * k / 5,
      )
    }
    m.box(.677, 1.119, s * .88, .128, .172, .351, race, .063)
    for (const x of [-1.168, 1.167]) {
      m.at(x, 0, s * .911, () => {
        crest(m, 0, 0, 0, .709, .124, .226, race, 16)
        crest(m, 0, 0, s * .109, .728, .054, .117, 0x272335, 16)
      })
    }
  }
  m.box(1.803, .341, 0, .218, .231, 1.827, 0x464453, .063)
  m.box(-1.833, .342, 0, .261, .197, 1.741, 0x252134, .071)
  m.box(1.804, .597, 0, .102, .373, .832, 0x161b29, .046)
  for (let i = -2; i <= 2; i++) m.box(1.849, .611, .137 * i, .047, .247, .039, steel, .013)
  for (const s of [-1, 1]) {
    axle(m, 1.814, .619, s * .615, .181, .11, ivory, 18, .041)
    axle(m, 1.891, .621, s * .615, .119, .052, glow(0xffcb76), 14, .019)
    axle(m, -1.817, .606, s * .517, .111, .092, glow(0xf63116), 12, .026)
  }
  m.box(.334, 1.785, 0, .156, .109, 1.409, navy, .048)
  for (let j = -2; j <= 2; j++) {
    axle(m, .376, 1.849, j * .281, .132, .138, coal, 14, .043)
    axle(m, .46, 1.849, j * .281, .098, .063, glow(0xffc46c), 14, .029)
  }
  m.at(-1.331, .942, 0, () => m.save(scale(.813), () => tire(m, 1)), 0, -PI / 2)
}
const navy = 0x18304a
function truck(m: Model, t: number, x: number) {
  const heightAt = (u: number) => {
    const tangent = (surface(u + .004) - surface(u - .004)) / .008
    return surface(u) + .533 * sqrt(1 + tangent * tangent)
  }
  let d = 1.167, slope = 0, wheelY = 0
  for (let i = 0; i < 5; i++) {
    const a = heightAt(x - d), b = heightAt(x + d)
    slope = atan2(b - a, 2 * d)
    d = 1.167 * cos(slope)
    wheelY = (a + b) * .5
  }
  wheelY += .104 * smooth(4.68, 2.917, abs(x))
  const rebound = t - .631, kick = rebound > 0 ? .202 * exp(-rebound * 27) * sin(97 * rebound) : 0
  const suspension = .016 * sin(131 * t) + .021 * sin(83 * t) - kick
  m.at(
    x,
    wheelY,
    .211 * sin(t * 7),
    () => {
      for (const s of [-1, 1]) {
        for (const u of [-1, 1]) {
          m.at(u * 1.167, 0, s * .925, () => m.memo('tyre' + s, () => tire(m, s)), 0, 0, -(x + 17.432) / .535)
          wheel(m, u * 1.167, 0, 0, .11, 1.93, steel, 12)
        }
      }
      m.at(
        0,
        .147 + suspension,
        0,
        () => {
          m.memo('racer', () => shell(m))
          const p: V = [-1.654, .811, -.431], q: V = [-2.118 - .112 * sin(49 * t), 2.079, -.431]
          m.rod(p, q, .021, steel, .017, 6)
          m.at(
            ...q,
            () => m.panel(0, 0, 0, [[0, 0], [-.736, .117 * sin(62 * t)], [-.055, -.327]], .045, turquoise),
            .189 * sin(t * 31),
          )
        },
        0,
        0,
        .011 * sin(64 * t) + .121 * kick,
      )
    },
    .03 * sin(t * 9),
    .013 * sin(36 * t),
    slope,
  )
}
function dust(m: Model, t: number, x: number) {
  for (let i = 0; i < 136; i++) {
    const age = fract(t * 2.67 + hash(i + 83)), at = x - age * 10.69 - 1.162
    if (abs(at) < gap + .094) continue
    const z = (i % 2 ? 1 : -1) * (.887 + hash(i * 227) * age * 2.153)
    const r = (.062 + .466 * hash(i * 47)) * sin(PI * sqrt(age)) * (i % 2 ? .761 : 1)
    const h = surface(at) + r + (.386 + 2.861 * hash(i * 91)) * age * (1 - age)
    m.ball(at + .916 * age, h, z, r * 1.292, r, r, velvet(i % 3 ? 0xf9ae6c : 0xffca88), 5)
  }
  for (let j = 0; j < 43; j++) {
    const u = (t - .616) * 5.971
    if (u <= 0 || u >= 1.039) continue
    const p = gap + u * 4.85 * hash(j * 37 + 12), y = surface(p) + u * (4.073 + 6 * hash(j * 29)) - 12.731 * u * u
    if (y > surface(p)) {
      m.dot([p, y, (j % 2 ? 1 : -1) * (.991 + hash(j * 27) * u * 3.44)], .038 + .06 * hash(j * 57), 0xe69a57, 4)
    }
  }
}
export function film(lens: Lens, t: number) {
  const x = 34.276 * (t - .5), air = exp(-((x * x) / 42.27))
  const m = lens.begin({
    target: [x + .719, 1.138 + air * 1.527 + .369 * smooth(.76, .904, t), 0],
    span: 9.534 + 6.519 * air,
    yaw: .783 - 1.068 * t + .119 * sin(t * TAU),
    pitch: .171 + .159 * cos(t * TAU),
    distance: 53,
    sky: 0x72cee1,
    ground: 0xffd28d,
    horizon: .889,
    sun: [.576, 1, .615],
    direct: [1.138, .958, .804],
    ambient: [.899, .886, 1.12],
    bounce: [1.323, .648, .299],
    haze: .056,
    hazeStart: -2.411,
    fog: 0xffc996,
    focus: .521,
    glow: .832,
    aperture: 1.069,
    slab: .984,
    contrast: 1.093,
    vignette: .201,
  })
  m.memo('mesa', () => canyon(m))
  truck(m, t, x)
  dust(m, t, x)
}
