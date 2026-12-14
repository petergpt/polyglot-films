/** The Brass Section. A twelve-beat mechanical score. */
import { Lens } from './lens.ts'
import { Model } from './mesh.ts'
import type { Section } from './mesh.ts'
import {
  abs,
  add,
  atan2,
  blend,
  cos,
  cubic,
  enamel,
  exp,
  floor,
  fract,
  glass,
  glow,
  hash,
  len,
  lerp,
  mix,
  mul,
  norm,
  PI,
  point,
  ring,
  rotZ,
  sin,
  smooth,
  sqrt,
  sub,
  TAU,
  velvet,
} from './math.ts'
import type { Col, V } from './math.ts'
import { axle, brass, coal, copper, hoop, ivory, pin, ruby, steel, wheel } from './props.ts'

export const loop = true
const plum = 0x331433,
  bg = 0x201736,
  pink = velvet(0x9e1235),
  teal = 0x074051,
  torch = glow(0xff9833),
  shell = [enamel(0x1484c7), enamel(0xe63024), enamel(0x16b889)]
const keyColors = [0xe93425, 0xf57718, 0xfbba29, 0x93be1b, 0x08a770, 0x17aab1, 0x2581ce, 0x7947cd, 0xd12f77]
function star(m: Model, x: number, y: number, z: number, r: number, c: Col) {
  const pts: Section[] = []
  for (let i = 0; i < 10; i++) {
    const a = i * TAU / 10 + PI / 2, d = i % 2 ? r * .46 : r
    pts.push([d * cos(a), d * sin(a)])
  }
  m.panel(x, y, z, pts, .035, c)
}
function stage(m: Model) {
  m.box(0, 4.98, -4.84, 29, 13, .87, bg)
  for (let k = -6; k <= 6; k++) {
    const h = 7.78 - abs(k) * .482
    m.box(k * .811, h * .5, -4.257, .785, h, .252, k % 2 ? teal : 0x102f44, .055)
    for (const s of [-1, 1]) m.box(k * .811 + .344 * s, h * .5, -4.135, .023, h, .042, brass)
    m.box(k * .811, h - .069, -4.125, .72, .12, .071, copper)
  }
  for (let j = 0; j < 13; j++) {
    const a = j * PI / 12
    const b = PI / 24
    const r = 3.781
    m.panel(
      0,
      2.614,
      -4.059,
      [[0, 0], [r * cos(a - .85 * b), r * sin(a - .85 * b)], [r * cos(a + .85 * b), r * sin(a + .85 * b)]],
      .071,
      j % 2 ? 0x782341 : 0x421e49,
    )
    m.rod([0, 2.614, -3.976], [r * cos(a), 2.614 + r * sin(a), -3.976], .038, copper, .018, 6)
  }
  for (const r of [3.76, 3.913, 4.193]) {
    hoop(m, 0, 2.614, -3.889, r, r === 3.913 ? .134 : .049, r === 3.913 ? plum : brass, 66, 7, 0, PI)
    for (const s of [-1, 1]) m.cyl(s * r, 1.307, -3.889, r === 3.913 ? .134 : .049, 2.614, r === 3.913 ? plum : brass)
  }
  for (let j = 0; j < 4; j++) {
    const r = 2.659 - j * .197
    hoop(m, 0, 2.614, -3.894, r, .044, j === 0 ? brass : copper, 48, 7, 0, PI)
  }
  for (const s of [-1, 1]) {
    for (let j = 0; j < 13; j++) {
      const x = s * (5.183 + j * .578)
      m.cyl(x, 4.358, -3.661 + .203 * cos(3.06 * j), .411, 9.839, j % 2 ? pink : velvet(0xb11039), .616, 16)
    }
    m.tube(
      cubic([s * 4.037, 9, -3.013], [s * 4.643, 6.286, -3.003], [s * 5.526, 3.22, -2.816], [s * 8.713, 3.26, -2.613]),
      .185,
      pink,
    )
    for (let i = 0; i < 4; i++) {
      m.tube(
        cubic([s * (4.097 + i * .221), 9, -2.912], [s * 4.98, 5.667 - i * .451, -2.956], [
          s * 5.655,
          3.665 - i * .351,
          -2.446,
        ], [s * 8.713, 3.316 - i * .122, -2.226]),
        i % 2 ? .041 : .086,
        brass,
      )
    }
    for (let j = 0; j < 5; j++) {
      const h = 3.31 + .487 * j, x = s * (4.64 + j * .343)
      m.cyl(x, h / 2, -2.715, .177, h, copper, .177, 14)
      m.cyl(x, h - .19, -2.715, .215, .105, brass, .215, 16)
      m.box(x, h - .501, -2.55, .212, .255, .052, coal, .021)
      for (const y of [.39, 1.131]) m.ring(x, y, -2.715, .176, .038, brass, 12, 5)
    }
  }
  m.box(0, -.57, 0, 28, 1, 21, plum)
  for (let j = -22; j <= 22; j++) m.box(j * .533, -.085, 0, .52, .171, 9.03, blend(0x97462b, 0x6b3122, hash(441 + j)), .014)
  m.box(0, -.36, 4.547, 24, .668, .219, teal, .056)
  for (const y of [-.087, -.63]) m.box(0, y, 4.637, 24, .089, .117, brass, .032)
  for (let j = -23; j <= 23; j++) m.dot([j * .453, -.366, 4.662], .091, torch, 6)
  m.cyl(0, .261, -.442, 2.337, .511, enamel(0x9a1721), 2.337, 52, .059)
  for (const y of [.058, .431]) m.ring(0, y, -.442, 2.309, .048, brass, 54, 6)
  for (let i = 0; i < 23; i++) {
    const a = i * PI / 22
    m.dot([2.336 * cos(a), .244, 2.336 * sin(a) - .442], .059, torch, 5)
  }
}
function marquee(m: Model, b: number) {
  for (let i = 0; i <= 36; i++) {
    const a = i * PI / 36, lit = cos(a * 6 - b * PI) > .38
    m.dot([3.96 * cos(a), 2.615 + 3.96 * sin(a), -3.773], .105, lit ? glow(0xffca5e) : glow(0xbb3821), 5)
  }
  for (const s of [-1, 1]) {
    for (let j = 0; j < 5; j++) {
      const x = s * (4.64 + j * .343), h = 3.31 + .487 * j
      const phase = fract((b + s * 2 + j * .34) * .5)
      m.ball(x, h + .206 + .65 * sin(PI * phase), -2.715, .155, .152, .155, phase < .17 ? glow(0xffdd63) : brass, 7)
    }
  }
}
function limbs(m: Model, i: number, s: number, shoulder: V, wrist: V) {
  const elbow = add(mix(shoulder, wrist, .538), [.364 * s, -.263, -.245])
  m.dot(shoulder, .236, brass, 8)
  m.dot(elbow, .177, steel, 6)
  for (const [start, end] of [[shoulder, elbow], [wrist, elbow]]) {
    m.rod(start, end, .084, brass, .084, 12)
    m.rod(mix(start, end, .134), mix(start, end, .672), .156, shell[i], .147, 14, .046)
    m.rod(mix(start, end, .59), mix(start, end, .684), .162, brass, .156, 14)
  }
  m.dot(wrist, .154, brass, 7)
}
function player(m: Model, i: number, b: number, play: (s: number, shoulder: V) => void) {
  const tint = shell[i], swing = sin(b * PI + i), bob = -.094 * cos(b * TAU - .53 * i), lean = .117 * swing, cy = 1.707 + bob
  for (const s of [-1, 1]) {
    const u = s * .393
    m.box(u, .163, .126, .557, .333, .833, coal, .169, 2)
    m.box(u, .208, .254, .563, .284, .774, tint, .134, 2)
    m.box(u, .099, .12, .575, .047, .822, brass, .029)
    const ankle: V = [u, .245, .04],
      knee: V = [u + lean * .39, .659 + bob * .41, .304 + .099 * swing * s],
      hip: V = [u + lean, cy - .423, 0]
    for (const [a, q] of [[ankle, knee], [hip, knee]]) {
      m.rod(a, q, .113, steel)
      m.rod(a, mix(a, q, .619), .166, tint, .156, 14, .039)
    }
    m.dot(knee, .189, brass, 7)
    wheel(m, knee[0], knee[1], knee[2] + .137, .103, .103, coal, 16, .025)
  }
  m.at(
    lean,
    cy,
    0,
    () => {
      m.cyl(0, 0, 0, .51, 1.154, tint, .663, 24, .122)
      m.cyl(0, -.395, 0, .555, .121, brass, .569, 24, .029)
      m.cyl(0, .463, 0, .669, .106, brass, .68, 24, .027)
      m.cyl(0, .634, 0, .294, .373, steel, .294, 18)
      wheel(m, 0, -.043, .594, .282, .104, brass, 22, .029)
      wheel(m, 0, -.043, .655, .227, .071, coal, 22)
      star(m, 0, -.043, .704, .18, torch)
      for (const s of [-1, 1]) {
        m.at(
          .197 * s,
          .347,
          .631,
          () => m.ball(0, 0, 0, .229, .136, .107, velvet(i === 1 ? 0x073449 : 0xea2534), 7),
          0,
          0,
          s * .258,
        )
      }
      m.dot([0, .356, .7], .103, brass)
    },
    0,
    0,
    .05 * swing,
  )
  const nod = .086 + .138 * cos(b * TAU - .571 * i), turn = .213 * sin(b * PI / 3 + 1.7 * i)
  m.at(
    lean * 1.5,
    cy + 1.384 + bob * .284,
    0,
    () => {
      m.memo('helm' + i, () => {
        if (i === 1) m.ball(0, .054, 0, .997, .799, .769, tint, 15)
        if (i === 2) {
          m.cyl(0, 0, 0, .821, 1.191, tint, .877, 32, .153)
          m.cyl(0, .507, 0, .902, .093, brass, .881, 32, .04)
        }
        if (i === 0) m.box(0, .043, 0, 1.887, 1.29, 1.212, tint, .339, 3)
        const z = i === 2 ? .777 : i === 1 ? .659 : .514
        m.box(0, .053, z, 1.568, .883, .329, brass, .186, 2)
        m.box(0, .053, z + .073, 1.495, .786, .303, glass(0x102031), .172, 3)
        for (const s of [-1, 1]) {
          const x = s * (i === 1 ? .965 : i === 2 ? .874 : .943)
          axle(m, x, .044, 0, .312, .241, brass, 18, .048)
          axle(m, x + s * .117, .044, 0, .225, .133, tint, 18, .041)
          axle(m, x + s * .188, .044, 0, .116, .077, steel, 18, .031)
          wheel(m, s * .519, -.127, z + .224, .063, .037, tint, 12)
        }
        if (i === 0) {
          for (let k = -2; k <= 2; k++) m.box(k * .119, -.462, .594, .052, .131, .05, coal, .022)
          for (const s of [-1, 1]) {
            const p: V = [s * .531, .644, 0], q: V = [s * .758, 1.074, 0]
            m.rod(p, q, .043, brass)
            m.dot(q, .117, ruby)
            m.cyl(s * .531, .65, 0, .132, .167, steel, .101, 12, .029)
          }
        }
        if (i === 1) {
          m.cyl(0, .787, 0, .643, .554, enamel(0x142645), .737, 28, .068)
          for (const y of [.615, .989]) m.cyl(0, y, 0, .719, .104, brass, .736, 30, .027)
          m.ball(0, .607, .422, .76, .068, .576, coal, 10)
          star(m, 0, .804, .727, .165, brass)
          m.dot([0, 1.18, 0], .21, ruby, 8)
        }
        if (i === 2) {
          m.ball(0, .632, -.055, .969, .191, .951, enamel(0x1d203c), 12)
          m.cyl(0, .851, -.113, .631, .393, coal, .564, 20, .073)
          m.cyl(0, .839, -.113, .627, .096, ruby, .621, 22)
          m.ball(0, 1.035, -.113, .562, .169, .562, coal, 10)
          for (const s of [-1, 1]) {
            m.tube(
              cubic(
                [s * .033, -.359, 1.028],
                [s * .173, -.372, 1.098],
                [s * .469, -.662, 1.074],
                [s * .622, -.286, 1.024],
                10,
              ),
              [.071, .118, .123, .123, .116, .101, .084, .071, .05, .034, .007],
              0x562419,
              9,
              true,
            )
          }
          m.dot([0, -.301, 1.05], .089, brass)
        }
      })
      const blink = smooth(.014, .086, abs(fract(b * .25 + .173 * i) - .3))
      const front = i === 2 ? 1.01 : i === 1 ? .89 : .744
      for (const s of [-1, 1]) {
        m.ball(
          s * .333 + .065 * sin(.5 * PI * b + i),
          .098,
          front,
          .119,
          .024 + .172 * blink,
          .047,
          i === 0 ? glow(0x6fdfff) : glow(0xffce6a),
          9,
        )
        if (i !== 2) m.dot([s * .531, -.151, front], .046, glow(0xe33819))
      }
      if (i !== 2) {
        m.tube(
          cubic([-.179, -.121, front], [-.096, -.236, front], [.097, -.239, front], [.18, -.121, front], 8),
          .021,
          glow(0xffb754),
          6,
          true,
        )
      }
    },
    turn,
    nod,
    swing * .138,
  )
  for (const s of [-1, 1]) play(s, [lean + .658 * s, cy + .313, 0])
}
// Every stroke begins on its target. Lift rotates the stick about the moving wrist.
function stroke(m: Model, id: number, s: number, q: number, p: V, w: V, shoulder: V) {
  const a = sub(p, w), theta = atan2(a[1], sqrt(a[0] ** 2 + a[2] ** 2)), length = len(a)
  const lift = Math.pow(sin(fract(q) * PI), .81)
  const f = theta + lift * (id === 0 ? 1.846 : 1.504), z = cos(f) * length
  const dir = norm([a[0], 0, a[2]])
  const wrist = add(w, [.079 * s * lift, .16 * lift, -.193 * lift]),
    tip = add(add(wrist, mul(dir, z)), [0, length * sin(f), 0])
  limbs(m, id, s, shoulder, wrist)
  m.rod(mix(wrist, tip, -.228), tip, .047, id ? ivory : 0xbe7434, .039, 10)
  m.dot(tip, id ? .074 : .123, id ? ivory : enamel(0xe03324), 7)
}
const left = [2, 0, 2, 3, 1, 4, 0, 2, 3, 0, 1, 3], right = [5, 8, 6, 5, 7, 6, 8, 6, 5, 6, 8, 5]
function bars(m: Model, b: number) {
  m.memo('stand', () => {
    m.box(0, 1.317, 1.171, 2.917, .242, 1.241, teal, .071)
    m.box(0, 1.33, 1.177, 2.96, .081, 1.274, brass, .024)
    for (const s of [-1, 1]) {
      for (const u of [-1, 1]) {
        m.cyl(s * 1.319, .668, 1.147 + .5 * u, .061, 1.12, brass, .086, 12)
        m.cyl(s * 1.319, .113, 1.147 + .5 * u, .131, .209, coal, .103, 12, .053)
      }
    }
  })
  const note = (s: number, n: number) => (s < 0 ? left : right)[n % 12]
  for (let i = 0; i < 9; i++) {
    const s = i > 4 ? 1 : -1, beat = b + (s < 0 ? 0 : .5)
    const impulse = note(s, floor(beat)) === i ? exp(-6.1 * fract(beat)) : 0
    const x = (i - 4) * .304, d = 1.551 - i * .067
    m.box(x, 1.498 - .048 * impulse, 1.211, .27, .124, d, impulse > .3 ? glow(keyColors[i]) : enamel(keyColors[i]), .045, 2)
    for (const u of [-1, 1]) m.dot([x, 1.562 - .048 * impulse, 1.211 + u * (d * .5 - .112)], .029, brass, 4)
    m.cyl(x, .911 + .024 * i, 1.479, .098, .65 - .044 * i, copper, .098, 12)
    m.cyl(x, .545 + .046 * i, 1.479, .113, .119, brass, .113, 12, .024)
    pin(m, x, 1.312, 1.816, .082, impulse > .12 ? glow(0xffef83) : enamel(keyColors[i]))
  }
  player(m, 0, b, (s, shoulder) => {
    const q = b + (s < 0 ? 0 : .5)
    const key = lerp(note(s, floor(q)), note(s, floor(q) + 1), smooth(.1, .87, fract(q)))
    const x = (key - 4) * .304
    stroke(m, 0, s, q, [x, 1.636, 1.224], [.562 * s + x * .431, 2.115, .628], shoulder)
  })
}
function drums(m: Model, b: number) {
  const pulse = exp(-6 * fract(b * .5))
  m.at(0, .898, 1.431 + .061 * pulse, () => {
    m.memo('bass', () => {
      wheel(m, 0, 0, 0, .862, .993, enamel(0x113461), 40, .08)
      for (const u of [-1, 1]) hoop(m, 0, 0, u * .464, .872, .065, brass, 44)
      wheel(m, 0, 0, .527, .854, .077, ivory, 42)
      hoop(m, 0, 0, .573, .762, .029, ruby, 44)
      wheel(m, 0, 0, .57, .601, .033, teal, 28)
      star(m, 0, 0, .593, .546, brass)
      star(m, 0, 0, .632, .411, ruby)
      for (let i = 0; i < 12; i++) {
        const a = i * PI / 6, x = .867 * cos(a), y = .867 * sin(a)
        m.rod([x, y, -.426], [x, y, .51], .033, steel)
        pin(m, x, y, .542, .074, brass)
      }
    })
  })
  for (const s of [-1, 1]) {
    m.at(s * .872, 1.62, 1.118, () => {
      m.memo('snare', () => {
        m.cyl(0, 0, 0, .455, .512, ruby, .455, 24, .056)
        for (const h of [-.226, .229]) m.ring(0, h, 0, .452, .042, brass, 24)
        m.cyl(0, .254, 0, .422, .042, ivory, .422, 24)
        for (let i = 0; i < 10; i++) m.rod(ring(.462, i * PI / 5, .216), ring(.46, i * PI / 5, -.216), .023, steel, .023, 6)
        m.cyl(0, -.954, 0, .062, 1.327, steel, .062, 12)
      })
    })
    const x = s * 1.501
    m.cyl(x, 1.097, .755, .044, 2.197, steel, .044, 12)
    for (let i = 0; i < 3; i++) {
      m.rod([x, .361, .755], [x + .339 * cos(TAU * i / 3), .022, .755 + .339 * sin(TAU * i / 3)], .036, steel)
    }
    const q = b + (s < 0 ? 0 : .5), crash = (i: number) => (i % 3 === 1 ? 1 : 0)
    const tilt = crash(floor(q)) * exp(-4.4 * fract(q)) * sin(7.2 * PI * fract(q))
    m.at(
      x,
      2.173,
      .755,
      () => {
        m.memo('hat', () => {
          m.lathe(
            0,
            0,
            0,
            [[0, .043], [.205, .014], [.552, -.064], [.552, -.038], [.222, .041], [.11, .115], [0, .116]],
            brass,
            32,
          )
          m.ring(0, -.006, 0, .418, .016, copper, 30, 4)
          m.cyl(0, .122, 0, .059, .168, coal, .059, 14)
        })
      },
      0,
      .281 * tilt,
      s * (.145 + .294 * tilt),
    )
  }
  player(m, 1, b, (s, shoulder) => {
    const q = b + (s < 0 ? 0 : .5), crash = (i: number) => (i % 3 === 1 ? 1 : 0)
    const c = lerp(crash(floor(q)), crash(floor(q) + 1), smooth(.09, .901, fract(q)))
    stroke(
      m,
      1,
      s,
      q,
      mix([s * .876, 1.965, 1.211], [s * 1.462, 2.239, 1.033], c),
      mix([s * .975, 2.316, .555], [s * 1.117, 2.321, .428], c),
      shoulder,
    )
  })
}
function squeeze(m: Model, b: number) {
  const sway = .194 * sin(PI * b), f = .31 + .417 * (.5 - .5 * cos(PI * b)), cy = 1.648 - .108 * cos(TAU * b - 1.06)
  const base: V = [sway * .772, cy, .91], angle = .124 * sin(PI * b - .47), roll = rotZ(angle)
  m.at(
    ...base,
    () => {
      m.box(0, 0, 0, f * 2, 1.066, .513, plum, .029)
      for (let i = -6; i <= 6; i++) {
        m.box(i * f / 6, 0, 0, .053, 1.182, .586, i % 2 ? enamel(0xe95234) : copper, .017)
        m.box(i * f / 6, 0, .299, .047, .881, .035, brass, .012)
      }
      for (const s of [-1, 1]) {
        m.box(s * (f + .267), 0, 0, .563, 1.388, .738, ruby, .103, 2)
        for (const p of [-1, 1]) m.box(s * (f + .262), p * .59, 0, .588, .072, .764, brass, .032)
        m.box(s * (f + .274), 0, .374, .442, 1.05, .072, coal, .029)
      }
      for (let i = 0; i < 9; i++) {
        const press = cos(.72 * i - PI * b * 2.5) > .77
        m.box(-f - .267, (i - 4) * .113, .426 - (press ? .034 : 0), .396, .105, .071, ivory, .012)
        if ([0, 1, 3, 4, 5, 7].includes(i)) m.box(-f - .193, (i - 3.5) * .113, .478, .211, .073, .052, coal, .013)
      }
      for (let i = 0; i < 7; i++) {
        for (let j = 0; j < 3; j++) {
          const u = .139 * j + .121, x = f + u, y = .135 * (i - 3) + (j % 2 ? .052 : 0)
          pin(m, x, y, .418, .044, cos(PI * b * 2 + i - j) > .87 ? torch : ivory)
        }
      }
    },
    0,
    0,
    angle,
  )
  player(m, 2, b, (s, shoulder) => {
    const off = .188 * sin(PI * b + s)
    const wp = add(base, point(roll, [s * (f + .621), off, .204]))
    limbs(m, 2, s, shoulder, wp)
    for (let j = -1; j <= 1; j++) {
      const pt = add(base, point(roll, [s * (f + .337 + .04 * abs(j)), off + j * .131, .513]))
      m.tube(cubic(wp, add(wp, [s * .071, 0, .232]), add(pt, [s * .172, .026, .088]), pt, 8), .052, brass, 7)
      m.dot(pt, .062, ivory, 5)
    }
  })
}
export function film(lens: Lens, t: number) {
  t = fract(t)
  const b = t * 12, w = TAU * t, pan = sin(w), dolly = pan * pan
  const m = lens.begin({
    target: [-.481 * pan, 2.446 + .118 * dolly, .453],
    span: 12.895 - .718 * dolly,
    pitch: .197 + .124 * sin(w - .08),
    yaw: -.342 * pan,
    distance: 18.294,
    sun: [-.38, 1, 1.28],
    ambient: [.973, .842, 1.164],
    direct: [1.16, 1, .847],
    bounce: [1.326, .664, .498],
    fill: .965,
    directGain: 1.012,
    glow: 1.104,
    slab: 1.678,
    aperture: 1.246,
    softness: .063,
    contrast: 1.104,
    vignette: .354,
    haze: .038,
    hazeStart: -2.089,
    fog: 0x35183d,
    sky: 0x1b123a,
    ground: 0x100e22,
  })
  m.memo('stage', () => stage(m))
  marquee(m, b)
  m.at(-3.724, 0, .01, () => bars(m, b), .178)
  m.at(0, .532, -.427, () => drums(m, b))
  m.at(3.757, 0, .143, () => squeeze(m, b), -.231)
}
