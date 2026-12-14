/** The Blue Seam. An articulated grab lifts one jewel out of a geode. */
import { Lens } from './lens.ts'
import { Clay, Model } from './mesh.ts'
import {
  abs,
  cos,
  enamel,
  exp,
  fract,
  glass,
  glow,
  hash,
  lerp,
  max,
  metal,
  min,
  PI,
  plain,
  point,
  ring,
  sat,
  seed,
  sin,
  smooth,
  TAU,
  tone,
} from './math.ts'
import type { Col, V } from './math.ts'
import { brass, copper, pebble, pin, steel, studs, wheel } from './props.ts'

const deep = 0x111635,
  iron = metal(0x364259),
  yellow = enamel(0xff9a16),
  rust = enamel(0xed5324),
  cyan = glow(0x51fcff),
  base = -3.382,
  stop = 2.22
function cluster(m: Model, x: number, y: number, z: number, h: number, c: Col) {
  const N = 6
  const a: V = [0, h, 0]
  m.at(x, y, z, () => {
    for (let i = 0; i < N; i++) {
      const angle = i * TAU / N, f = new Clay()
      const p = ring(.17 * h, angle, 0), q = ring(.168 * h, angle, .776 * h)
      const r = ring(.168 * h, angle + TAU / N, .776 * h), s = ring(.17 * h, angle + TAU / N, 0)
      f.face(p, q, r, s)
      m.emit(f.done(), glass(tone(c, .68 + .334 * (i % 2))))
      const cap = new Clay()
      cap.face(q, a, r)
      m.emit(cap.done(), i === 3 ? glow(tone(c, 1.062)) : tone(c, 1.121))
    }
  })
}
function gem(m: Model) {
  const lo: V = [0, -.774, 0], hi: V = [0, .637, 0]
  const N = 10, colors = [plain(0x0e75bc), glow(0x45d5f8), plain(0x318fe4), plain(0x2173d0), glow(0x6efcfa)]
  for (let i = 0; i < N; i++) {
    const a = i * TAU / N, d = TAU / N
    const p = ring(.807, a, 0), q = ring(.807, a + d, 0), r = ring(.458, a + d * .5, .472), s = ring(.458, a + d * 1.5, .472)
    const shoulder = new Clay()
    shoulder.face(p, r, q)
    m.emit(shoulder.done(), colors[i % 5])
    const top = new Clay()
    top.face(q, r, s)
    top.face(r, hi, s)
    m.emit(top.done(), colors[(i + 3) % 5])
    const bottom = new Clay()
    bottom.face(p, q, lo)
    m.emit(bottom.done(), colors[(i + 2) % 5])
    m.rod(p, q, .019, cyan, .019, 6)
    m.rod(p, r, .012, cyan, .012, 6)
    m.rod(p, lo, .012, i % 2 ? cyan : plain(0x1186ee), .013, 5)
    m.rod(r, s, .013, cyan, .013, 5)
  }
}
function cavern(m: Model) {
  const rng = seed(907)
  m.box(0, -.351, 0, 29, .657, 15, 0x1a2148)
  m.box(0, 2.623, -7.168, 30, 16, .46, 0x100f30)
  for (let i = 0; i < 116; i++) {
    const x = rng() * 26 - 13, y = rng() * 9 - 1.151, z = -6.444 + rng() * 1.737, w = .873 + rng() * 1.76
    m.at(
      x,
      y,
      z,
      () => m.ball(0, 0, 0, w, .761 + rng() * 1.551, 1.012 + rng() * .535, [0x26264f, 0x343052, 0x1f1f44][i % 3], 3),
      rng() * TAU,
      rng(),
      rng(),
    )
  }
  for (let i = 0; i < 79; i++) {
    const x = (rng() - .5) * 22,
      z = rng() * 1.873 - 4.024,
      r = .456 + 2.787 * rng(),
      c = [0x5857c1, 0x9b4cdb, 0x1767a1, 0x604a93][i % 4]
    m.at(x, .006, z, () => cluster(m, 0, -.412, 0, r, c), rng() * TAU, (rng() - .5) * .8, (rng() - .5) * 1.134)
    if (i % 2) m.at(x, 7.139, z, () => cluster(m, 0, -.114, 0, 3.691 - r, 0x3d4376), 0, PI, .123)
  }
  for (let i = 0; i < 94; i++) {
    const x = (rng() - .5) * 21, z = (rng() - .5) * 9
    if (abs(z) < 1.3) continue
    pebble(m, [x, .027, z], .127 + .48 * rng(), [0x432c55, 0x1d2b52, 0x403771][i % 3], i)
    if (i % 3 === 0) cluster(m, x, 0, z, .37 + .41 * rng(), 0x4d67c2)
  }
  for (const s of [-1, 1]) {
    for (let j = 0; j < 11; j++) {
      m.at(
        s * (5.446 + 1.371 * rng()),
        -.17,
        2.776 + rng() * 1.844,
        () => cluster(m, 0, 0, 0, .681 + rng() * 2.566, j % 2 ? 0x0a6da3 : 0x563ca7),
        rng(),
        .148,
        .467 * (rng() - .5),
      )
    }
    const x = (s > 0 ? 8.071 : 5.82) * s
    for (const u of [-1, 1]) m.box(x, 3.098, u * 1.113, .327, 6.388, .319, iron, .046)
    for (let k = 0; k < 5; k++) {
      m.beam([x, k * 1.141, 1.114], [x, (k + 1) * 1.141, -1.114], .146, .177, copper)
      m.box(x, 1 + k * 1.141, 0, .437, .211, 2.744, rust, .047)
      studs(m, x, 1 + k * 1.141, 1.397, .266, .112, .029, brass)
    }
    m.beam([x, 4.458, 0], [s * 4.393, 5.889, 0], .219, .334, rust)
    for (let i = 0; i < 12; i++) {
      m.rod([x, 1.176 + i * .365, 1.231], [x + s * .516, 1.176 + i * .365, 1.231], .029, brass, .029, 6)
    }
    m.cyl(x + s * .516, 3.177, 1.238, .062, 4.786, brass, .062, 7)
  }
  m.box(0, 5.861, 0, 16.671, .436, 1.146, iron, .037)
  for (const s of [-1, 1]) {
    m.box(0, 5.859, s * .563, 16.237, .347, .081, yellow, .022)
    for (let j = -22; j <= 22; j++) m.at(j * .372, 5.867, s * .613, () => m.box(0, 0, 0, .157, .364, .026, deep), 0, 0, -.542)
  }
  for (let j = -8; j < 9; j++) {
    const x = j * 1.041
    m.box(x, 5.561, -.181, .327, .212, .316, iron, .03)
    m.ball(x, 5.46, -.172, .105, .153, .095, glow(0xff9c23), 6)
  }
  // Service galleries and drooping power leads at the rear wall.
  for (let i = 0; i < 3; i++) {
    const path: V[] = []
    for (let j = 0; j < 23; j++) {
      const x = -9 + j * .896, y = 5.914 - .387 * i - .911 * sin(j * PI / 5)
      path.push([x, y, -2.48 - i * .285])
      if (i === 2 && j % 2 === 0) {
        m.rod([x, y, -3.049], [x, y - .213, -3.049], .029, brass, .029, 6)
        m.cyl(x, y - .264, -3.049, .186, .156, copper, .047, 9)
        m.ball(x, y - .365, -3.049, .083, .116, .083, glow(0xff9e28), 5)
      }
    }
    m.tube(path, .037, iron, 7)
  }
  // Vug, sleepers and the twin rails under the waiting ore skip.
  m.cyl(base, .441, 0, 1.325, .914, 0x3b3061, .936, 9)
  m.cyl(base, .849, 0, .928, .159, 0x2359a0, .815, 9)
  for (let i = 0; i < 17; i++) {
    const a = i * TAU / 17, r = 1.217 + rng() * .43
    m.at(
      base + r * cos(a),
      .069,
      r * sin(a),
      () => cluster(m, 0, 0, 0, .567 + .817 * rng(), i % 2 ? 0x09a6d5 : 0x1867df),
      0,
      .36 * sin(a),
      -.36 * cos(a),
    )
  }
  for (const s of [-1, 1]) m.box(4.146, .116, s * .569, 11.117, .113, .121, steel, .028)
  for (let i = 0; i < 25; i++) m.box(-1.391 + i * .45, .052, 0, .246, .118, 1.576, 0x754030, .021)
}
function trolley(m: Model, t: number, lift: number, open: number) {
  m.box(0, 5.724, 0, 1.921, .638, 1.434, yellow, .083)
  m.box(0, 5.412, 0, 1.798, .125, 1.487, iron, .059)
  for (const s of [-1, 1]) {
    wheel(m, s * .726, 5.782, .708, .227, .115, iron, 18, .04)
    wheel(m, s * .726, 5.782, .774, .139, .077, copper, 16, .023)
    m.rod([s * .315, 5.492, 0], [s * .315, lift + 1.079, 0], .039, steel, .039, 8)
    m.rod([s * .368, 5.492, 0], [s * .368, lift + 1.079, 0], .029, copper, .029, 7)
  }
  for (let i = -2; i <= 2; i++) {
    m.dot([i * .184, 5.748, .731], .049, (t > .201 + i * .021 && t < .686) ? cyan : glow(0xfb4b19), 5)
  }
  m.at(0, lift, 0, () => {
    m.box(0, 1.057, 0, 1.071, .274, .631, rust, .059)
    m.box(0, 1.182, 0, .831, .147, .561, yellow, .045)
    for (const s of [-1, 1]) {
      m.at(
        s * .413,
        1.041,
        0,
        () => {
          const elbow: V = [s * .582, -.541, 0], tip: V = [s * .441, -1.194, 0]
          m.beam([0, 0, 0], elbow, .223, .266, yellow, .045)
          m.beam(elbow, tip, .204, .261, iron, .04)
          m.beam(tip, [s * .163, -1.411, 0], .181, .257, yellow, .034)
          for (const p of [[0, 0, 0] as V, elbow, tip]) {
            wheel(m, ...p, .152, .339, rust, 14, .034)
            wheel(m, p[0], p[1], p[2] + .172, .085, .088, steel, 10, .018)
          }
        },
        0,
        0,
        s * open * .496,
      )
    }
  })
}
function wagon(m: Model, travel: number) {
  for (const s of [-1, 1]) {
    for (const j of [-1, 1]) {
      m.at(
        j * .837,
        .439,
        s * .576,
        () => {
          wheel(m, 0, 0, 0, .268, .201, iron, 18, .029)
          wheel(m, 0, 0, s * .107, .166, .046, copper, 12, .016)
          m.box(0, 0, s * .144, .043, .261, .048, brass, .017)
        },
        0,
        0,
        -travel / .268,
      )
    }
  }
  m.box(0, .613, 0, 2.539, .228, 1.406, iron, .065)
  for (const s of [-1, 1]) {
    m.at(0, 1.107, s * .723, () => {
      m.panel(0, 0, 0, [[-1.228, -.431], [1.228, -.431], [1.478, .417], [-1.478, .417]], .178, rust)
      m.box(0, .396, .048, 3.031, .127, .213, yellow, .045)
      for (const x of [-1, 0, 1]) {
        m.box(x, -.036, .096, .114, .799, .088, iron, .017)
        pin(m, x, .263, .148, .047, brass)
        pin(m, x, -.347, .148, .047, brass)
      }
    }, s < 0 ? PI : 0)
    m.at(s * 1.309, 1.108, 0, () => m.box(0, 0, 0, .151, .859, 1.418, rust, .043), 0, 0, -s * .271)
    m.box(s * 1.453, 1.512, 0, .182, .144, 1.522, yellow, .035)
  }
}
function mechanism(t: number) {
  const open = 1 - smooth(.178, .281, t) + smooth(.677, .733, t), transfer = smooth(.402, .651, t)
  const x = lerp(base, stop, transfer),
    lift = 1.699 + 1.744 * (1 - smooth(.008, .186, t)) + 2.062 * smooth(.283, .458, t) - .663 * smooth(.56, .688, t) +
      .843 * smooth(.768, .903, t)
  const drop = sat((t - .71) / .116), bounce = max(0, t - .826), dx = 4.071 * smooth(.848, 1.086, t)
  const y = (t < .272)
    ? 1.699
    : t < .71
    ? lift
    : lerp(3.098, 1.532, drop * drop) + .173 * abs(sin(bounce * 53)) * exp(-bounce * 19)
  return { x, lift, open, y, dx }
}
export function film(lens: Lens, t: number) {
  const { x, lift, open, y, dx } = mechanism(t)
  const move = smooth(.25, .869, t)
  const m = lens.begin({
    target: [
      -1.966 + 4.323 * move + 1.618 * smooth(.849, 1.078, t),
      2.702 + .358 * sin(PI * t) - .523 * smooth(.702, .95, t),
      .106,
    ],
    span: 12.474 - 2.031 * sin(t * PI),
    yaw: .269 - .623 * t,
    pitch: .187 + .092 * t,
    distance: 26,
    sun: [.177, .717, 1.211],
    ambient: [.728, .613, 1.178],
    direct: [1.298, 1.043, .831],
    bounce: [.306, .726, 1.429],
    fill: .761,
    directGain: 1.248,
    sky: deep,
    ground: deep,
    fog: 0x1e1c4b,
    glow: 1.193,
    softness: .067,
    haze: .091,
    hazeStart: -.86,
    aperture: 1.471,
    slab: 1.23,
    vignette: .328,
    contrast: 1.127,
  })
  m.memo('grotto', () => cavern(m))
  m.at(x, 0, 0, () => trolley(m, t, lift, open))
  m.at(stop + dx, 0, 0, () => wagon(m, dx))
  m.at(
    x + dx,
    y,
    0,
    () => m.memo('stone', () => gem(m)),
    .618 * move + .107 * sin(t * 13),
    0,
    .115 * sin(t * 57) * smooth(.831, .888, t),
  )
  for (let i = 0; i < 134; i++) {
    const a = fract(hash(i * 73 + 10) + .419 * t)
    m.dot(
      [hash(i * 37) * 17 - 8 + .226 * sin(3 * t + i), 6.565 * a, hash(i * 16 + 4) * 6 - 3],
      .011 + .021 * hash(13 * i),
      i % 2 ? glow(0x41bacc) : glow(0xeb8a38),
      3,
    )
  }
  for (let i = 0; i < 46; i++) {
    const a = (t - .826) * 6
    if (a <= 0) continue
    const z = .632 * sin(i),
      u = stop + cos(i) * (.414 + 2.866 * a * hash(i)),
      v = 1.44 + a * (2.913 + 4.627 * hash(i * 23)) - 9.194 * a * a
    if (v > .127) m.dot([u, v, z * (1 + a)], .047 * (1 - .716 * a), i % 2 ? cyan : glow(0xff9941), 4)
  }
}
export function grade(lens: Lens, t: number) {
  const { width: w, height: h, data, depth } = lens, { x, y, dx } = mechanism(t)
  const p = point(lens.camera, [x + dx, y, 0]), q = w / lens.span / (1 - p[2] / lens.distance)
  const sx = w * .5 + p[0] * q, sy = h * .5 - p[1] * q
  for (let j = 0; j < h; j++) {
    for (let i = 0; i < w; i++) {
      const v = ((i - sx) ** 2 + (j - sy) ** 2) / (q * q), k = (j * w + i) * 3
      const a = .309 / (.39 + v * v) * sat(.644 + .223 * (p[2] - depth[(h - 1 - j) * w + i]))
      data[k + 1] = min(255, data[k + 1] + 119 * a)
      data[k + 2] = min(255, data[k + 2] + 156 * a)
    }
  }
}
