/** Totality. A pearl clockwork moon is carried across a hammered sun. */
import { Lens } from './lens.ts'
import { Model } from './mesh.ts'
import type { Section } from './mesh.ts'
import {
  cos,
  enamel,
  exp,
  glow,
  hash,
  ink,
  metal,
  min,
  PI,
  ring,
  rotZ,
  seed,
  sin,
  smooth,
  sqrt,
  TAU,
  velvet,
} from './math.ts'
import type { Col, V } from './math.ts'
import { brass, copper, gear, hoop, ivory } from './props.ts'

const lapis = enamel(0x102558), onyx = ink(0x0b1025), gilt = metal(0xfccc62), casework = 0x47223b
const centerY = 2.65, sunR = 1.056, moonR = .716, orbit = 5.887, distance = 16.838
const spin = (t: number) => .974 * t - .367, angle = (t: number) => .937 * (t - .564) + 10.449 * (t - .564) ** 3
const alignment = (t: number) => exp(-(((t - .564) / .126) ** 2))
function star(m: Model, x: number, y: number, z: number, r: number, c: Col) {
  const p: Section[] = []
  for (let i = 0; i < 8; i++) p.push([cos(i * TAU / 8) * r * (i % 2 ? .259 : 1), sin(i * TAU / 8) * r * (i % 2 ? .259 : 1)])
  m.panel(x, y, z, p, r * .164, c)
}
function machine(m: Model) {
  m.cyl(0, -.584, 0, 7.113, .7, casework, 7.112, 108, .134)
  m.cyl(0, -.251, 0, 6.951, .317, gilt, 6.954, 112, .092)
  m.cyl(0, -.114, 0, 6.732, .262, lapis, 6.732, 108, .087)
  m.cyl(0, .056, 0, 5.962, .106, onyx, 5.964, 102, .039)
  for (let i = 0; i < 8; i++) {
    const r = 1.396 + i * .709
    m.ring(0, .116, 0, r, i === 7 ? .074 : .016, gilt, 100, 6)
  }
  for (let i = 0; i < 144; i++) {
    m.at(0, 0, 0, () => {
      m.box(0, .066, 6.483, .032, .073, i % 6 === 0 ? .437 : .179, i % 6 === 0 ? gilt : 0xc98648, .014)
      if (i % 6 === 0) {
        m.ball(0, .132, 5.776, .09, .036, .09, gilt, 5)
        m.rod([0, .112, 4.861], [0, .112, 5.409], .016, 0xa87644, .016, 5)
      }
      if (i % 12 === 0) m.at(0, .162, 5.088, () => star(m, 0, 0, 0, .318, gilt), 0, -PI / 2)
    }, i * TAU / 144)
  }
  for (let i = 0; i < 11; i++) {
    const h = .127 + i * .102
    m.cyl(0, h, 0, .889 - .033 * i, .117, i % 2 ? brass : lapis, .863 - .033 * i, 32, .019)
  }
  m.cyl(0, 1.329, 0, .155, .459, gilt, .177, 18, .047)
  m.cyl(0, 1.553, 0, .399, .217, lapis, .517, 28, .044)
  m.ring(0, 1.643, 0, .501, .041, gilt)
  // Enamel stars in a curved display shell. Their distances produce parallax.
  const rng = seed(321365)
  for (let i = 0; i < 492; i++) {
    const a = (rng() - .42) * 2.31, d = 13.456 + rng() * 7.99, y = -5.77 + rng() * 17.41, r = .029 + .059 * rng() ** 3
    const p: V = [-sin(a) * d, y, -cos(a) * d]
    if (i % 8 === 0) m.at(...p, () => star(m, 0, 0, 0, r * 4.384, glow(0xffcb71)), a)
    else m.dot(p, r, glow(i % 4 ? 0xbad0ee : 0xffbb73), 4)
  }
}
function sun(m: Model) {
  m.ball(0, 0, 0, sunR, sunR, sunR, 0xff8a0d, 28)
  for (let i = -8; i <= 8; i++) {
    const y = i * .117, r = sqrt(sunR * sunR - y * y)
    const path: V[] = []
    for (let j = 0; j <= 68; j++) {
      const a = TAU * j / 68, h = y + .071 * sin(4 * a + i * .381) * r
      path.push(ring(sqrt(sunR * sunR - h * h), a, h))
    }
    m.tube(path, .022, glow(0xffac33), 6)
  }
  for (let i = 0; i < 173; i++) {
    const u = hash(i * 319 + 18) * 2 - 1, r = sqrt(1 - u * u) * sunR, a = TAU * hash(i * 757)
    m.dot(ring(r, a, u * sunR), .023 + .031 * hash(i * 59 + 6), glow(0xffc551), 4)
  }
  // Concentric turned halos and individual tapered rays.
  for (let i = 0; i < 2; i++) hoop(m, 0, 0, -.016, 1.123 + i * .098, .021, gilt, 60, 6)
  for (let i = 0; i < 48; i++) {
    m.at(
      0,
      0,
      -.039,
      () => {
        const r = 1.289 + (i % 3 === 0 ? .253 : .057)
        m.rod([0, 1.115, 0], [0, r, 0], .044, gilt, .004, 5)
        if (i % 3 === 0) m.dot([0, r + .073, 0], .038, glow(0xffc44f), 5)
      },
      0,
      0,
      TAU * i / 48,
    )
  }
}
function mercury(m: Model) {
  m.ball(0, 0, 0, moonR, moonR, moonR, velvet(0x5b637e), 20)
  const rng = seed(17197)
  for (let i = 0; i < 31; i++) {
    const a = TAU * rng(), b = rng() * PI - PI / 2, r = .028 + .088 * rng()
    m.at(
      0,
      0,
      0,
      () => {
        m.ball(0, 0, moonR - .007, r * .927, r * .923, .024, 0x383655, 7)
        hoop(m, 0, 0, moonR - .015, r, .021, 0x7d7f91, 14, 6)
      },
      a,
      b,
    )
  }
}
function marble(m: Model, r: number, index: number) {
  const colours = [0xca4c2e, 0x027eac, 0xdb9967, 0x1cbaa6]
  m.ball(0, 0, 0, r, r, r, enamel(colours[index]), 18)
  if (index === 1) {
    const rng = seed(63749)
    for (let i = 0; i < 8; i++) {
      m.at(
        0,
        0,
        0,
        () => {
          for (let j = 0; j < 12; j++) {
            m.at(
              0,
              0,
              0,
              () => {
                m.ball(
                  0,
                  0,
                  r * .961,
                  r * (.128 + .128 * rng()),
                  r * (.118 + .119 * rng()),
                  r * .064,
                  i % 2 ? 0x9bcf8c : 0x56b270,
                  5,
                )
              },
              (rng() - .5) * .838,
              (rng() - .5) * 1.369,
            )
          }
        },
        i * TAU / 8,
        1.411 * rng() - .749,
      )
    }
    for (const s of [-1, 1]) m.ball(0, s * r * .91, 0, r * .401, r * .113, r * .425, ivory, 8)
  } else {
    for (let i = -4; i <= 4; i++) {
      const y = i * r * .206, ringR = sqrt(r * r - y * y)
      m.ring(0, y, 0, ringR, .031 + .017 * cos(i * 7), i % 2 ? ivory : copper, 32, 6)
    }
  }
  if (index === 2) {
    for (let i = 0; i < 4; i++) m.ring(0, 0, 0, r * (1.357 + i * .151), i === 0 ? .036 : .023, i % 2 ? brass : 0xffdaa5, 44)
  }
}
function arm(m: Model, r: number, a: number, h: number, y: number, f: () => void) {
  m.at(0, 0, 0, () => {
    m.rod([0, h, 0], [0, h, r], .051, brass, .05, 9)
    m.rod([0, h, r], [0, y, r], .062, gilt, .053, 10)
    m.rod([0, h + .137, .532], [0, h + .137, r * .691], .034, copper, .034, 8)
    m.rod([0, h + .137, r * .666], [0, h, r * .754], .031, copper, .031, 8)
    m.ball(0, h, r, .143, .127, .143, lapis, 7)
    m.cyl(0, h, r, .162, .091, gilt, .162, 16, .028)
    m.cyl(0, h, r * .648, .083, .353, brass, .083, 10, .021)
    m.at(0, y, r, f)
  }, a)
}
export function film(lens: Lens, t: number) {
  const middle = alignment(t), yaw = spin(t), pitch = .097 + .648 * (1 - exp(-(((t - .564) / .35) ** 2)))
  const m = lens.begin({
    target: [0, centerY, 0],
    yaw,
    pitch,
    span: 15.367 - 8.476 * exp(-(((t - .564) / .283) ** 2)),
    distance,
    sun: [-.75, 1, .526],
    ambient: [.73, .869, 1.22],
    direct: [1.282, 1.044, .714],
    bounce: [1.251, .626, .474],
    directGain: 1.137 - .824 * middle,
    fill: .944 - .668 * middle,
    sky: 0x100f32,
    ground: 0x09091b,
    haze: 0,
    focus: middle * 2.879,
    slab: 1.668 + 1.673 * middle,
    aperture: 1.059,
    vignette: .332,
    glow: .719,
    contrast: 1.084,
  })
  m.memo('brass', () => machine(m))
  for (let i = 0; i < 8; i++) {
    const a = i * PI / 4
    m.at(
      2.145 * cos(a),
      .288,
      2.145 * sin(a),
      () => m.memo('planetCog' + (i % 2), () => gear(m, .807, .113, i % 2 ? brass : copper, 14, 5)),
      TAU * t * (i % 2 ? 1 : -1),
      -PI / 2,
    )
  }
  for (let i = 0; i < 3; i++) {
    m.at(
      0,
      centerY,
      0,
      () => {
        m.ring(0, 0, 0, 7.115 + .158 * i, i === 1 ? .039 : .019, gilt, 100, 6)
        for (let j = 0; j < 12; j++) {
          m.dot(ring(7.115 + .158 * i, j * TAU / 12), i === 1 ? .091 : .041, i === 1 ? brass : gilt, 5)
        }
      },
      -.934 + .726 * t,
      .518 + i * .123,
      .338,
    )
  }
  arm(m, 2.175, 2.527 + t * 4.167, .447, 2.064, () => m.save(rotZ(.351), () => m.memo('red', () => marble(m, .321, 0))))
  arm(m, 3.621, -2.499 + 1.427 * t, .651, 2.773, () => {
    m.at(0, 0, 0, () => m.memo('blue', () => marble(m, .648, 1)), t * 6.78, 0, .371)
    m.at(
      0,
      0,
      0,
      () => {
        m.rod([0, 0, 0], [0, 0, 1.104], .023, gilt, .024, 7)
        m.dot([0, 0, 1.105], .157, 0xffdab1, 9)
      },
      t * 10,
      .516,
    )
  })
  arm(m, 4.741, .693 + 1.475 * t, .828, 3.269, () => m.save(rotZ(-.372), () => m.memo('ochre', () => marble(m, .768, 2))))
  arm(m, 5.142, 3.456 - .554 * t, .938, 1.574, () => m.memo('teal', () => marble(m, .461, 3)))
  arm(
    m,
    orbit,
    yaw + angle(t),
    1.069,
    centerY + orbit * Math.tan(.097),
    () => m.at(0, 0, 0, () => m.memo('pearl', () => mercury(m)), .911 * t),
  )
  m.at(0, centerY, 0, () => m.memo('star', () => sun(m)), .363 + .249 * t, 0, TAU * t * .374)
}
export function grade(lens: Lens, t: number) {
  const { width: w, height: h, data, depth, span } = lens
  const eclipse = alignment(t), scale = span / w, rad = sunR * sunR
  for (let y = 0; y < h; y++) {
    const v = (y - h * .5) * scale
    for (let x = 0; x < w; x++) {
      const index = (h - y - 1) * w + x, j = (y * w + x) * 3, z = depth[index], u = (x - w * .5) * scale, r2 = u * u + v * v
      const umbra = z > 4
      if (umbra) {
        const darkness = .881 * eclipse * smooth(7.331, 1.034, r2)
        data[j] *= 1 - darkness
        data[j + 1] *= 1 - darkness
        data[j + 2] *= 1 - darkness * .893
        continue
      }
      if (z > 1.151) continue
      const inside = r2 < rad
      const r = sqrt(r2)
      const halo = (.165 + .031 * eclipse) / (.143 + 4.34 * (r - sunR) * (r - sunR))
      const gold = inside ? .391 + (.5 + .5 * sin(t * 7 + v * 8 + sin(u * 11))) * .19 : 0
      data[j] = min(255, data[j] + halo * 142 + gold * 215)
      data[j + 1] = min(255, data[j + 1] + halo * 54 + gold * 113)
      data[j + 2] = min(255, data[j + 2] + halo * 10 + gold * 47)
    }
  }
}
