/** Pressure Lock. The submarine and docking collar meet on a common axis.
 * Water scatter is evaluated along the view ray up to the first surface. */
import { Lens } from './lens.ts'
import { Model } from './mesh.ts'
import {
  abs,
  cos,
  cubic,
  enamel,
  floor,
  fract,
  glass,
  glow,
  hash,
  ink,
  lerp,
  max,
  metal,
  min,
  PI,
  ring,
  sat,
  seed,
  sin,
  smooth,
  sqrt,
  TAU,
  tone,
} from './math.ts'
import type { Col, V } from './math.ts'
import { axle, brass, copper, hoop, ivory, pebble, pin, steel, valley, wheel } from './props.ts'
const yellow = enamel(0xffae18),
  paint = enamel(0xe2602d),
  oyster = 0xcee4d2,
  blue = glass(0x105e75),
  navy = metal(0x264055),
  dark = ink(0x102b3d)
const ox = 4.762, oy = .77, oz = .238
function glassEye(m: Model, x: number, y: number, z: number, r: number, window: Col, trim: Col = brass, n = 8) {
  m.at(x, y, z, () => {
    wheel(m, 0, 0, 0, r * 1.272, r * .37, navy, 28, .09 * r)
    wheel(m, 0, 0, .169 * r, r * 1.192, r * .263, trim, 28, .1 * r)
    m.ball(0, 0, .24 * r, r * .956, r * .956, .382 * r, window, 12)
    hoop(m, 0, 0, .281 * r, r * .936, r * .065, navy)
    for (let i = 0; i < n; i++) pin(m, cos(i * TAU / n) * r * 1.069, sin(i * TAU / n) * r * 1.069, r * .308, .069 * r, steel)
    if (window === blue) {
      m.at(-r * .349, r * .465, r * .542, () => m.ball(0, 0, 0, r * .233, r * .041, r * .041, 0xbef5ff, 6), -.07, .08, .562)
      m.dot([-.629 * r, .212 * r, .504 * r], .051 * r, 0xddfaff, 5)
    }
  })
}
function submarine(m: Model) {
  axle(m, -.3, 0, 0, .782, 1.689, yellow, 36, .117)
  m.ball(-1.039, 0, 0, .85, .773, .768, yellow, 16)
  m.ball(.388, 0, 0, .945, .794, .794, yellow, 16)
  for (const x of [-1.035, .53]) axle(m, x, 0, 0, .803, .092, brass, 36, .031)
  axle(m, 1.266, 0, 0, .445, .308, navy, 24, .064)
  axle(m, 1.466, 0, 0, .375, .188, steel, 24, .049)
  axle(m, 1.608, 0, 0, .369, .111, brass, 24, .032)
  glassEye(m, -.373, .021, .763, .486, blue, ivory, 10)
  glassEye(m, .741, .018, .671, .282, blue, brass, 8)
  glassEye(m, -1.319, .012, .65, .191, glow(0xffe599), navy, 7)
  for (let j = 0; j < 9; j++) pin(m, -.971 + j * .164, -.553, .551, .027, brass)
  m.box(-.36, .782, 0, .941, .527, .68, yellow, .177, 2)
  m.box(-.36, 1.023, 0, 1.025, .102, .733, navy, .042)
  m.cyl(-.378, 1.24, 0, .137, .521, brass, .137, 16, .026)
  axle(m, -.225, 1.456, 0, .157, .591, paint, 16, .049)
  axle(m, .079, 1.456, 0, .199, .121, ivory, 16, .036)
  axle(m, .148, 1.456, 0, .132, .043, blue, 16)
  m.cyl(-.719, 1.147, .021, .076, .177, navy)
  m.dot([-.719, 1.257, .021], .093, glow(0xff6021))
  m.rod([-.223, .779, -.24], [-.912, 1.798, -.24], .022, steel)
  m.dot([-.912, 1.798, -.24], .066, paint)
  for (const side of [-1, 1]) {
    m.box(-.256, -.868, .414 * side, 2.267, .101, .126, navy, .048)
    for (const x of [-1.035, .55]) m.rod([x, -.626, .373 * side], [x, -.852, .416 * side], .05, brass)
  }
  m.at(-1.619, 0, 0, () => m.panel(0, 0, 0, [[-.397, -.72], [.364, -.398], [.35, .392], [-.41, .718]], .147, paint))
  axle(m, -1.939, 0, 0, .136, .764, navy, 16, .043)
}
function portholePod(m: Model) {
  m.ball(0, 0, 0, 1.91, 1.908, 1.91, paint, 24)
  m.cyl(0, -.143, 0, 1.931, 1.113, oyster, 1.931, 48, .078)
  for (const y of [-.703, .424]) m.ring(0, y, 0, 1.909, .085, navy, 48)
  for (let i = 0; i < 10; i++) {
    const a = TAU * i / 10
    m.at(0, 0, 0, () => {
      if (i !== 4 && i !== 5 && i !== 6 && i !== 7) glassEye(m, 0, -.117, 1.922, .308, glow(0xffae44), brass, 6)
      m.tube(
        [...[.427, .705, .913, 1.156, 1.383, 1.592, 1.761].map((y) => [0, y, sqrt(1.938 ** 2 - y * y)] as V)],
        .047,
        brass,
        7,
      )
    }, a)
  }
  m.at(0, 0, 0, () => glassEye(m, 0, -.099, 1.861, .85, blue, ivory, 17), -.47)
  m.cyl(0, 1.765, 0, .978, .204, navy, .978, 40, .074)
  m.cyl(0, 2.049, 0, .762, .492, ivory, .762, 32, .063)
  m.ball(0, 2.239, 0, .772, .439, .772, glass(0x17bdd8), 15)
  m.ring(0, 2.251, 0, .78, .083, brass)
  for (let i = 0; i < 13; i++) m.dot(ring(.814, TAU * i / 13, 2.08), .07, glow(0x47e6ea), 5)
  for (const s of [-1, 1]) {
    for (const u of [-1, 1]) {
      m.rod([s * 1.051, -1.163, u * .822], [s * 1.557, -3.551, u * 1.38], .251, navy, .164, 12)
      m.cyl(1.532 * s, -3.221, 1.28 * u, .387, .358, paint, .328, 16, .054)
    }
  }
  for (let i = 0; i < 2; i++) {
    const x = 1.211 - i * .313
    m.cyl(x, 2.076, -.36, .04, 1.872 - i * .423, brass, .04, 9)
    m.dot([x, 2.998 - i * .211, -.36], .116, glow(0xff6631))
  }
  axle(m, -1.872, 0, 0, .913, 1.066, navy, 32, .083)
  for (let i = 0; i < 5; i++) axle(m, -2.269 + i * .124, 0, 0, .939, .066, metal(0x546d76), 32, .027)
  axle(m, -2.414, 0, 0, 1.021, .204, paint, 40, .088)
  axle(m, -2.531, 0, 0, .763, .089, dark, 32, .033)
  axle(m, -2.58, 0, 0, .577, .085, steel, 32, .026)
  m.tube(cubic([.033, -1.46, 0], [.093, -3.312, -.294], [1.84, -2.548, .649], [5.68, -2.597, .877]), .291, copper)
}
function lock(m: Model, t: number) {
  m.memo('pod', () => portholePod(m))
  const clamp = smooth(.764, .926, t)
  for (let i = 0; i < 8; i++) {
    const a = TAU * (i + .419) / 8
    m.at(
      0,
      0,
      0,
      () => {
        m.box(-2.678, .755, 0, .369, .266, .252, paint, .052)
        m.box(-2.878, .751 - .177 * clamp, 0, .218, .304, .238, brass, .052)
        axle(m, -2.908, .779 - .177 * clamp, .017, .064, .266, t > .889 ? glow(0x23ffd6) : glow(0xff7f33), 10)
      },
      0,
      a,
    )
  }
  for (let j = 0; j < 6; j++) m.dot([-.654 + j * .215, 1.572, 1.085], .061, t > .767 + j * .019 ? glow(0x26ffee) : navy, 5)
}
function coral(m: Model, x: number, y: number, z: number, r: number, c: Col, rand: () => number) {
  const branch = (p: V, n: number, a: number, h: number) => {
    const b: V = [p[0] + sin(a) * h, p[1] + cos(a) * h, p[2] + h * (rand() - .5)]
    m.rod(p, b, .167 * h, c, .135 * h, 7)
    m.dot(b, .145 * h, n === 0 ? tone(c, 1.329) : c, 4)
    if (n > 0) {
      branch(b, n - 1, a * .583 - .235 - .458 * rand(), h * (.694 + rand() * .252))
      branch(b, n - 1, a * .63 + .131 + .757 * rand(), h * (.639 + rand() * .258))
    }
  }
  branch([x, y, z], 3, (rand() - .5) * .89, r * .346)
}
function bottom(m: Model) {
  const rng = seed(77822)
  m.box(0, -3.323, 0, 54, 1, 45, 0x1b777c)
  for (let i = -5; i <= 5; i++) {
    const h = 2.6 + rng() * 7.4
    valley(m, i * 3.471, -3.29, -10 + rng() * 3.6, 2.489, h, 1.449, 0x1b5368, i)
  }
  for (let i = 0; i < 90; i++) {
    const x = rng() * 21 - 10, z = rng() * 11 - 5, r = .188 + rng() * .663
    pebble(m, [x, -2.757, z], r, rng() < .5 ? 0x38596d : 0x1b465d, i)
    if (i < 21) coral(m, x, -2.649, z, 1.28 + 1.483 * rng(), [0xf1634a, 0xff9682, 0x26bdac, 0x9262b5][i % 4], rng)
  }
  for (let j = -2; j <= 2; j++) {
    const x = j * 3.717 - 1.34, z = -5.563 + rng(), a = 1.817 + rng() * 3.471
    m.cyl(x, -2.9 + a * .5, z, .674, a, navy, .674, 24, .083)
    m.ball(x, -2.9 + a, z, .83, .72, .834, glass(0x0087b0), 9)
    m.ring(x, -2.9 + a, z, .817, .081, copper)
    m.cyl(x, -2.351 + a, z, .22, .267, navy)
    m.dot([x, a - 2.152, z], .079, glow(0xff8133))
    for (let k = 0; k < 4; k++) wheel(m, x - .369 + .233 * k, a - 3.371, z + .591, .071, .151, glow(0x63d8cc), 8)
  }
  for (const x of [-7.941, 7.414, -5.421]) {
    pebble(m, [x, -2.426, 5.138], 1.63, 0x133346, x * 299)
    for (let i = 0; i < 5; i++) {
      coral(m, x + rng() * 2.18 - 1, -1.393, 5.063 + rng(), 1.45 + rng() * 1.631, i % 2 ? 0xe43354 : 0xf58b40, rng)
    }
  }
}
function garden(m: Model, t: number) {
  const rng = seed(412)
  for (let i = 0; i < 37; i++) {
    const x = rng() * 20 - 10, z = 3.431 * (rng() * 2 - 1)
    if (i % 3 === 0) {
      // Anemones open and close with the local current.
      const c = [0x46bd9f, 0xff604a, 0xee6069, 0x2cae96][i % 4]
      for (let j = 0; j < 14; j++) {
        const a = j * TAU / 14, h = .541 + .64 * rng(), r = .39 + .253 * sin(i * .522 + 3 * t + j * .31)
        const p: V = [x, -2.876, z], b: V = [x + r * cos(a), h - 2.819, z + r * sin(a)]
        m.tube(
          cubic(p, [x + .022, -2.571, z], [b[0] + .126 * sin(t * 8 + j), b[1] - .16, b[2]], b, 4),
          [.049, .106, .082, .072, .018],
          c,
          6,
        )
        m.dot(b, .055, i % 2 ? 0xffce78 : 0xff819d, 4)
      }
    } else {
      const c = [0xbd528e, 0x02abaf, 0xbd6a41, 0xf56d77][i % 4]
      for (let j = 0; j < 5; j++) {
        const s = .17 + .26 * rng(), r = .341 * rng(), a = TAU * rng()
        m.at(
          x + r * cos(a),
          -2.676 + rng() * .267,
          z + r * sin(a),
          () => {
            m.cyl(0, .061, 0, .057, .461, c, .129, 8)
            m.ball(0, .232, 0, s, .074, s, c, 5)
            m.ring(0, .239, 0, s * .922, .016, tone(c, 1.424), 12, 4)
          },
          a,
          .236,
          .242,
        )
      }
    }
  }
  for (let i = 0; i < 91; i++) {
    const x = rng() * 20 - 10, z = rng() * 10 - 4
    m.ball(x, -2.803, z, .10 + .116 * rng(), .043, .132, i % 2 ? 0x549da8 : 0x58bfc5, 4)
  }
  for (let i = 0; i < 24; i++) {
    const p = sat((t - .82 - i * .0027) / .212), r = .128 * sin(PI * p)
    if (r < .005) continue
    m.dot([1.785 + .433 * sin(i) * p, .766 + 2.643 * p + .648 * cos(i), .244 + .734 * sin(i)], r, glass(0x9adbec), 5)
  }
}
function shoal(m: Model, t: number) {
  const rng = seed(19602)
  for (let i = 0; i < 24; i++) {
    const x = 10.379 + rng() * 6.759 - t * 25.277,
      y = 3.076 + rng() * 1.585 + .332 * sin(8.671 * t + i),
      z = -2.24 + rng() * 1.62
    const r = .111 + .151 * rng()
    m.at(
      x,
      y,
      z,
      () => {
        m.ball(0, 0, 0, r * 1.456, r * .622, r * .564, 0xffac46, 6)
        m.dot([-r * .841, .184 * r, r * .4], r * .121, dark, 4)
        m.at(
          1.08 * r,
          0,
          0,
          () => m.panel(0, 0, 0, [[0, 0], [1.2 * r, -.662 * r], [1.2 * r, .662 * r]], r * .173, 0xff7c28),
          .626 * sin(t * 38.23 + i),
        )
      },
      .101 * sin(i + t * 11),
      0,
      .087 * sin(i + t * 16),
    )
  }
  for (let i = 0; i < 19; i++) {
    const x = rng() * 20 - 10, z = 3.62 + rng() * 1.811, h = 2.422 + rng() * 2.131
    if (abs(x) < 5.02) continue
    const path: V[] = []
    for (let j = 0; j < 9; j++) {
      const k = j / 8
      path.push([x + .39 * k * sin(5 * k + 7 * t + i), -2.781 + h * k, z + .301 * k * cos(k * 6 + i + t * 4)])
    }
    m.tube(path, [.063, .114, .161, .153, .137, .118, .091, .056, .006], i % 2 ? 0x15877e : 0x0c5f6d, 7)
  }
}
export function film(lens: Lens, t: number) {
  const m = lens.begin({
    target: [lerp(-.742, 1.622, t), .623, .211],
    span: 16.5 - 3.11 * smooth(.03, 1, t),
    yaw: -.44 + .287 * t,
    pitch: .132 - .08 * t,
    distance: 29,
    sun: [-.319, 1, .485],
    sky: 0x298494,
    ground: 0x042043,
    ambient: [.45, .79, 1.162],
    direct: [1.269, 1.252, 1.114],
    bounce: [.245, .67, 1.266],
    softness: .097,
    fill: .87,
    directGain: 1.128,
    haze: .178,
    hazeStart: -.448,
    fog: 0x10546b,
    glow: 1.45,
    focus: .431 + 2.126 * (1 - smooth(.05, .65, t)),
    slab: 1.583,
    aperture: 1.351,
    vignette: .36,
    contrast: 1.04,
  })
  m.memo('reef', () => bottom(m))
  m.at(ox, oy, oz, () => lock(m, t))
  const amount = smooth(-.172, .779, t),
    x = lerp(-6.329, ox - 2.562 - 1.667, amount),
    y = oy + (1 - amount) * (1.732 + .778 * sin(6.18 * t)),
    z = oz + 2.057 * (1 - amount)
  m.at(
    x,
    y,
    z,
    () => {
      m.memo('capsule', () => submarine(m))
      const a = min(.851, t) * TAU * 6
      m.at(
        -2.167,
        0,
        0,
        () => {
          for (let i = 0; i < 3; i++) {
            m.at(
              0,
              0,
              0,
              () => m.at(0, .349, 0, () => m.ball(0, 0, 0, .079, .346, .147, brass, 7), .494),
              0,
              i * TAU / 3,
            )
          }
          axle(m, 0, 0, 0, .144, .352, brass, 16, .056)
        },
        0,
        a,
      )
    },
    .48 * (1 - amount),
    0,
    -.317 * sin(PI * amount),
  )
  garden(m, t)
  shoal(m, t)
  for (let i = 0; i < 138; i++) {
    const a = fract(hash(i * 17 + 3) + t * (.72 + .466 * hash(i + 33))),
      r = .023 + .066 * hash(i * 131 + 929),
      u = i < 63 ? -3.281 + hash(i * 773) * 9.331 : x - 2.229 - .694 * a + hash(i * 743) * .43
    const p: V = [
      u + .131 * sin(a * 16 + i),
      i < 63 ? -2.783 + a * 10.132 : y + a * 7.414,
      i < 63 ? hash(i * 31) * 8 - 3 : z + .832 * a,
    ]
    m.dot(p, r, glass(0x5eeced), 4)
  }
  for (let i = 0; i < 166; i++) {
    m.dot(
      [hash(i * 73 + 7) * 19 - 9 + .446 * sin(t * 5 + i), fract(hash(i + 26) + t * .265) * 10 - 4, hash(i * 619) * 13 - 6],
      .008 + .017 * hash(i + 67),
      glow(0x56a8bb),
      3,
    )
  }
}
export function grade(lens: Lens, t: number) {
  const { data, width: W, height: H, depth: dep } = lens
  const lut = new Float32Array(W * 2 + 8)
  for (let i = 0; i < lut.length; i++) {
    const a = i / W + .00201 * sin(53 * i / W + .751 * t) + .007 * sin(i / W * 19 + .81 * t)
    const v = .5 + .23 * sin(a * 42 + 2.08 * t) + .15 * sin(a * 103 + 6 * t) + .12 * sin(a * 188 - .94 * t)
    lut[i] = v * v * 1.45
  }
  for (let y = 0; y < H; y++) {
    const fy = y / H, k = floor((.447 * fy + .067 + .024 * sin(4 * t)) * W)
    for (let x = 0; x < W; x++) {
      const j = (y * W + x) * 3, z = dep[(H - 1 - y) * W + x]
      const water = min(1, max(0, .554 - z * .084))
      const b = (.14 + lut[x + k]) * (1 - .796 * fy) * water
      data[j] = min(255, data[j] * (.939 + b * .125) + b * 14)
      data[j + 1] = min(255, data[j + 1] * (.992 + b * .092) + b * 51)
      data[j + 2] = min(255, data[j + 2] + b * 62)
    }
  }
}
