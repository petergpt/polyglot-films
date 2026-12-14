/** The Snowline. A rack railway noses past the mouth of the pass. */
import { Lens } from './lens.ts'
import { Model } from './mesh.ts'
import type { Section } from './mesh.ts'
import {
  atan2,
  cos,
  enamel,
  fract,
  glass,
  glow,
  hash,
  ink,
  lerp,
  max,
  metal,
  PI,
  seed,
  sin,
  smooth,
  sqrt,
  TAU,
  velvet,
  water,
} from './math.ts'
import type { Col } from './math.ts'
import { axle, brass, copper, currents, fir, ivory, pebble, pin, steel, valley, wheel, windowPane } from './props.ts'
const snow = velvet(0xfffaff),
  engineRed = enamel(0xe93027),
  railY = 2.45,
  nearBlack = ink(0x182033),
  gradient = (x: number) => .46 - .025 * x * x
const step = (m: Model, x: number, fn: () => void) => m.at(x, railY, gradient(x), fn, atan2(.05 * x, 1))

function engine(m: Model) {
  m.box(0, .51, 0, 3.25, .25, 1.26, nearBlack, .07)
  m.box(0, .65, 0, 3.12, .115, 1.33, engineRed, .048)
  m.box(-1.024, 1.27, 0, 1.05, 1.32, 1.23, engineRed, .094, 2)
  m.box(-1.024, 1.925, 0, 1.18, .122, 1.38, brass, .056)
  m.box(-1.024, 2.02, 0, 1.33, .14, 1.55, nearBlack, .066, 2)
  m.ball(-1.024, 2.064, 0, .68, .14, .767, 0x263246, 12)
  for (const s of [-1, 1]) {
    m.at(-1.024, 1.464, s * .618, () => windowPane(m, 0, 0, 0, .7, .598, ivory, glow(0xffae3f), 2), s < 0 ? PI : 0)
    m.box(-1.024, .94, s * .625, .89, .075, .042, brass, .012)
    m.box(0, .68, s * .675, 3.08, .048, .064, brass, .014)
    for (let j = -3; j <= 3; j++) pin(m, -1.024 + .116 * j, .82, s * .624, .028, brass)
    m.rod([-.51, 1.39, s * .5], [1.29, 1.39, s * .5], .035, brass)
    for (let j = 0; j < 4; j++) m.rod([-.47 + .566 * j, 1.39, s * .5], [-.47 + .566 * j, 1.25, s * .39], .019, brass)
  }
  axle(m, .436, 1.115, 0, .478, 1.94, engineRed, 28, .036)
  for (let i = 0; i < 4; i++) axle(m, -.43 + .526 * i, 1.115, 0, .5, .078, brass, 28, .02)
  axle(m, 1.39, 1.116, 0, .493, .26, metal(0x353c47), 32, .06)
  axle(m, 1.527, 1.116, 0, .411, .063, brass, 32, .03)
  axle(m, 1.566, 1.116, 0, .35, .074, nearBlack, 32, .025)
  axle(m, 1.617, 1.116, 0, .253, .079, brass, 28, .035)
  axle(m, 1.675, 1.116, 0, .189, .073, glow(0xffd777), 28, .031)
  m.cyl(.978, 1.79, 0, .205, .593, metal(0x3d3840), .239, 22, .026)
  m.cyl(.978, 2.043, 0, .225, .269, metal(0x3d3840), .349, 22)
  m.cyl(.978, 2.176, 0, .36, .116, brass, .36, 24, .043)
  m.cyl(.978, 2.24, 0, .259, .024, nearBlack)
  for (const i of [-.24, .322]) {
    m.cyl(i, 1.606, 0, .176, .29, brass, .16, 16, .03)
    m.ball(i, 1.75, 0, .16, .096, .16, brass)
  }
  m.box(1.592, .484, 0, .18, .256, 1.52, engineRed, .04)
  for (const s of [-1, 1]) axle(m, 1.715, .514, s * .489, .141, .205, metal(0x383642), 14, .026)
  for (let j = -4; j <= 4; j++) m.rod([1.619, .421, j * .13], [1.867, .158, j * .154], .039, engineRed, .035, 7)
  m.box(1.827, .177, 0, .125, .085, 1.35, brass, .032)
}
function passenger(m: Model, trim: Col) {
  m.box(0, .51, 0, 2.887, .274, 1.21, nearBlack, .078)
  m.box(0, 1.22, 0, 2.734, 1.29, 1.22, trim, .104, 2)
  m.box(0, 1.394, 0, 2.766, .686, 1.25, ivory, .061)
  m.box(0, 1.907, 0, 2.975, .2, 1.44, nearBlack, .097, 2)
  m.ball(0, 1.952, 0, 1.469, .182, .706, metal(0x3b4252), 12)
  for (const j of [-1, 0, 1]) m.cyl(.75 * j, 2.124, 0, .125, .118, brass, .125, 12, .035)
  for (const s of [-1, 1]) {
    for (let i = 0; i < 5; i++) {
      m.at(
        (i - 2) * .514,
        1.393,
        s * .619,
        () => windowPane(m, 0, 0, 0, .404, .491, 0x70392a, glow(0xffa239), 3),
        s < 0 ? PI : 0,
      )
    }
    for (const i of [0, 1]) m.box(0, .743 + i * .228, s * .609, 2.606, .049, .048, brass, .016)
    for (const i of [-1, 1]) m.box(1.39 * i, 1.274, s * .533, .039, 1.107, .053, brass, .015)
  }
  m.box(-1.60, .47, 0, .44, .087, .15, steel, .026)
}
function drive(m: Model, travel: number, locomotive: boolean) {
  const wh = locomotive ? .324 : .294, spin = -travel / wh
  const positions = locomotive ? [-1.09, -.36, .37, 1.10] : [-1.103, -.462, .462, 1.103]
  for (const s of [-1, 1]) {
    for (const x of positions) {
      m.at(
        x,
        wh,
        s * .583,
        () => {
          wheel(m, 0, 0, 0, wh, .169, metal(0x333841), 20, .025)
          wheel(m, 0, 0, s * .094, wh * .817, .046, locomotive ? engineRed : metal(0x806058), 18, .015)
          for (let j = 0; j < 4; j++) {
            m.at(0, 0, s * .126, () => m.box(0, 0, 0, .034, wh * 1.44, .033, brass, .012), 0, 0, j * PI / 4)
          }
          wheel(m, 0, 0, s * .14, .077, .09, brass, 10, .017)
        },
        0,
        0,
        spin,
      )
    }
    if (locomotive) {
      const x = .153 * cos(spin), h = wh + .153 * sin(spin)
      m.box(x, h, s * .762, 2.334, .082, .081, steel, .027)
      for (const q of positions) wheel(m, q + x, h, s * .813, .068, .052, copper, 10, .021)
    }
  }
}
function line(m: Model, t: number, x: number) {
  for (let i = 0; i < 5; i++) {
    const loc = i === 0, p = x - i * 3.372
    if (p < -11.2) continue
    step(m, p, () => {
      if (loc) m.memo('engine', () => engine(m))
      else {m.memo('car' + i, () =>
          passenger(m, [engineRed, glass(0x007479), enamel(0xb72130), glass(0x135d71), enamel(0xd46621)][i]))}
      drive(m, x, loc)
      m.box(-1.609, .456, 0, .586, .118, .243, metal(0x4b3940), .034)
      m.box(1.55, .456, 0, .413, .118, .218, metal(0x4b3940), .034)
    })
  }
  for (let i = 0; i < 14; i++) {
    const a = fract(t * 1.81 + i / 14), r = (.145 + .45 * sqrt(a)) * (1 - smooth(.65, 1, a)), p = x + .978 - a * 4.67
    if (r < .002) continue
    const h = railY + 2.33 + 3.1 * a - .65 * a * a + .135 * sin(a * 7 + i), v = gradient(p) + .15 * sin(a * 4 + i)
    m.ball(max(p, -5.78), h, v, r * 1.17, r * .93, r * .88, velvet(0xfff6de), 8)
    m.ball(max(p, -5.78) + r * .69, h + r * .32, v + r * .3, r * .68, r * .63, r * .68, velvet(0xfffaf0), 6)
  }
}
function bridge(m: Model) {
  const stone = 0xcb704b
  for (let i = -2; i <= 3; i++) {
    const x = i * 3.6
    step(m, x, () => {
      const contour: Section[] = [[-1.83, -.292], [-1.83, -2.411], [-1.32, -2.411]]
      for (let j = 0; j <= 24; j++) contour.push([-1.32 * cos(j * PI / 24), -2.022 + 1.32 * sin(j * PI / 24)])
      contour.push([1.32, -2.411], [1.83, -2.411], [1.83, -.292])
      m.panel(0, 0, 0, contour, 1.53, stone)
      for (let j = 0; j < 15; j++) {
        const a = (j + .5) * PI / 15, r = 1.465
        m.at(
          r * cos(a),
          -2.022 + r * sin(a),
          .789,
          () => m.box(0, 0, 0, .318, .301, .158, j === 7 ? 0xffd797 : j % 2 ? 0xe49c65 : 0xf0ab74, .021),
          0,
          0,
          a - PI / 2,
        )
      }
      for (let k = 0; k < 3; k++) {
        for (const s of [-1, 1]) {
          m.box(s * (1.52 - k * .098), -.49 - k * .2, .777, .33, .1, .035, k % 2 ? 0xa45443 : 0xe78f57, .015)
        }
      }
      m.box(0, -.329, 0, 3.705, .18, 1.824, 0x884638, .029)
      m.box(0, -.201, 0, 3.705, .128, 1.774, 0xdba16e, .027)
      m.box(0, -.128, .824, 3.746, .091, .184, snow, .045)
    })
  }
  for (let i = -3; i < 3; i++) {
    step(m, i * 3.6 + 1.8, () => {
      m.box(0, -3.27, 0, 1.014, 2.719, 1.615, 0xac513e, .06)
      m.box(0, -2.278, 0, 1.143, .217, 1.781, 0xeab17d, .043)
      for (let j = 0; j < 7; j++) m.box(0, -2.497 - j * .243, .814, .82, .215, .038, j % 2 ? stone : 0xb76445, .01)
      m.box(0, -3.935, 0, 1.246, .389, 1.928, 0xedb077, .049)
    })
  }
  for (const s of [-1, 1]) {
    for (let k = -18; k < 25; k++) {
      const x = k * .55
      m.rod(
        [x, railY - .031, gradient(x) + s * .58],
        [x + .56, railY - .031, gradient(x + .56) + s * .58],
        .048,
        steel,
        .048,
        7,
      )
    }
  }
  for (let j = -38; j < 51; j++) step(m, j * .266, () => m.box(0, -.093, 0, .124, .082, 1.44, 0x704037, .013))
}
function alpine(m: Model) {
  const rng = seed(42419), rock = 0x6688a0
  m.box(0, -1.92, 0, 65, 1, 62, water(0x259aaa))
  for (let j = 0; j < 2; j++) {
    for (let i = -6; i <= 6; i++) {
      const x = i * 3.46 + rng(), h = 4.84 + rng() * 6.27 + (j ? 1.8 : 0)
      valley(m, x, -1.63, -8.46 - j * 4.1 + rng(), 2.75 + rng() * 2.41, h, .91, j ? 0x93acc7 : 0x7394ac, j * 148 + i, snow)
    }
  }
  for (let j = -6; j <= 5; j++) {
    const x = j * 2.6, z = -5.7 + rng()
    m.ball(x, -.768, z, 3.48, 1.882 + rng(), 2.081, snow, 7)
    for (let i = 0; i < 7; i++) {
      fir(m, x + rng() * 2.74, .605 + rng() * .48, z + rng(), 1.182 + rng() * 2.94, rng() < .5 ? 0x136069 : 0x134959, snow, i)
    }
  }
  for (const s of [-1, 1]) {
    for (let j = -2; j < 6; j++) {
      const x = s * (6.7 + rng() * 2.1), z = -2.27 + j * 1.48, h = .344 + rng() * 1.25
      m.ball(x, -1.819, z, 3.482, h + 1.35, 2.751, rock, 7)
      m.ball(x, -1.355, z, 3.34, h + 1.093, 2.615, snow, 7)
      for (let i = 0; i < 3; i++) {
        fir(m, x + s * .523 - rng() * 1.249, h - .644, z + rng(), 1.28 + rng() * 2.551, 0x155055, snow, i)
      }
    }
  }
  for (let j = 0; j < 32; j++) {
    const x = (rng() > .5 ? 1 : -1) * (2.48 + rng() * 3.99), z = -2 + rng() * 9.1, r = .178 + rng() * .613
    pebble(m, [x, -1.461, z], r, 0x46667a, j)
    m.ball(x, -1.387 + r * .52, z, r * .92, r * .38, r * .871, snow, 5)
  }
  bridge(m)
  // The entrance is built as a true portal, with a dark soffit and a deep
  // return. The trailing coaches emerge continuously from behind this wall.
  step(m, -6.48, () =>
    m.at(0, 0, 0, () => {
      const contour: Section[] = [[-2.08, 3.122], [-2.08, -2.3], [-1.11, -2.3]]
      for (let j = 0; j <= 24; j++) contour.push([-1.11 * cos(j * PI / 24), 1.409 + 1.11 * sin(j * PI / 24)])
      contour.push([1.11, -2.3], [2.08, -2.3], [2.08, 3.122])
      m.panel(0, 0, -2.649, contour, 5.298, 0x746577)
      m.box(0, 1.29, -4.29, 3.55, 2.9, .18, 0x18192e)
      for (let i = 0; i < 13; i++) {
        const a = PI * (i + .5) / 13
        m.at(
          1.267 * cos(a),
          1.41 + 1.267 * sin(a),
          .05,
          () => m.box(0, 0, 0, .307, .351, .229, i % 2 ? 0xdfaa7d : 0xd48762, .028),
          0,
          0,
          a - PI / 2,
        )
      }
      for (const side of [-1, 1]) {
        for (let i = 0; i < 8; i++) {
          m.box(side * 1.269, 1.278 - i * .29, .049, .329, .284, .232, i % 2 ? 0xc98867 : 0xe6a370, .023)
        }
      }
      m.box(0, 3.07, -2.49, 4.34, .202, 5.561, 0xddd9d9, .063)
      m.box(0, 3.193, -2.483, 4.488, .163, 5.57, snow, .077)
      for (let i = 0; i < 5; i++) {
        m.ball(-1.84 + i * .944, 3.234, -.419, .713, .186 + .094 * sin(i), .712, snow, 7)
      }
      m.ball(0, 3.21, -2.28, 2.262, 1.569, 2.41, snow, 8)
      for (const i of [-1, 0, 1]) {
        fir(m, i * 1.117, 3.554, -1.51, 1.697 + .333 * cos(i + .57), 0x14465b, snow, i + 1)
      }
      m.ball(-2.106, .341, -2.04, 1.271, 2.927, 2.788, 0x617687, 8)
      m.ball(-2.109, 2.997, -1.91, 1.111, .659, 2.326, snow, 8)
    }, PI / 2))
  for (const x of [-5.41, 5.39]) {
    step(m, x, () => {
      for (const a of [-1, 1]) {
        m.cyl(0, .723, a * .831, .037, 1.698, metal(0x373847), .031, 8)
        m.cyl(0, 1.5, a * .831, .11, .139, brass, .117, 12)
        m.ball(0, 1.684, a * .831, .139, .183, .139, glow(0xffaf30), 6)
        m.cyl(0, 1.908, a * .831, .186, .116, nearBlack, .038, 12)
      }
    })
  }
}
export function film(lens: Lens, t: number) {
  const x = lerp(-4.122, 7.655, t)
  const m = lens.begin({
    target: [lerp(-1.53, 2.53, t), 2.33, .28],
    span: 15.75 - .685 * sin(PI * t),
    yaw: .49 - .359 * t,
    pitch: .353 + .081 * t,
    distance: 33,
    sun: [-.37, 1, .79],
    sky: 0xa9d9ef,
    ground: 0xffdcad,
    ao: .88,
    softness: .039,
    focus: .39,
    slab: 1.05,
    aperture: 1.83,
    haze: .064,
    hazeStart: -2.05,
    fog: 0xc7e4ff,
    glow: .93,
    contrast: 1.096,
  })
  m.memo('alps', () => alpine(m))
  currents(m, t, -1.401, -5, 5, -5, 9, 164, 0x9ff7ef)
  line(m, t, x)
  for (let i = 0; i < 234; i++) {
    const x = hash(i * 19 + 81) * 23 - 11.5 + t * .87 + sin(7 * t + hash(i) * TAU) * .3, z = hash(i + 235) * 16 - 7
    const y = fract(hash(i * 225 + 9889) - t * (.43 + .24 * hash(i))) * 12 - 2
    const r = .016 + hash(i * 23) * .022
    m.dot([x, y, z], r, 0xfffdf5, 3)
  }
}
