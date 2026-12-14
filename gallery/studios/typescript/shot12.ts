/** One Drop. A spring garden wakes under the greenhouse pump. */
import { Lens } from './lens.ts'
import { Clay, Model } from './mesh.ts'

import {
  abs,
  add,
  cos,
  cross,
  cubic,
  enamel,
  fract,
  glass,
  glow,
  hash,
  lerp,
  max,
  min,
  mul,
  norm,
  PI,
  ring,
  sat,
  scale,
  seed,
  sin,
  smooth,
  sqrt,
  sub,
  TAU,
  tone,
} from './math.ts'
import type { Col, V } from './math.ts'
import { axle, brass, coal, copper, gear, ivory, pin, ruby, wheel } from './props.ts'

const green = enamel(0x337664), fern = 0x4f9537, accent = 0xffc45c, porcelain = enamel(0xe7e7b7)
function bladePoint(t: number, u: number): V {
  const f = Math.max(0, sin(PI * t)) ** .654
  return [f * u * (.787 + .376 * t), .124 * sin(t * PI * 1.211) + .084 * u * u * f + .021 * cos(11 * t) * u * u * f, t]
}
const blade = (() => {
  const p = new Clay(), n = 12, w = 6
  for (const s of [-1, 1]) {
    const k = p.p.length / 6
    for (let i = 0; i <= n; i++) {
      for (let j = 0; j <= w; j++) {
        const t = i / n, u = 2 * j / w - 1
        const tangent = sub(bladePoint(min(1, t + .01), u), bladePoint(max(0, t - .01), u))
        const perp = sub(bladePoint(min(.999, max(.001, t)), u + .01), bladePoint(min(.999, max(.001, t)), u - .01))
        p.v(add(bladePoint(t, u), [0, s * .001, 0]), mul(norm(cross(tangent, perp)), s))
      }
    }
    p.sheet(w + 1, n + 1, k)
  }
  return p.done()
})()
function petal(m: Model, l: number, w: number, c: Col, line = false) {
  if (l < .006 || w < .003) return
  m.emit(blade, c, scale(w, l, l))
  if (line) {
    const path: V[] = []
    for (let i = 0; i < 10; i++) {
      const [x, y, z] = bladePoint(.97 * i / 9, 0)
      path.push([x, y * l + .003, z * l])
    }
    m.tube(path, .008 * l, tone(c, 1.34), 5)
  }
}
function bud(m: Model, f: number, t: number) {
  const colors = [0xe5495d, 0xfb6475, 0xff8977, 0xffbb73]
  for (let i = 0; i < 4; i++) {
    const n = 21 - 3 * i
    for (let j = 0; j < n; j++) {
      const d = .048 * i + .027 * hash(41 * j + i)
      const u = smooth(d, .796 + d, f), a = TAU * j / n + i * 2.4
      m.at(0, i * .121, 0, () => {
        const l = (1.768 - .278 * i) * (.216 + .784 * sqrt(u)) * (.949 + .106 * hash(i * 41 + j))
        const w = (.253 - .026 * i) * (.287 + .723 * u)
        m.at(
          0,
          0,
          .053 + .111 * (1 - u) + .153 * u,
          () => petal(m, l, w, tone(colors[i], .934 + .125 * hash(j * 71 + i)), i === 0),
          0,
          -1.437 * (1 - u) - (.196 * i - .088) * u + .014 * sin(t * 11 + j),
          .291,
        )
      }, a)
    }
  }
  const centre = .127 + .873 * smooth(.318, .936, f)
  m.ball(0, .478, 0, .393 * centre, .154 * centre, .393 * centre, 0xffa32e, 12)
  for (let i = 0; i < 91; i++) {
    const d = sqrt((i + .4) / 91) * centre, a = 2.399963 * i
    m.ball(
      .399 * d * cos(a),
      .486 + .14 * sqrt(1 - d * d),
      .399 * d * sin(a),
      .039 * centre,
      .072 * centre,
      .043 * centre,
      i % 4 ? accent : 0xe4771c,
      5,
    )
  }
}
function meadow(m: Model) {
  const rng = seed(1661)
  // Raked light through the iron glazing of the conservatory.
  for (let i = -8; i <= 8; i++) {
    const x = 1.062 * i
    m.box(x, 3.455, -4.19, .109, 10, .156, 0x1d5b49, .026)
    for (let j = 0; j < 6; j++) m.box(x + .521, j * 1.319 - .051, -4.211, 1.097, .084, .114, 0x377768, .019)
  }
  for (let j = 0; j < 48; j++) {
    const x = rng() * 20 - 10, y = rng() * 8 - 1, z = -6.131 - rng() * 3.374
    m.ball(x, y, z, .487 + 1.146 * rng(), .918 + 1.292 * rng(), .922, j % 2 ? 0x92bf57 : 0x508b61, 4)
  }
  for (let i = -13; i <= 13; i++) m.box(i * .743, -.16, 0, .732, .277, 13, i % 2 ? 0x995733 : 0xae673c, .021)
  for (let j = 0; j < 13; j++) {
    const x = j * 1.071 - 6.31, r = .64 + .34 * rng(), y = .164 + .694 * rng()
    m.cyl(x, y * .5, -2.873, r * .496, y, 0xb86438, r * .659, 16, .039)
    m.ring(x, y, -2.873, r * .615, .067, 0xc96238, 19)
    m.cyl(x, y, -2.873, r * .558, .047, 0x492829, r * .558, 14)
    for (let k = 0; k < 13; k++) {
      const a = TAU * k / 13
      m.at(
        x,
        y,
        -2.873,
        () => petal(m, r * (.792 + .947 * rng()), .178 + .09 * rng(), [fern, 0x317055, 0x639848, 0x8cac39][k % 4]),
        a,
        -.384 - 1.102 * rng(),
      )
    }
    for (let k = 0; k < 3; k++) {
      const p: V = [x - .28 + .539 * rng(), y + r * (.828 + .86 * rng()), -2.871 + .253 * rng()]
      m.rod([x, y, -2.873], p, .018, 0x407942, .014, 6)
      m.ball(...p, .083, .09, .079, 0xffb82d, 5)
      for (let a = 0; a < 7; a++) {
        m.at(
          ...add(p, [.126 * cos(a * TAU / 7), .123 * sin(a * TAU / 7), -.017]),
          () => m.ball(0, 0, 0, .07, .099, .05, j % 2 ? ivory : 0xec8377, 5),
          0,
          0,
          a * TAU / 7,
        )
      }
    }
  }
  for (const s of [-1, 1]) {
    m.cyl(s * 4.46, .765, -1.118, .652, 1.486, green, .929, 24, .048)
    m.ring(s * 4.46, 1.521, -1.118, .924, .096, brass)
    for (let j = 0; j < 21; j++) {
      m.at(
        s * 4.46,
        1.52,
        -1.118,
        () => petal(m, 1.977 + 1.964 * rng(), .22 + .239 * rng(), j % 2 ? 0x277443 : 0x4e9743, true),
        rng() * TAU,
        -rng() * 1.559,
      )
    }
    for (let j = 0; j < 24; j++) {
      m.at(
        s * (3.255 + rng() * 2.34),
        .001,
        1.867 + rng() * 1.271,
        () => petal(m, .819 + 1.108 * rng(), .264 + .15 * rng(), j % 2 ? 0x31824b : 0x5b8d31),
        rng() * TAU,
        -rng() * 1.274,
      )
    }
  }
}
function planter(m: Model) {
  m.cyl(0, .086, 0, 1.42, .167, porcelain, 1.452, 44, .052)
  m.ring(0, .177, 0, 1.357, .077, copper, 36)
  m.lathe(
    0,
    .162,
    0,
    [[.813, 0], [.874, .028], [1.244, 1.064], [1.294, 1.251], [1.211, 1.321], [1.063, 1.306], [1.027, .958]],
    green,
    52,
  )
  m.cyl(0, 1.438, 0, 1.155, .136, 0x54311f, 1.155, 40, .023)
  for (let i = 0; i < 121; i++) {
    const r = 1.126 * sqrt(hash(i * 3 + 52)), a = TAU * i * .618
    m.ball(r * cos(a), 1.491, r * sin(a), .078, .06 * hash(i + 3) + .02, .087, [0x71472c, 0x5c3214, 0x834527][i % 3], 4)
  }
  m.ring(0, 1.467, 0, 1.229, .132, brass, 48)
  m.ring(0, 1.253, 0, 1.232, .064, porcelain, 48)
  m.ring(0, .367, 0, .963, .048, ivory, 36)
  for (let j = 0; j < 24; j++) {
    m.at(0, 0, 0, () => {
      m.at(0, .797, 1.123, () => m.ball(0, 0, 0, .086, .328, .041, j % 2 ? brass : ivory, 6), 0, .31, .153 * cos(j * PI))
      m.dot([0, 1.149, 1.216], .041, brass, 5)
    }, TAU * j / 24)
  }
}
function pump(m: Model, t: number) {
  const a = smooth(.139, .364, t)
  m.at(-3.076, 0, 0, () => {
    m.cyl(0, .14, 0, .715, .262, green, .698, 26, .06)
    m.cyl(0, 1.074, 0, .421, 1.784, brass, .428, 24, .042)
    m.cyl(0, 1.146, 0, .436, 1.128, green, .437, 24, .052)
    m.ring(0, .598, 0, .442, .049, copper)
    m.cyl(0, 2.946, 0, .133, 2.256, brass, .136, 20)
    wheel(m, 0, 1.413, .404, .353, .186, brass, 28, .043)
    wheel(m, 0, 1.413, .507, .289, .062, ivory, 24, .021)
    m.at(0, 1.417, .553, () => m.box(0, .102, 0, .039, .251, .024, ruby, .009), 0, 0, -1.187 + 1.836 * smooth(.096, .189, t))
    pin(m, 0, 1.417, .581, .059, 0x333013)
    for (let j = 0; j < 9; j++) {
      const b = .224 + (.85 * PI) * j / 8
      pin(m, .234 * cos(b), 1.41 + .234 * sin(b), .539, .022, 0x594439)
    }
    m.at(0, 2.549, .234, () => gear(m, .428, .069, copper, 13, 6), 0, 0, TAU * a * .81)
    m.at(0, 3.828, 0, () => {
      m.tube(cubic([0, -.161, 0], [0, 1.459, 0], [3.071, 1.332, 0], [3.071, .344, 0], 22), .121, brass, 13)
      m.cyl(0, -.218, 0, .172, .344, green, .172, 16, .037)
      m.cyl(3.074, .312, 0, .182, .297, green, .179, 16, .041)
      m.cyl(3.074, .125, 0, .087, .169, copper, .136, 14)
    }, 1.755 * a)
  })
  const f = sat((t - .109) / .193), drop = .087 + .136 * smooth(0, .109, t)
  if (f < 1) {
    const h = 3.879 - .911 * drop - (2.256 - .911 * drop) * f * f
    m.ball(0, h, 0, drop, drop * (1 + .441 * f), drop, glass(0x47c4c9), 10)
    m.dot([-.083, h + .081, .173], .049, 0xc6ffff)
  }
  for (let j = 0; j < 24; j++) {
    const dt = (t - .302) * 6, h = 1.553 + dt * (1.438 + 3.43 * hash(j + 22)) - 8.241 * dt * dt
    if (dt <= 0 || h < 1.5) continue
    m.dot(ring(dt * (.779 + 1.751 * hash(j + 345)), j * TAU / 24, h), .034 + .038 * hash(j + 77), glass(0x64bfea), 5)
  }
}
function plant(m: Model, t: number) {
  const grow = smooth(.288, .685, t), bloom = smooth(.551, .931, t)
  const head: V = [(.173 + .123 * sin(11 * t)) * grow, 1.633 + 2.839 * grow, .13 * grow]
  const path = cubic(
    [0, 1.385, 0],
    [.638 * grow, 1.464 + .882 * grow, -.16 * grow],
    [-.526 * grow, 1.433 + 2.331 * grow, -.25 * grow],
    head,
    22,
  )
  m.tube(path, .087, 0x548541, 12)
  for (let i = 0; i < 6; i++) {
    const f = smooth(.287 + i * .049, .574 + i * .051, t), p = path[5 + i * 2], a = 1.082 + 2.375 * i
    m.at(
      ...p,
      () => petal(m, 1.875 * f * (1 - .095 * i), .441 * f, i % 2 ? 0x629f36 : 0x4a8a3c, true),
      a,
      -.239 - .935 * (1 - f) + .046 * sin(8 * t + i),
    )
  }
  m.at(
    ...head,
    () => m.save(scale(.116 + .884 * grow), () => bud(m, bloom, t)),
    .18 * sin(7.48 * t),
    .074 + 1.036 * grow,
    .116 * sin(9 * t),
  )
}
function bee(m: Model, t: number) {
  const u = smooth(.463, .957, t),
    land = smooth(.822, 1, t),
    x = lerp(5.18, .526, u),
    y = lerp(3.859 + 1.421 * sin(u * PI) + .523 * u + .161 * sin(t * 31), 4.753, land)
  m.at(
    x,
    y,
    lerp(1.033 + .357 * sin(t * 14.774), 1.054, land),
    () => {
      m.ball(0, 0, 0, .331, .204, .207, enamel(0xfcc038), 10)
      for (const i of [-1, 0, 1]) axle(m, .118 * i, 0, 0, .211 - .016 * abs(i), .058, 0x392a26, 18, .015)
      m.ball(-.263, .052, 0, .137, .166, .174, 0x3b2821, 9)
      for (const s of [-1, 1]) {
        m.dot([-.333, .087, s * .121], .055, 0x190f20, 5)
        m.dot([-.355, .107, s * .161], .014, ivory, 4)
        m.rod([-.273, .156, .048 * s], [-.398, .293, .125 * s], .013, coal, .011, 6)
        m.dot([-.398, .293, .125 * s], .031, coal, 4)
        for (let j = -1; j <= 1; j++) {
          m.rod([.115 * j, -.129, s * .096], [.139 * j - .101, -.274, s * .19], .018, coal, .012, 6)
        }
        m.at(
          .051,
          .121,
          s * .126,
          () => m.ball(.076, .191, s * .068, .133, .268, .048, enamel(0xc7f0d7), 8),
          0,
          s * (.57 + .393 * sin(t * TAU * 19) * (1 - .796 * land)),
          .128,
        )
      }
    },
    -.032,
    0,
    .143 * sin(17 * t),
  )
}
export function film(lens: Lens, t: number) {
  const up = smooth(.319, .812, t)
  const m = lens.begin({
    target: [-.754 + .931 * up, 2.296 + 1.889 * up, .023],
    span: 10.184 - 1.856 * up,
    pitch: .287 + .104 * up,
    yaw: -.297 + .62 * t,
    distance: 21,
    sun: [-.472, 1.044, .746],
    ambient: [.943, 1.028, .846],
    direct: [1.087, .979, .894],
    bounce: [1.159, .831, .52],
    sky: 0xfff6cb,
    ground: 0xfac37b,
    fog: 0xffde97,
    haze: .105,
    hazeStart: -2.056,
    softness: .079,
    focus: .331,
    aperture: 1.704,
    slab: .798,
    contrast: 1.067,
    vignette: .216,
  })
  m.memo('glasshouse', () => meadow(m))
  m.memo('pot', () => planter(m))
  pump(m, t)
  plant(m, t)
  bee(m, t)
  for (let i = 0; i < 115; i++) {
    m.dot(
      [hash(i + 197) * 12 - 6 + .311 * sin(8 * t + i), fract(hash(i * 293) + .21 * t) * 7, hash(i * 13) * 7 - 3.5],
      .009 + .018 * hash(i * 198),
      glow(0xffdc88),
      3,
    )
  }
}
