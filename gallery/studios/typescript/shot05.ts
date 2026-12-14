/** The Tin Cavalry. A rack of clockwork chargers rattles across the moat. */
import { Lens } from './lens.ts'
import { Clay, Model } from './mesh.ts'
import type { Section } from './mesh.ts'
import { cos, cubic, enamel, glow, hash, max, metal, PI, seed, sin, smooth, TAU, tone, water } from './math.ts'
import type { Col, V } from './math.ts'
import { axle, brass, cloud, coal, currents, ivory, ruby, steel, tree, valley, wheel, windowPane } from './props.ts'
const plaster = 0xffdfa7, stone = 0xd99e75, blue = enamel(0x2c5db6), trim = 0xf5c561, umber = 0x7f3e2c
function pennant(m: Model, t: number, w: number, h: number, c: Col) {
  for (let i = 0; i < 12; i++) {
    const edge = (k: number, s: number): V => {
      const a = k / 12
      return [
        -a * w,
        h * (s * (1 - a * .72) + a * .192 * sin(9 * a - TAU * 3 * t)),
        .154 * w * a * sin(6.28 * a - t * TAU * 3),
      ]
    }
    const a = edge(i, 0), b = edge(i, -1), d = edge(i + 1, -1), e = edge(i + 1, 0)
    const p = new Clay()
    p.face(a, b, d, e)
    p.face(e, d, b, a)
    m.emit(p.done(), i === 1 ? trim : c)
  }
}
function tower(m: Model, height: number, r: number, roof: boolean) {
  const h = height
  m.cyl(0, h / 2 - .25, 0, r, h + .5, plaster, r, 32)
  for (let i = 0; i < 7; i++) {
    const y = h * (i + .22) / 7
    for (let j = 0; j < 13; j++) {
      const a = (j + i * .5) * TAU / 13
      if (hash(i * 5 + j * 14) < .476) continue
      m.at(0, 0, 0, () => m.box(0, y, r, .29 * r, .119 * r, .065, stone, .03), a)
    }
  }
  for (const y of [.514, h - .881, h - .239]) m.cyl(0, y, 0, r * 1.076, .168, stone, r * 1.076, 32, .055)
  for (let j = 0; j < 6; j++) {
    const a = j * TAU / 6
    m.at(0, h * .654, 0, () => {
      m.box(0, 0, r, .259 * r, .652 * r, .081, 0x563547, .039)
      wheel(m, 0, .318 * r, r, .129 * r, .079, 0x563547, 12)
      m.box(0, -.346 * r, r, .458 * r, .078 * r, .214, stone, .032)
      m.box(0, .079 * r, r + .041, .129 * r, .546 * r, .029, glow(0xffb744), .014)
    }, a)
  }
  m.cyl(0, h - .109, 0, r, .497, plaster, r * 1.164, 32)
  m.cyl(0, h + .148, 0, r * 1.174, .082, stone, r * 1.174, 32, .036)
  if (roof) {
    for (let j = 0; j < 5; j++) {
      const a = 1 - j * .191
      m.cyl(
        0,
        h + .439 * r + j * .392 * r,
        0,
        a * r * 1.255,
        .594 * r,
        j % 2 ? 0x3e73ba : blue,
        max(.013, a - .278) * r * 1.268,
        20,
      )
    }
    m.cyl(0, h + 2.284 * r, 0, .082, .198, brass, .02, 12)
    m.rod([0, h + 2.24 * r, 0], [0, h + 3.139 * r, 0], .033, brass)
    m.dot([0, h + 3.173 * r, 0], .105, brass)
  } else {
    for (let i = 0; i < 12; i++) m.at(0, 0, 0, () => m.box(0, h + .42, r, .351, .486, .312, plaster, .043), i * TAU / 12)
    m.cyl(0, h + .152, 0, r * .861, .112, 0x9c633f)
  }
}
function palace(m: Model) {
  const rng = seed(48561)
  m.box(0, -.734, .571, 29, 1.261, 18, water(0x339fa7))
  for (const s of [-1, 1]) {
    for (let i = 0; i < 20; i++) {
      const x = s * (2.552 + .416 * i + .334 * hash(i + 9)), z = .357 + 3.678 * hash(i * 37)
      m.ball(x, -.098, z, .267, .051, .219, 0x447942, 5)
      m.ball(x + .113, -.118, z + .146, .213, .076, .257, 0x7bac57, 5)
      if (i % 3) continue
      for (let j = 0; j < 5; j++) m.at(x, .037, z, () => m.ball(0, 0, .081, .052, .074, .125, 0xff897b, 5), j * TAU / 5)
      m.dot([x, .112, z], .058, 0xffdb69, 4)
    }
  }
  for (let i = -6; i <= 6; i++) m.ball(i * 3.411, -.128, -7.648, 3.124, 1.114, 3.271, 0x69a555, 7)
  m.box(0, .079, -5.03, 20, .703, 9.88, stone, .069)
  m.box(0, .378, -4.372, 7.77, .19, 8.98, umber, .048)
  m.box(0, .018, 9.248, 24, .823, 10.332, 0x75b052, .157)
  for (let j = 0; j < 32; j++) {
    for (let i = -2; i <= 2; i++) {
      m.box(i * .685 + .095 * (j % 2), .439, 4.27 + j * .432, .666, .139, .417, j % 2 ? 0xedb987 : 0xe5a876, .031)
    }
  }
  for (const s of [-1, 1]) {
    for (let i = 0; i < 12; i++) {
      m.box(s * (1.766 + i * .543), .129, 4.312, .524, .749, .584, stone, .039)
      m.ball(s * (1.897 + i * .641), .33, 4.883, .599, .376, .491, 0x65923e, 5)
      for (let j = 0; j < 3; j++) {
        m.dot([s * (1.873 + i * .641) + rng() * .216, .673, 4.88 + rng() * .385], .069, i % 2 ? 0xff4840 : 0xffcd38, 4)
      }
    }
    for (let j = 0; j < 6; j++) {
      tree(
        m,
        s * (s > 0 ? 10.6 + j * .922 : 4.931 + j * .794),
        .426,
        5.128 + rng() * 3.41,
        1.872 + 1.271 * rng(),
        j % 2 ? 0x75b343 : 0x4c9e60,
        rng,
      )
    }
  }
  for (let i = -6; i <= 6; i++) {
    const x = i * 3.48
    valley(m, x, -.851, -10.722 + rng(), 2.473 + rng() * 2.28, 5.334 + rng() * 6.894, 1.326, 0x879db4, i, 0xfff0cc)
    cloud(m, x, 6.94 + rng() * 5.076, -12.361, rng() * 1.895 + .713, 0xfff0c9, i)
  }
  for (const s of [-1, 1]) {
    m.box(5.551 * s, 1.653, -1.273, 6.769, 3.581, 1.048, plaster, .056)
    m.box(5.551 * s, .622, -1.273, 6.768, .291, 1.204, stone, .049)
    m.box(5.551 * s, 3.417, -1.273, 6.768, .216, 1.183, stone, .056)
    for (let j = 0; j < 9; j++) m.box(s * (2.41 + j * .792), 3.668, -.961, .429, .431, .491, plaster, .036)
    for (let j = 0; j < 8; j++) {
      m.at(s * (2.702 + j * .823), 1.733, -.748, () => windowPane(m, 0, 0, 0, .312, .942, stone, 0x704455, 1))
    }
    m.at(s * 2.524, 0, -.292, () => tower(m, 4.768, 1.04, true))
    m.at(s * 7.647, 0, -1.324, () => tower(m, 4.04, 1.179, false))
    m.at(s * 4.587, 0, -4.662, () => tower(m, 5.814, .893, true))
    m.box(3.917 * s, 2.069, -.577, .782, 1.841, .117, ruby, .047)
    m.panel(3.917 * s, 1.243, -.581, [[-.389, 0], [0, -.375], [.389, 0]], .11, ruby)
    m.at(3.917 * s, 2.113, -.466, () => m.box(0, 0, 0, .376, .376, .063, trim, .019), 0, 0, .785)
  }
  m.at(0, 0, -6.348, () => tower(m, 5.876, 1.455, true))
  m.box(0, 1.511, -7.213, 28, 4.71, 1.331, 0xab7472, .061)
  for (let i = -7; i <= 7; i++) {
    const y = 2.773 + .581 * sin(i * 473.147)
    m.box(i * 1.986, y * .5, -6.286, 1.922, y, .949, i % 2 ? 0xfed886 : 0xe59873, .067)
    m.at(i * 1.986, y, -6.286, () => m.panel(0, 0, 0, [[-1.103, -.026], [0, 1.311], [1.103, -.026]], 1.361, 0xa8523c))
    windowPane(m, i * 1.986, y * .75, -5.831, .691, .621, 0xffdda8, 0x485170)
  }
  for (const s of [-1, 1]) {
    for (let j = 0; j < 6; j++) tree(m, s * (2.292 + j * 1.534), .591, -3.146, 1.792 + .419 * rng(), 0x388456, rng)
  }

  const p: Section[] = [[-2.376, 4.812], [-2.376, .307], [-1.374, .307]]
  for (let j = 0; j <= 28; j++) p.push([-1.374 * cos(PI * j / 28), 2.682 + 1.374 * sin(PI * j / 28)])
  p.push([1.374, .307], [2.376, .307], [2.376, 4.812])
  m.panel(0, 0, -.631, p, 1.184, plaster)
  m.box(0, 4.713, -.627, 4.659, .214, 1.458, stone, .036)
  for (let j = -2; j <= 2; j++) m.box(j * .692, 5, -.039, .387, .527, .41, plaster, .048)
  for (let j = 0; j < 13; j++) {
    const a = (j + .5) * PI / 13
    m.at(
      cos(a) * 1.519,
      2.682 + 1.519 * sin(a),
      .031,
      () => m.box(0, 0, 0, .354, .288, .171, j === 6 ? brass : stone, .028),
      0,
      0,
      a - PI * .5,
    )
  }
  for (const s of [-1, 1]) for (let j = 0; j < 6; j++) m.box(s * 1.523, .559 + j * .38, .056, .305, .355, .217, stone, .032)
  for (let i = 0; i < 17; i++) m.box((i - 8) * 1.172, .259, -1.482, 1.134, .793, 1.132, stone, .049)
}
function opening(m: Model, t: number) {
  const down = smooth(.012, .399, t), a = PI * .5 * (1 - down), height = smooth(.147, .451, t) * 3.613
  m.at(
    0,
    .42,
    .154,
    () => {
      for (let i = 0; i < 16; i++) m.box(0, 0, .119 + i * .254, 2.554, .195, .241, i % 2 ? 0x985333 : 0xb6683c, .023)
      for (const s of [-1, 1]) {
        m.box(1.19 * s, 0, 2.024, .163, .251, 4.072, metal(0x54475a), .041)
        for (let j = 0; j < 8; j++) m.ball(1.19 * s, -.143, .208 + j * .517, .061, .046, .061, brass, 4)
      }
      for (let j = 0; j < 3; j++) m.box(0, -.109, .259 + 1.773 * j, 2.497, .096, .152, metal(0x544357), .039)
      m.at(0, -.147, 2.033, () => m.cyl(0, 0, 0, .516, .191, brass, .508, 10, .032))
      m.at(0, -.247, 2.033, () => m.cyl(0, 0, 0, .341, .096, ruby, .341, 5, .033))
    },
    0,
    -a,
  )
  for (const s of [-1, 1]) {
    m.rod([s * 1.342, 3.364, .168], [s * 1.223, .463 + 3.629 * sin(a), .165 + 3.629 * cos(a)], .039, metal(0x3f3643))
    wheel(m, s * 1.377, 3.363, .129, .138, .25, brass, 16, .031)
  }
  m.at(0, height, -.312, () => {
    for (let i = -4; i <= 4; i++) {
      m.box(i * .298, 2.68 - height * .5, 0, .101, 3.78 - height, .103, metal(0x514451), .024)
      m.cyl(i * .298, .731, 0, .019, .323, brass, .102, 5)
    }
    for (let j = 0; j < 5; j++) {
      if (height + .893 + j * .632 < 4.53) m.box(0, .893 + j * .632, 0, 2.666, .098, .129, metal(0x514451), .016)
    }
  })
  for (const s of [-1, 1]) {
    m.at(s * 2.524, 7.97, -.292, () => pennant(m, t + s * .02, 1.279, .57, ruby))
    m.at(s * 4.587, 8.53, -4.662, () => pennant(m, t + .3, 1.164, .529, ruby))
  }
  m.at(0, 10.431, -6.348, () => pennant(m, t, 1.677, .722, ruby))
}
function knight(m: Model, t: number, c: Col, color: Col, x: number) {
  const spin = x / .172, rock = sin(spin * .503), beat = cos(spin * .503)
  m.box(0, .199, 0, .861, .136, 1.572, c, .05)
  m.box(0, .263, 0, .892, .043, 1.583, brass, .021)
  for (const s of [-1, 1]) {
    for (const d of [-1, 1]) {
      m.at(
        s * .403,
        .173,
        d * .519,
        () => {
          axle(m, 0, 0, 0, .172, .143, 0x55282d, 14, .025)
          axle(m, s * .079, 0, 0, .117, .052, brass, 14, .021)
          m.box(s * .119, 0, 0, .036, .044, .189, coal, .016)
        },
        0,
        spin,
      )
    }
  }
  m.rod([0, .214, 0], [0, .786 + .072 * rock, 0], .092, brass)
  m.at(
    0,
    .717 + .067 * rock,
    0,
    () => {
      m.ball(0, 0, 0, .358, .309, .636, color, 11)
      m.ball(0, .062, -.062, .382, .281, .474, c, 10)
      for (const s of [-1, 1]) {
        for (const d of [-1, 1]) {
          m.at(
            s * .203,
            -.067,
            d * .36,
            () => {
              m.ball(0, -.108, .047, .115, .221, .121, color, 6)
              m.cyl(0, -.291, .078, .121, .123, 0x49283a, .103, 10, .025)
            },
            0,
            d * .352 + s * .581 * beat,
          )
        }
      }
      m.at(
        0,
        .208,
        .464,
        () => {
          m.ball(0, .164, .072, .238, .41, .209, color, 8)
          m.ball(0, .441, .213, .263, .222, .374, color, 9)
          m.ball(0, .373, .476, .229, .167, .181, tone(color, .798), 8)
          for (const s of [-1, 1]) {
            m.dot([s * .221, .509, .279], .056, coal, 5)
            m.cyl(s * .129, .693, .136, .075, .198, color, .008, 7)
            m.rod([s * .19, .291, .46], [s * .317, .269, -.394], .028, 0x884332)
          }
          for (let j = 0; j < 7; j++) m.ball(0, .618 - j * .08, .012 - j * .042, .121, .14, .132, 0x682a2c, 5)
          m.at(0, .425, .391, () => m.cyl(0, 0, 0, .238, .058, brass, .238, 20), 0, PI / 2)
        },
        .064 * rock,
        -.33 + .103 * rock,
      )
      m.tube(
        cubic([0, .119, -.426], [0, .362, -.725], [.144 * beat, -.201, -.817], [.151 * beat, -.173, -.931], 8),
        [.068, .099, .124, .148, .156, .14, .117, .081, .014],
        0x733333,
        8,
      )
      m.at(
        0,
        .458,
        -.171,
        () => {
          m.cyl(0, .077, 0, .284, .564, c, .251, 18, .052)
          m.cyl(0, -.104, 0, .292, .077, brass)
          for (const s of [-1, 1]) {
            m.ball(s * .271, .228, 0, .164, .173, .17, steel, 8)
            m.rod([s * .279, .21, 0], [s * .387, .076, .241], .111, steel)
            m.dot([s * .39, .067, .253], .121, metal(0x54506a))
            m.ball(s * .301, -.272, .036, .113, .312, .139, steel, 7)
          }
          m.ball(0, .594, 0, .355, .387, .338, steel, 13)
          m.ball(0, .61, .098, .353, .13, .302, coal, 9)
          m.cyl(0, .502, 0, .361, .237, steel, .357, 20, .03)
          m.ring(0, .707, 0, .349, .037, brass, 20, 6)
          for (let i = -2; i <= 2; i++) m.box(.083 * i, .509, .36 - .019 * i * i, .029, .161, .03, coal, .011)
          m.cyl(0, .996, 0, .091, .129, brass, .085, 12)
          m.tube(
            cubic(
              [0, 1.029, 0],
              [0, 1.367, .043],
              [.108 * sin(20 * t), 1.326, -.366],
              [.108 * sin(20 * t), 1.071, -.517],
              10,
            ),
            [.056, .109, .135, .138, .141, .14, .124, .113, .086, .044, .011],
            c,
            10,
          )
          m.at(
            -.402,
            .083,
            .276,
            () => {
              m.cyl(0, .36, 0, .032, 1.871, brass, .032, 8)
              m.dot([0, 1.325, 0], .064, brass, 6)
              m.at(0, 1.269, 0, () => pennant(m, t, .792, .381, c), -.476)
            },
            0,
            -.044,
            -.163,
          )
          m.at(.431, .012, .208, () => {
            wheel(m, 0, 0, 0, .301, .092, brass, 16, .037)
            wheel(m, 0, 0, .053, .254, .042, c, 16, .008)
            m.box(0, 0, .096, .245, .071, .04, ivory, .012)
            m.box(0, 0, .091, .069, .31, .04, ivory, .014)
          }, .83)
        },
        0,
        .123 * beat,
      )
    },
    0,
    .068 * beat,
  )
}
export function film(lens: Lens, t: number) {
  const ride = smooth(.24, 1.091, t), z = -1.738 + 8.273 * ride
  const push = smooth(.147, .932, t)
  const m = lens.begin({
    target: [0, 3.659 - 2.038 * push, .223 + 5.814 * push],
    span: 18.417 - 10.431 * push,
    pitch: .312 - .132 * push,
    yaw: .326 + .524 * push,
    distance: 26 - 8 * push,
    sun: [-.77, 1, .721],
    sky: 0x8ecffa,
    ground: 0xfceab9,
    direct: [1.056, 1, .872],
    ambient: [.898, .907, 1.183],
    haze: .053,
    hazeStart: -2.781,
    fog: 0xd2edf1,
    glow: .649,
    softness: .039,
    aperture: 1.311,
    slab: 1.421,
    contrast: 1.065,
  })
  m.memo('fort', () => palace(m))
  currents(m, t, -.087, -12, 12, -.1, 4.217, 134, 0xa5eecf, 'x')
  opening(m, t)
  for (let j = 0; j < 5; j++) {
    const q = z - j * 1.964
    if (q < -5.879) continue
    m.at(
      .045 * sin(q * 3),
      .512,
      q,
      () => knight(m, t + j * .141, [ruby, blue, enamel(0x137a72), ruby, blue][j], j % 2 ? 0xad542b : ivory, q),
      .065 * sin(5 * q),
    )
  }
}
