/** The Wishing Pearl. A hinged dragon carries one spark over the city. */
import { Lens } from './lens.ts'
import { Clay, Model } from './mesh.ts'

import {
  abs,
  add,
  basis,
  bezier,
  blend,
  cos,
  cross,
  cubic,
  enamel,
  exp,
  floor,
  glass,
  glow,
  hash,
  len,
  lerp,
  max,
  metal,
  min,
  mix,
  mul,
  norm,
  PI,
  point,
  ring,
  sat,
  scale,
  seed,
  sin,
  smooth,
  sqrt,
  sub,
  TAU,
} from './math.ts'
import type { Col, M, V } from './math.ts'
import { axle, brass, coal, copper, ivory, ruby, wheel } from './props.ts'

const jade = enamel(0x0eac87),
  lagoon = enamel(0x046775),
  mint = enamel(0x3ee8b4),
  ochre = 0xf8981d,
  gold = metal(0xffc854),
  phoenix = enamel(0xed3a1d),
  scarlet = enamel(0xa81128),
  torch = glow(0xff941e)
const roofs = [0x162355, 0x20314e, 0x271d44], beams = 0x982236, bridge = 0x642134, night = 0x0c0d36
function trace(m: Model, a: V, b: V, c: V, d: V, r: number, q: number, color: Col, n = 11) {
  const line = cubic(a, b, c, d, n)
  m.tube(line, line.map((_, i) => lerp(r, q, i / n)), color, 9, true)
}
function frond(m: Model, x: number, y: number, z: number, s: number, c: Col) {
  m.at(x, y, z, () =>
    m.save(scale(s), () => {
      m.panel(
        0,
        0,
        0,
        [
          [-.183, -.422],
          [.277, -.46],
          [.457, -.11],
          [.339, .293],
          [-.211, .505],
          [-.833, .734],
          [-.628, .381],
          [-.939, .271],
          [-.486, .088],
          [-.641, -.036],
        ],
        .152,
        c,
      )
      for (const u of [-1, 1]) {
        trace(
          m,
          [.259, -.237, .075 * u],
          [-.017, .18, .091 * u],
          [-.294, .189, .088 * u],
          [-.69, .524, .084 * u],
          .081,
          .013,
          gold,
        )
      }
    }))
}
function annulus(m: Model, x: number, y: number, z: number, r: number, d: number, c: Col) {
  m.at(x, y, z, () => m.ring(0, 0, 0, r, d, c, 24, 6), 0, 0, PI / 2)
}
function scales(m: Model, i: number) {
  const c = i % 3 === 0 ? jade : lagoon
  m.ball(0, 0, 0, .541, .751, .734, c, 11)
  m.ball(-.022, -.476, 0, .437, .329, .586, ochre, 8)
  annulus(m, .141, -.031, 0, .686, .041, gold)
  for (let j = -2; j <= 2; j++) {
    const a = .717 * j
    m.at(
      0,
      .692 * cos(a),
      .692 * sin(a),
      () => {
        m.ball(-.093, .012, 0, .479, .112, .297, brass, 7)
        m.ball(-.097, .051, 0, .436, .111, .268, j === 0 ? lagoon : abs(j) === 1 ? jade : i % 2 ? mint : jade, 7)
        m.ball(-.169, .151, 0, .183, .023, .064, abs(j) === 1 ? mint : lagoon, 5)
        if (i % 3 === 0) m.dot([.139, .159, 0], .056, gold, 5)
      },
      0,
      a,
    )
  }
  frond(m, 0, .893, 0, .584, i % 2 ? phoenix : ochre)
}
function paws(m: Model, s: number, p: number) {
  const a: V = [0, -.306, .557 * s],
    b: V = [-.563 + .21 * cos(p), -.874 + .121 * sin(p), .836 * s],
    c: V = [.067 + .29 * cos(p), -1.249 + .304 * sin(p), .983 * s]
  m.dot(a, .296, gold, 9)
  m.rod(a, b, .222, jade, .193, 16, .03)
  m.dot(b, .221, lagoon, 7)
  m.rod(b, c, .178, jade, .133, 14)
  m.rod(mix(b, c, .664), mix(b, c, .891), .193, gold, .17, 14, .04)
  m.at(
    ...c,
    () => {
      m.ball(.16, 0, 0, .308, .19, .235, jade, 8)
      for (let j = -1; j <= 1; j++) {
        m.ball(.331, .001, j * .155, .242, .109, .099, mint, 6)
        trace(
          m,
          [.441, -.034, j * .155],
          [.593, -.016, j * .165],
          [.638, -.116, j * .19],
          [.536, -.235, j * .212],
          .087,
          .006,
          ivory,
          8,
        )
      }
    },
    -.233 * s,
    0,
    -.294 * cos(p) - .186,
  )
}
function crest(m: Model) {
  m.ball(-.047, .112, 0, 1.109, 1.026, .996, jade, 14)
  m.ball(.349, .149, 0, .871, .745, .943, mint, 13)
  m.ball(.782, -.026, 0, .703, .524, .752, jade, 10)
  for (const u of [-1, 1]) {
    for (let j = 0; j < 5; j++) {
      const a = -.844 + .437 * j, s = .887 - .097 * j
      m.at(
        -.443 + .25 * j,
        .662 - .279 * j,
        u * (.591 + .134 * sin(.75 * j)),
        () => {
          m.ball(-.565, 0, 0, .813 * s, .368 * s, .311 * s, j % 2 ? scarlet : phoenix, 7)
          trace(
            m,
            [-.191, .068, .089 * u],
            [-.692, -.122, .213 * u],
            [-1.102, .277, .224 * u],
            [-1.431 + .119 * j, .268, .274 * u],
            .256 * s,
            .012,
            j % 2 ? phoenix : ochre,
          )
        },
        .352 * u,
        0,
        a,
      )
    }
    m.at(
      -.537,
      .698,
      u * .579,
      () => {
        m.ball(-.116, .237, .082 * u, .533, .237, .226, lagoon, 8)
        m.ball(-.153, .24, .163 * u, .436, .186, .181, phoenix, 8)
      },
      .315 * u,
      0,
      -.444,
    )
    const start: V = [-.317, .8, .442 * u]
    trace(m, start, [-.372, 1.287, u * .477], [-1.191, 1.628, .721 * u], [-1.729, 1.605, .79 * u], .212, .043, gold, 15)
    trace(
      m,
      [-.833, 1.395, .633 * u],
      [-.893, 1.631, .713 * u],
      [-1.167, 1.829, .812 * u],
      [-1.323, 1.954, .856 * u],
      .118,
      .018,
      gold,
    )
    trace(
      m,
      [-.521, 1.147, .523 * u],
      [-.556, 1.352, .544 * u],
      [-.444, 1.564, .573 * u],
      [-.51, 1.71, .591 * u],
      .108,
      .018,
      gold,
    )
    m.dot(start, .261, scarlet, 8)
    m.at(-.16, -.103, .98 * u, () => {
      wheel(m, 0, 0, 0, .328, .118, gold, 22, .033)
      wheel(m, 0, 0, .062 * u, .251, .081, phoenix, 20, .027)
      m.ball(0, 0, .113 * u, .157, .157, .052, glow(0xeb5917), 7)
    })
  }
  for (let j = 0; j < 3; j++) frond(m, -.164 - j * .264, 1.106 - .066 * j, 0, .598 + .087 * j, j % 2 ? ochre : phoenix)
  m.at(
    .699,
    .794,
    0,
    () => {
      axle(m, 0, 0, 0, .239, .134, gold, 20, .055)
      m.ball(.107, 0, 0, .105, .178, .178, ruby, 9)
      m.dot([.199, .067, .029], .036, glow(0xffddbb))
    },
    0,
    0,
    .559,
  )
  // Carved upper lip and paired nostrils.
  m.box(1.184, -.306, 0, 1.482, .298, 1.364, scarlet, .178, 3)
  m.box(1.245, -.186, 0, 1.494, .341, 1.447, gold, .161, 3)
  m.box(1.283, -.088, 0, 1.442, .412, 1.434, jade, .201, 3)
  m.ball(1.613, .078, 0, .483, .319, .741, mint, 12)
  for (const u of [-1, 1]) {
    m.at(
      1.853,
      .231,
      .362 * u,
      () => {
        m.ball(0, 0, 0, .193, .18, .199, lagoon, 9)
        annulus(m, .139, 0, 0, .129, .037, gold)
        axle(m, .144, 0, 0, .105, .051, coal, 18)
      },
      -.39 * u,
      0,
      .425,
    )
    for (let j = 0; j < 4; j++) {
      const h = j === 2 ? .274 : .158
      m.cyl(.849 + .266 * j, -.386 - h / 2, .523 * u, .021, h, ivory, .108, 13)
    }
  }
}
function mask(m: Model, t: number, opening: number) {
  m.memo('mask', () => crest(m))
  const blink = 1 - smooth(.036, .001, abs(t - .309)) - .86 * smooth(.031, .002, abs(t - .855))
  for (const s of [-1, 1]) {
    m.at(.466, .404, .827 * s, () => {
      m.ball(0, 0, 0, .464, .461, .162, lagoon, 11)
      m.ball(0, .018, .063 * s, .423, .419, .169, blend(jade, gold, blink), 10)
      m.ball(0, .003, .137 * s, .392, .367 * blink + .007, .129, ivory, 12)
      const gaze = .054 * smooth(.408, .627, t) * (1 - smooth(.757, .849, t))
      m.ball(.061, .016 + gaze, .207 * s, .264, .287 * blink, .092, ochre, 11)
      m.ball(.096, .029 + gaze, .229 * s, .219, .252 * blink, .118, glass(0x102034), 11)
      m.ball(.162, .12 + gaze, .331 * s, .073, .073 * blink, .038, glow(0xfffcdf), 7)
      m.ball(.046, -.044 + gaze, .351 * s, .017, .025 * blink, .014, glow(0xffdeac), 5)
      const hb = .454 + .046 * sin(12 * t) - .286 * (1 - blink)
      trace(
        m,
        [.457, hb - .266, .091 * s],
        [.132, hb + .272, .24 * s],
        [-.562, hb - .018, .191 * s],
        [-.81, hb + .219, .021 * s],
        .138,
        .081,
        phoenix,
        16,
      )
      trace(
        m,
        [.312, hb - .063, .176 * s],
        [.17, hb + .111, .279 * s],
        [-.39, hb + .127, .279 * s],
        [-.723, hb + .227, .096 * s],
        .072,
        .014,
        gold,
        14,
      )
    }, .472 * s)
    const control = 2.214 + .347 * sin(t * TAU * 2.1)
    const q: V = [1.331, -.817, 1.831 * s], r: V = [-.673, -.718 + .352 * sin(18 * t - 1.5 * s), control * s]
    trace(m, [1.648, -.113, .612 * s], [2.287, -.064, 1.081 * s], [1.728, -.731, 1.491 * s], q, .063, .05, brass, 15)
    trace(m, q, [.301, -1.141, 2.165 * s], [.237, -.431 + .316 * sin(18 * t + .1), 1.583 * s], r, .052, .009, gold, 14)
  }
  m.ball(.483, -.592, 0, .68, .569, .626, 0x54152c, 11)
  m.at(
    .226,
    -.512,
    0,
    () => {
      m.box(.825, -.245, 0, 1.632, .313, 1.281, jade, .174, 3)
      m.box(.864, -.134, 0, 1.677, .184, 1.341, gold, .083, 2)
      m.box(.86, -.062, 0, 1.671, .143, 1.291, scarlet, .068, 2)
      m.ball(1.092, .049, 0, .519, .092, .421, phoenix, 9)
      for (const s of [-1, 1]) for (let j = 0; j < 3; j++) m.cyl(.647 + j * .286, .074, .523 * s, .09, .169, ivory, .022, 11)
      for (let j = -3; j <= 3; j++) {
        const w = .133 * j
        trace(
          m,
          [1.468, -.369, w],
          [1.315, -.636, w],
          [1.067, -.491, w * 1.3],
          [.75 + .128 * cos(18 * t + 1.5 * j), -.718 + .133 * sin(12 * t + j), 1.4 * w],
          .096,
          .013,
          j % 2 ? phoenix : ochre,
        )
      }
    },
    0,
    0,
    -opening,
  )
}
function spine(t: number, s: number): V {
  const ph = TAU * 1.727 * t - .03
  return [
    -8.703 + 17.919 * t - s * .866,
    4.771 + .869 * sin(ph - .554 * s) + 2.012 * smooth(.482, .886, t - .016 * s),
    .846 * cos(.701 * ph - .518 * s + 1.237) + .73 * exp(-s * .757),
  ]
}
function pose(t: number, s: number): M {
  const x = norm(sub(spine(t, s - .034), spine(t, s + .034))), z = norm(cross(x, [0, 1, 0])), y = cross(z, x)
  return basis(x, y, z, spine(t, s))
}
function head(t: number): M {
  const p = spine(t, 0), d = norm(sub(spine(t, -.131), spine(t, .131)))
  const yaw = -.356 - .115 * sin(12 * t) + .063 * cos(24 * t),
    roll = .49 * d[1] + .223 * smooth(.316, .458, t) - .182 * smooth(.522, .661, t)
  const x: V = [cos(yaw) * cos(roll), sin(roll), -sin(yaw) * cos(roll)], z = norm(cross(x, [0, 1, 0]))
  return basis(x, cross(z, x), z, p)
}
function dragon(m: Model, t: number) {
  // March in arc length so the collars stay seated when the spine bends.
  let s = .668
  for (let i = 0; i < 29; i++) {
    const f = 1 - .153 * exp(-i) - .067 * sin(i * .374) - .718 * smooth(16, 29, i)
    const p = pose(t, s)
    m.save(p, () =>
      m.save(scale(min(1, f + .21), f, f), () => {
        m.memo('collar' + i % 6, () => scales(m, i % 6))
        if (i === 4 || i === 17) { for (const j of [-1, 1]) paws(m, j, t * TAU * 2.856 + (i === 4 ? 0 : PI) + 1.498 * j) }
      }))
    for (let j = 0; j < 5; j++) {
      const speed = len(sub(spine(t, s + .022), spine(t, s))) / .022
      s += .569 * min(1, f + .271) / 5 / speed
    }
  }
  m.save(pose(t, s), () => {
    for (let j = -3; j <= 3; j++) {
      const h = .269 * j, c = .22 * sin(13 * t + 1.11 * j)
      trace(
        m,
        [.248, 0, 0],
        [-.608, h, .137 * j],
        [-1.313, h + c, .261 * cos(j)],
        [-2.321 + .368 * abs(j), 1.219 * h + .218 * sin(17 * t + j), .09 * j],
        .209,
        .009,
        j % 2 ? phoenix : ochre,
        16,
      )
    }
  })
  m.save(
    head(t),
    () => mask(m, t, .095 + .065 * sin(t * TAU * 3) + .369 * smooth(.136, .376, t) * (1 - smooth(.42, .527, t))),
  )
}
function lantern(m: Model, x: number, y: number, z: number, r: number, t: number, bright = false) {
  m.at(
    x,
    y,
    z,
    () =>
      m.save(scale(r), () => {
        m.memo(bright ? 'red' : 'paper', () => {
          m.ball(0, -1.223, 0, 1, 1.251, 1, bright ? glow(0xee4213) : enamel(0xe72f1d), 9)
          for (let i = -2; i <= 2; i++) {
            const h = i * .383
            m.ring(0, -1.224 + h, 0, .995 * sqrt(1 - (h / 1.246) ** 2), .042, bright ? phoenix : gold, 16, 4)
          }
          for (let i = 0; i < 8; i++) {
            const a = TAU * i / 8
            const path: V[] = []
            for (let j = 0; j <= 8; j++) {
              const h = (j - 4) * .284
              path.push(ring(1.003 * sqrt(1 - (h / 1.25) ** 2), a, h - 1.224))
            }
            m.tube(path, .021, bright ? glow(0xff8e1e) : torch, 4)
          }
          for (const y of [-.096, -2.353]) m.cyl(0, y, 0, .568, .292, gold, .568, 12, .055)
          m.cyl(0, -2.921, 0, .186, .873, scarlet, .109, 8)
          m.dot([0, -2.589, 0], .154, torch, 5)
        })
      }),
    0,
    .076 * cos(t * 11 + z),
    .097 * sin(t * 12 + x),
  )
}
function roof(m: Model, w: number, d: number, h: number, c: Col, lux: boolean) {
  const clay = new Clay()
  const pos = (
    x: number,
    u: number,
    s: number,
  ): V => [x * w * (.634 + .366 * u), h * (1.183 * (1 - u) ** 2 + .486 * abs(x) ** 4 * (.184 + .816 * u)), s * (d * u)]
  const cols = lux ? 12 : 8
  for (const s of [-1, 1]) {
    for (let j = 0; j < 4; j++) {
      const v = j / 4, v1 = (j + 1) / 4
      for (let i = 0; i < cols; i++) {
        const a = i / cols * 2 - 1, b = (i + 1) / cols * 2 - 1
        const A = pos(a, v, s), B = pos(b, v, s), C = pos(b, v1, s), D = pos(a, v1, s)
        if (s < 0) clay.face(A, B, C, D)
        else clay.face(D, C, B, A)
        if (j === 3) {
          m.rod(D, C, .056, lux ? brass : bridge, .056, 6)
          if (lux && s === 1) {
            m.dot(D, .068, copper, 4)
            if (i % 2 === 0) m.dot(add(D, [.026, -.069, 0]), .043, torch, 4)
          }
        }
        if (lux && s === 1) m.rod(A, D, .037, metal(0x365475), .037, 6)
      }
    }
    const corner = pos(s, 1, 1)
    m.rod([0, 1.181 * h, 0], [s * .668 * w, 1.303 * h, 0], .082, copper, .082, 8)
    if (lux) {
      m.dot(corner, .091, gold, 4)
      m.rod(corner, add(corner, [.117 * s, .241, 0]), .084, brass, .018, 8)
    }
  }
  m.emit(clay.done(), c)
}
function ward(m: Model, lux: boolean, i: number, n: number) {
  const w = 1.763 + .263 * hash(i + 444), d = 1.041 + .271 * hash(i + 904)
  m.box(0, -3.132, 0, w * 1.547, 3.954, d * 1.707, bridge)
  m.box(0, -1.174, 0, w * 1.708, .144, d * 1.918, beams)
  if (lux) {
    m.box(0, -1.229, 0, w * 1.734, .047, d * 1.939, copper)
    m.box(0, -1.911, d * .856, w * 1.441, 1.12, .065, 0x30183c)
    for (let j = -4; j <= 4; j++) {
      const x = j * w * .175
      m.box(x, -1.91, d * .912, .088, 1.483, .146, beams, .013)
      if (j % 2) m.box(x + .157, -1.754, d * .883, .239, .644, .046, glow(0xc53b1a))
    }
  }
  for (let j = 0; j < n; j++) {
    const r = 1 - j * .087, h = j * 1.149, w1 = w * r, d1 = d * r
    m.box(0, h - .821, 0, w1 * 1.484, 1.599, d1 * 1.623, i % 2 ? 0x5a2043 : 0x782234)
    for (const s of [-1, 1]) {
      m.cyl(w1 * .701 * s, h - .724, d1 * .804, .087, 1.396, beams, .087, 9)
      if (lux) m.cyl(w1 * .701 * s, h - .18, d1 * .804, .119, .098, copper, .119, 9)
    }
    m.box(0, h - .08, 0, 1.636 * w1, .161, d1 * 1.723, bridge)
    for (let k = -3; k <= 3; k++) {
      const x = k * w1 * .171
      m.box(x, h - .607, d1 * .816, .126 * w1, .621, .046, hash((i + 33) * 24 + j * 7 + k) > .31 ? glow(0xe8651b) : 0x271632)
      if (lux) {
        m.box(x, h - .606, d1 * .846, .019, .643, .055, bridge)
        m.box(x, h - .587, d1 * .846, .161 * w1, .035, .056, bridge)
      }
    }
    m.at(0, h, 0, () => roof(m, w1, d1, j === n - 1 ? .753 : .595, roofs[(i + j + 30) % 3], lux))
    if (lux && j === 0) { for (const s of [-1, 1]) lantern(m, s * w1 * .916, h + .242, d1 * .979, .178, 0, true) }
  }
}
function town(m: Model) {
  m.box(0, -1.671, -9, 53, .689, 28, 0x341539)
  for (let i = -6; i <= 5; i++) {
    const x = i * 3.666, y = .525 + .617 * hash(i + 337), z = -4.741 - 1.283 * hash(i + 340)
    m.at(x, y, z, () => ward(m, true, i, 1 + (i % 3 === 0 ? 1 : 0)), .142 * sin(i * 11))
  }
  for (let i = -8; i <= 6; i++) {
    const x = i * 3.327 + 1.233, y = 1.047 + .681 * hash(i + 337), z = -10.268 - 1.997 * hash(i + 344)
    m.at(x, y, z, () => ward(m, false, i, 1 + floor(2.77 * hash(i + 242)) + (i % 4 === 0 ? 2 : 0)), .133 * sin(i * 48))
  }
  for (let i = -9; i <= 6; i++) {
    const x = i * 4.748, y = 2.072 + 4.592 * hash(i + 343), z = -15.261 - 3.792 * hash(i + 444)
    m.box(x, y - 6, z, 4.927, 11.28, 3, 0x29163a)
    m.cyl(x, y, z, 3.897, 1.061, 0x1e2140, .267, 4)
  }
  const rng = seed(827196)
  for (let i = 0; i < 251; i++) {
    const x = rng() * 77 - 48, y = 4 + rng() * 16, z = -17.941 - 5.75 * rng()
    m.dot([x, y, z], .016 + .066 * rng(), glow(i % 2 ? 0xf89a5d : 0x7da4f5), 4)
  }
}
function lanterns(m: Model, t: number) {
  for (let j = -3; j <= 3; j++) {
    const c = j * 6.287 + 1.486
    const at = (u: number): V => [c + 3.1435 * u, 1.638 + 1.188 * u * u + .033 * sin(9 * t + u * TAU), 3.312]
    const knots = Array.from({ length: 19 }, (_, i) => at(i / 9 - 1))
    m.tube(knots, .026, 0x2d1739, 6)
    m.cyl(c + 3.147, .623, 3.311, .096, 5.082, bridge, .083, 10)
    m.dot([c + 3.147, 3.16, 3.311], .117, brass)
    for (let i = -2; i <= 2; i++) lantern(m, ...at(i * .4), i % 2 ? .229 : .294, t, i % 2 === 0)
  }
  const rng = seed(72924)
  for (let i = 0; i < 39; i++) {
    const x = rng() * 44 - 26, y = rng() * 9 + t * (.737 + rng() * 2.74) + 1.661, z = -5.486 - rng() * 6
    const r = .088 + .118 * rng()
    m.cyl(x, y, z, r, 2.438 * r, i % 3 ? glow(0xf65c1d) : glow(0xe92522), r * 1.145, 8, r * .352)
    m.cyl(x, y - 1.172 * r, z, r * .85, r * .251, torch, r * .871, 8)
    m.dot([x, y - 1.384 * r, z], .361 * r, glow(0xffde78), 5)
  }
}
function burst(m: Model, p: V, dt: number, r: number, c: Col, seedN: number) {
  if (dt < 0 || dt > 1.23) return
  const rng = seed(seedN)
  for (let i = 0; i < 109; i++) {
    const a = i * 2.399963, h = -.998 + i / 55
    const d = mul([cos(a) * sqrt(1 - h * h), h, sin(a) * sqrt(1 - h * h)], .669 + .531 * rng())
    const loc = (u: number) => add(add(p, mul(d, r * (1.24 - 1.24 * exp(-2.43 * u)))), [0, -r * .518 * u * u, 0] as V)
    const h1 = dt * (.836 + .317 * rng()), glint = .86 + .239 * sin(62 * h1 + 1.83 * i)
    for (let j = 0; j < 6; j++) {
      const v = h1 - j * .055
      if (v <= 0) continue
      const k = loc(v), w = (1 - smooth(.72, 1.26, h1)) * (1 - j * .129)
      if (j === 0) {
        m.dot(k, .056 * w * glint + .017 * w, i % 7 === 0 ? torch : c, 4)
        m.rod(loc(max(0, v - .066)), k, .022 * w, c, .046 * w, 6)
      } else {
        m.dot(k, .045 * w * glint, c, 4)
        if (j < 4) m.rod(loc(max(0, v - .051)), k, .013 * w, c, .021 * w, 5)
      }
    }
  }
}
const start = .376, end = .719
const apex: V = [7.131, 9.532, -4.931]
function pearl(t: number): V {
  const launch = point(head(min(t, start)), [1.765, -.79, 0])
  if (t <= start) return launch
  const u = sat((t - start) / (end - start))
  const d = add(launch, [3.168, .963, 1.416]), e = add(apex, [-1.306, -1.678, 1.206])
  return bezier(launch, d, e, apex, u)
}
function wishes(m: Model, t: number) {
  if (t <= end) {
    const p = pearl(t)
    const size = .035 + .253 * smooth(.191, start, t)
    m.dot(p, size, glow(0xffe493), 10)
    for (let j = 0; j < 3; j++) {
      m.at(
        ...p,
        () => m.ring(0, 0, 0, size * (1.192 + .13 * j), .018, torch, 27, 5),
        t * 12 + j * 1.688,
        j * .573 + t * 22,
      )
    }
    for (let i = 0; i < 48; i++) {
      const f = i / 48, u = t - f * .142
      if (u < start) continue
      m.dot(
        add(pearl(u), mul([sin(i * 11.93), cos(i * 9.181), sin(i * 5.601)], f * .414)),
        .081 * (1 - f),
        i % 3 ? torch : glow(0xff571a),
        4,
      )
    }
  }
  burst(m, apex, (t - end) * 3.034, 3.813, glow(0xffaa39), 172)
  burst(m, [-3.712, 8.729, -6.124], (t - .752) * 3.114, 3.805, glow(0xf25776), 131)
  burst(m, [10.301, 10.23, -4.109], (t - .826) * 3.018, 3.211, glow(0x46dbef), 172)
  burst(m, [-1.432, 6.278, -3.682], (t - .905) * 3.342, 1.629, glow(0xffd84e), 12)
}
export function film(lens: Lens, t: number) {
  const p = spine(t, 0), lift = smooth(.297, .711, t), pull = smooth(.508, .94, t)
  const m = lens.begin({
    target: [
      p[0] - 1.038 + .723 * lift - 5.632 * pull,
      p[1] + .143 + .855 * lift - .516 * pull - .197 * sin(TAU * 1.727 * t - .03),
      p[2] * .782,
    ],
    span: 10.637 + 3.331 * lift + 7.667 * pull,
    yaw: .292 + .169 * sin(TAU * t - .412) - .113 * pull,
    pitch: .076 + .076 * sin(PI * t) + .064 * pull,
    distance: 30.831,
    sun: [.427, .693, 1.233],
    ambient: [.826, .883, 1.249],
    direct: [1.321, 1.034, .721],
    bounce: [1.537, .573, .296],
    directGain: 1.057,
    fill: 1.014,
    glow: 1.593,
    slab: 1.997,
    aperture: 1.106,
    softness: .059,
    contrast: 1.092,
    vignette: .283,
    haze: .077,
    hazeStart: -2.324,
    fog: 0x261041,
    sky: night,
    ground: 0xa12b4f,
    horizon: .956,
  })
  m.memo('city', () => town(m))
  lanterns(m, t)
  dragon(m, t)
  wishes(m, t)
}
