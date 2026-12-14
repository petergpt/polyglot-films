/** A carved songbird rides a sliding wooden cam. */
import { Lens } from './lens.ts'
import { Model } from './mesh.ts'
import type { Section } from './mesh.ts'
import { abs, cos, enamel, exp, ink, PI, sin, smooth, TAU } from './math.ts'
import type { Col } from './math.ts'
import { brass, copper, crest, gear, hoop, ivory, pin, ruby, wheel } from './props.ts'

const walnut = 0x794031, oak = 0xb76133, wood = 0x4b2326, green = enamel(0x206852), paint = 0x7fb9a4
function blossom(m: Model, x: number, y: number, z: number, r: number, c: Col) {
  m.at(x, y, z, () => {
    for (let j = 0; j < 6; j++) {
      m.at(
        0,
        0,
        0,
        () => m.ball(0, r * .496, 0, r * .286, r * .582, r * .216, c, 5),
        0,
        0,
        j * TAU / 6,
      )
    }
    m.ball(0, 0, r * .176, r * .318, r * .318, r * .26, brass, 6)
  })
}
function housing(m: Model) {
  // A deep cavity lets the bird recede completely between performances.
  m.box(0, 1.084, -3.529, 31, 22, .819, 0x195957)
  for (let i = -5; i <= 5; i++) {
    m.box(i * 1.903, 1, -3.093, .041, 18, .026, 0x4f9081)
    for (let j = -2; j <= 5; j++) {
      const x = (i + .5) * 1.903, y = j * 1.842
      m.at(x, y, -3.068, () => m.box(0, 0, 0, .548, .548, .032, 0x236662, .014), 0, 0, PI / 4)
      pin(m, x, y, -3.047, .065, 0xa47547)
    }
  }
  m.box(0, 0, -1.374, 7.115, 4.499, 2.732, walnut, .179, 2)
  m.box(0, 3.43, -2.731, 5.67, 3.09, .293, ink(0x210e1c), .078)
  for (const s of [-1, 1]) m.box(s * 3.427, 2.855, -1.355, .36, 1.55, 2.782, oak, .091)
  const contour: Section[] = [[-3.56, 2.115], [-1.171, 2.115]]
  for (let i = 0; i <= 22; i++) contour.push([-1.171 * cos(PI * i / 22), 3.574 + 1.171 * sin(PI * i / 22)])
  contour.push([1.171, 2.115], [3.56, 2.115], [3.56, 3.506], [0, 6.473], [-3.56, 3.506])
  m.panel(0, 0, -.116, contour, .255, walnut)
  m.box(0, 2.093, .05, 7.05, .228, .361, wood, .066)
  m.box(0, 2.207, .111, 7.226, .107, .317, brass, .042)
  m.box(0, 2.162, .419, 3.286, .21, .99, oak, .07)
  m.box(0, 2.251, .468, 3.136, .079, .902, brass, .033)
  for (const s of [-1, 1]) {
    m.box(s * 1.27, 2.919, .085, .196, 1.38, .322, oak, .083)
    m.box(s * 1.38, 2.919, .085, .085, 1.38, .232, brass, .038)
    m.box(s * 3.303, -.09, .065, .257, 4.181, .383, green, .092)
    for (let j = 0; j < 5; j++) m.box(s * 3.31, -1.824 + j * .834, .097, .333, .124, .416, brass, .044)
    // Garland running up the overhanging roof.
    m.at(
      s * 2.014,
      4.933,
      .067,
      () => {
        m.box(0, 0, -1.132, 5.577, .474, 3.728, wood, .127)
        m.box(0, .181, -1.163, 5.724, .263, 3.849, green, .089)
        m.box(0, -.133, .779, 5.58, .333, .21, oak, .09)
        m.box(0, .078, .855, 5.744, .081, .167, brass, .035)
        for (let j = -5; j <= 5; j++) {
          const x = j * .49
          m.at(
            x,
            -.141,
            .909,
            () => m.ball(0, 0, 0, .232, .132, .076, j % 2 ? 0x4c9874 : 0x72b27a, 5),
            0,
            0,
            s * (j % 2 ? .509 : -.48),
          )
          pin(m, x, -.14, 1.011, .049, brass)
        }
        for (let j = -12; j <= 12; j++) m.box(j * .227, .334, -1.169, .214, .122, 3.78, j % 2 ? green : 0x2e6b55, .05)
      },
      0,
      0,
      -s * .703,
    )
    for (let j = 0; j < 5; j++) {
      const x = s * (2.679 - j * .227), y = 3.492 + j * .246
      m.at(x, y, .041, () => m.ball(0, 0, 0, .296, .119, .089, j % 2 ? green : paint, 6), 0, 0, s * (j % 2 ? 1.494 : -.14))
    }
    blossom(m, s * 2.396, 3.844, .199, .29, ruby)
    for (let j = 0; j < 2; j++) blossom(m, s * (2.53 - j * .546), -1.542, .224, .289 - j * .055, j === 0 ? 0xd43332 : ivory)
  }
  crest(m, 0, 3.575, .12, 1.361, .188, .224, oak)
  crest(m, 0, 3.575, .135, 1.429, .068, .195, brass)
  for (let j = 0; j < 13; j++) pin(m, cos(j * PI / 12) * 1.266, 3.575 + sin(j * PI / 12) * 1.266, .228, .056, ivory)
  blossom(m, 0, 5.338, .198, .443, ruby)
  for (let j = 0; j < 3; j++) {
    m.box(0, -2.118 - j * .183, .099, 7.118 + j * .253, .203, .541 + j * .206, [wood, brass, oak][j], .062)
  }
  // Dial, inlaid rosette and alternating minute marks.
  wheel(m, 0, 0, .14, 1.90, .334, wood, 72, .114)
  wheel(m, 0, 0, .357, 1.743, .207, ivory, 72, .066)
  hoop(m, 0, 0, .409, 1.784, .107, brass, 70)
  hoop(m, 0, 0, .472, 1.108, .029, copper, 56)
  hoop(m, 0, 0, .467, .743, .017, brass, 52)
  for (let i = 0; i < 60; i++) {
    const a = i * TAU / 60
    m.at(
      0,
      0,
      .461,
      () => {
        if (i % 5 === 0) {
          m.panel(0, 1.406, .034, [[0, -.217], [-.082, .023], [0, .217], [.082, .023]], .064, wood)
          pin(m, 0, 1.41, .083, .038, brass)
        } else pin(m, 0, 1.512, .009, .036, wood)
        if (i % 5 === 0) m.ball(0, .493, .014, .087, .184, .023, 0xe2a66a, 5)
      },
      0,
      0,
      a,
    )
  }
}
function dial(m: Model, t: number) {
  const tick = smooth(.036, .245, t)
  for (const s of [-1, 1]) {
    m.at(s * 2.487, .511, .208, () => gear(m, .761, .091, copper, 16, 6), 0, 0, s * TAU * (t * .62 + tick * .125))
    m.at(s * 2.371, -.796, .203, () => gear(m, .533, .074, brass, 11), 0, 0, -s * TAU * (t * .62 + tick * .125) * 16 / 11)
    m.at(s * 2.587, 1.705, .217, () => gear(m, .419, .051, brass, 9), 0, 0, -s * TAU * (t * .62 + tick * .125) * 16 / 9)
  }
  for (const i of [0, 1]) {
    const h = i ? 1.524 : 1.047
    m.at(
      0,
      0,
      .592 + .097 * i,
      () => {
        m.panel(
          0,
          0,
          0,
          [[0, -.414], [-.115, -.284], [-.058, .219], [-.109, h * .762], [0, h], [.109, h * .762], [.056, .211], [
            .114,
            -.284,
          ]],
          .081,
          wood,
        )
        m.box(0, .393, .053, .03, .899, .04, brass, .014)
      },
      0,
      0,
      i ? .54 * (1 - tick) : PI,
    )
  }
  wheel(m, 0, 0, .801, .182, .189, brass, 20, .043)
  pin(m, 0, 0, .931, .087, ruby)
  m.at(
    0,
    -2.063,
    -.428,
    () => {
      m.box(0, -1.35, 0, .155, 2.754, .188, oak, .052)
      wheel(m, 0, -2.262, 0, .821, .353, brass, 36, .13)
      wheel(m, 0, -2.262, .187, .627, .134, green, 32, .059)
      blossom(m, 0, -2.262, .316, .461, ruby)
    },
    0,
    0,
    .399 * sin(TAU * 3 * t + .339),
  )
}
function bird(m: Model, t: number, call: number, show: number) {
  const blue = enamel(0x237ca0), crest = 0x15476c, red = 0xe2562e
  m.box(0, .046, -.868, 1.713, .162, 2.479, green, .073)
  m.box(0, .117, .209, 1.846, .083, .221, brass, .038)
  for (const s of [-1, 1]) {
    m.rod([s * .217, .144, .098], [s * .229, .495, 0], .057, copper)
    for (let j = -1; j <= 1; j++) m.rod([s * .217, .173, .084], [s * .217 + j * .105, .179, .322], .034, brass, .024, 7)
  }
  m.at(
    0,
    .797 + .038 * call,
    .014,
    () => {
      for (let j = -1; j <= 1; j++) {
        m.at(.166 * j, .012, -.743, () => m.ball(0, 0, 0, .158, .096, .552, crest, 8), -.191 * j, .482 + .172 * call)
      }
      m.ball(0, 0, 0, .587, .581, .643, blue, 15)
      m.ball(0, -.021, .327, .488, .504, .416, 0xffc672, 13)
      for (let j = -2; j <= 2; j++) {
        m.at(
          j * .109,
          .073 * abs(j),
          .714 - .028 * abs(j),
          () => m.ball(0, 0, 0, .048, .107, .034, red, 5),
          0,
          0,
          j * .281,
        )
      }
      for (const s of [-1, 1]) {
        m.at(
          s * .461,
          .188,
          0,
          () => {
            m.ball(s * .096, -.139, -.073, .187, .323, .518, crest, 10)
            for (let i = 0; i < 6; i++) {
              m.at(
                s * .219,
                -i * .056,
                -.596 + i * .132,
                () => m.ball(0, 0, 0, .066, .141, .296, i % 2 ? 0x39bdce : 0x73e5df, 6),
                0,
                -.53,
              )
            }
          },
          0,
          .463,
          s * call * 1.103,
        )
      }
      m.at(
        0,
        .597 + .073 * call,
        .247,
        () => {
          m.ball(0, 0, 0, .559, .542, .555, blue, 16)
          for (const s of [-1, 1]) {
            m.at(s * .256, .047, .419, () => {
              m.ball(0, 0, 0, .183, .207, .084, ivory, 9)
              const blink = 1 - .938 * exp(-((t - .584) ** 2) / .000089)
              m.ball(0, .014, .061, .117, .143 * blink, .067, enamel(0x130f20), 10)
              m.ball(-.039, .047 * blink, .129, .032, .031 * blink, .018, 0xffffff, 5)
            }, s * .492)
            m.ball(s * .403, -.148, .329, .108, .065, .063, red, 6)
          }
          // Upper and lower bills have a shared hinge. Each note lifts the crown.
          for (const s of [-1, 1]) {
            m.at(
              0,
              -.093 + s * .031,
              .483,
              () => {
                m.rod([0, 0, 0], [0, 0, .436], .158, s > 0 ? 0xffac2d : 0xe7701a, .023, 12)
              },
              0,
              -s * (.201 + .349 * call),
            )
          }
          for (let j = -1; j <= 1; j++) {
            m.at(
              j * .108,
              .488,
              -.164,
              () => m.ball(0, 0, 0, .102, .256 - .034 * abs(j), .129, j ? red : 0xfb9c2a, 7),
              .021,
              -.463,
              -j * .298,
            )
          }
        },
        .44 * sin(t * TAU * 1.85) * show,
        -.179 * call,
        .088 * sin(t * TAU * 3),
      )
    },
    .183 * sin(t * TAU * 1.44) * show,
    -.106 * call,
  )
}
export function film(lens: Lens, t: number) {
  const open = smooth(.151, .345, t) - smooth(.826, .997, t), show = smooth(.265, .421, t) - smooth(.747, .86, t)
  const call = [.454, .571, .693].reduce((x, c) => x + exp(-((t - c) ** 2) / .000489), 0)
  const end = smooth(.746, 1, t), rise = smooth(.056, .416, t) - .57 * end
  const m = lens.begin({
    target: [.014, .485 + 3.117 * rise, .785 + rise * .518],
    yaw: .308 * cos(PI * t),
    pitch: .037 + .086 * rise,
    span: 12.279 - 4.981 * rise + 6.501 * end,
    distance: 18,
    sun: [-1, 1.012, .971],
    ambient: [1, .851, .858],
    direct: [1.14, 1.048, .856],
    bounce: [1.2, .755, .49],
    softness: .084,
    slab: .674,
    haze: 0,
    focus: .341 * show,
    aperture: 1.335,
    contrast: 1.088,
    vignette: .31,
  })
  m.memo('clock', () => housing(m))
  dial(m, t)
  for (const s of [-1, 1]) {
    m.at(s * 1.147, 2.354, .089, () => {
      m.at(-s * .569, 0, 0, () => {
        m.box(0, .648, 0, 1.139, 1.301, .144, green, .065)
        m.at(s * .569, 1.226, 0, () => {
          const profile: Section[] = [[0, 0]]
          for (let i = 0; i <= 12; i++) {
            const a = i * PI / 24
            profile.push([-s * 1.139 * cos(a), 1.139 * sin(a)])
          }
          m.panel(-s * 1.138, 0, 0, profile.map(([x, y]) => [-x, y]), .135, green)
        })
        for (let j = 0; j < 4; j++) m.box(s * (j - 1.5) * .26, .621, .083, .21, 1.042, .069, paint, .034)
        for (const j of [0, 1]) m.box(0, .147 + j * 1.034, .097, 1.126, .106, .092, brass, .033)
        pin(m, -s * .365, .667, .169, .069, brass)
        m.box(0, .721, -.093, .964, 1.203, .063, oak, .029)
        blossom(m, 0, .721, -.148, .318, ivory)
        for (const z of [.221, 1.219]) m.box(0, z, -.14, .926, .089, .036, brass, .016)
      })
    }, s * open * 1.942)
    m.rod([2.343 * s, 3.478, -.044], [2.343 * s, 3.478, .386], .094, wood)
    m.box(2.343 * s, 3.479, .233, .197, .254, .374, oak, .061)
    pin(m, 2.343 * s, 3.476, .441, .081, brass)
    m.at(
      2.343 * s,
      3.425,
      .301,
      () => {
        m.cyl(0, -.286, 0, .176, .539, brass, .143, 20, .073)
        m.lathe(
          0,
          -.742,
          0,
          [[.571, 0], [.566, .079], [.408, .191], [.338, .577], [.271, .672], [.096, .737], [0, .756]],
          brass,
          32,
        )
        m.ring(0, -.731, 0, .539, .072, copper)
        m.dot([0, -.827, .044], .125, wood, 6)
      },
      0,
      0,
      s * .513 * call,
    )
  }
  m.at(0, 2.345, -1.589 + 3.032 * show, () => bird(m, t, call, show))
}
