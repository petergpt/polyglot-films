/** The Wishing Pearl • Fiddle and miniature fireworks, synthesized at 48 kHz. */
import { writeSync } from 'node:fs'
const { PI, sin, cos, sqrt, abs, min, max, atan2, exp, round } = Math
const rate = 48000, length = 8 * rate, picture = .75, beat = .75, turn = 2 * PI
const left = new Float64Array(length), right = new Float64Array(length)
const clamp = (x: number) => min(1, max(0, x))
const mix = (a: number, b: number, t: number) => a + (b - a) * t
function smooth(a: number, b: number, t: number) {
  const x = clamp((t - a) / (b - a))
  return x * x * (3 - 2 * x)
}
function random(seed: number) {
  return () => {
    seed = Math.imul(1664525, seed) + 1013904223 | 0
    return (seed >>> 0) / 4294967296
  }
}
function add(i: number, x: number, pan: number) {
  if (i < 0 || i >= length) return
  left[i] += sqrt(1 - pan) * x
  right[i] += sqrt(1 + pan) * x
}
// Constant-peak band-pass section. The same recurrence also colours the air
// in the streets. Coefficients are set once for each physical resonance.
function band(hz: number, q: number) {
  const a = turn * hz / rate, k = sin(a) / (2 * q)
  const b = k / (1 + k), d = 2 * cos(a) / (1 + k), f = (k - 1) / (1 + k)
  let x1 = 0, x2 = 0, y1 = 0, y2 = 0
  return (x: number) => {
    const y = b * (x - x2) + d * y1 + f * y2
    x2 = x1
    x1 = x
    y2 = y1
    y1 = y
    return y
  }
}
function low(hz: number) {
  const v = 1 - exp(-turn * hz / rate)
  let y = 0
  return (x: number) => y += v * (x - y)
}

type Finger = [time: number, cents: number]
type Stroke = {
  at: number
  hz: number
  duration: number
  weight: number
  tilt: number
  vibrato: number
  fingers: Finger[]
}
const D4 = 293.664768, A4 = 440, E5 = 659.255114, F5 = 698.456463, G5 = 783.990872, A5 = 880
// Times inside each bow are seconds. Fretless cuts and mordents have small
// shoulders on either side so that finger movement is audible.
const score: Stroke[] = [
  {
    at: 0,
    hz: D4,
    duration: 1.074,
    weight: 1,
    tilt: .15,
    vibrato: 14,
    fingers: [
      [0, -22],
      [.042, 0],
      [.461, 0],
      [.492, 183],
      [.521, 197],
      [.544, 1],
      [.673, 0],
      [.710, 275],
      [.728, 290],
      [.77, 0],
      [.954, -5],
      [1.074, 31],
    ],
  },
  {
    at: 1.5,
    hz: A4,
    duration: .332,
    weight: .88,
    tilt: .86,
    vibrato: 11,
    fingers: [[0, -24], [.022, 1], [.184, 0], [.205, 96], [.234, 0], [.308, 2], [.332, 37]],
  },
  {
    at: 2,
    hz: E5,
    duration: 1.063,
    weight: .93,
    tilt: .46,
    vibrato: 18,
    fingers: [[0, -36], [.037, 0], [.628, 2], [.661, 104], [.708, 104], [.729, 3], [.786, 1], [.812, 97], [
      .858,
      -2,
    ], [1.04, 0]],
  },
  {
    at: 3.5,
    hz: F5,
    duration: .355,
    weight: .90,
    tilt: .7,
    vibrato: 12,
    fingers: [[0, -28], [.026, 0], [.262, 4], [.305, 1], [.35, -39]],
  },
  {
    at: 4,
    hz: E5,
    duration: .668,
    weight: .87,
    tilt: .28,
    vibrato: 15,
    fingers: [[0, 18], [.04, 0], [.35, 0], [.382, -183], [.404, -196], [.439, 0], [.635, 4]],
  },
  {
    at: 5,
    hz: G5,
    duration: .731,
    weight: .953,
    tilt: .64,
    vibrato: 19,
    fingers: [[0, -28], [.037, 0], [.335, 1], [.361, 193], [.409, 194], [.431, 3], [.637, 0], [.73, 104]],
  },
  {
    at: 6,
    hz: A5,
    duration: .326,
    weight: 1.045,
    tilt: .85,
    vibrato: 15,
    fingers: [[0, -32], [.032, 0], [.258, 4], [.313, -17]],
  },
  {
    at: 6.5,
    hz: G5,
    duration: .326,
    weight: .854,
    tilt: .39,
    vibrato: 11,
    fingers: [[0, 22], [.027, 0], [.181, 2], [.203, 164], [.235, 11], [.279, 0], [.326, -76]],
  },
  {
    at: 7,
    hz: E5,
    duration: .75,
    weight: .921,
    tilt: .17,
    vibrato: 25,
    fingers: [[0, 24], [.036, 3], [.127, 1], [.154, 117], [.198, 0], [.619, -3], [.75, -11]],
  },
]
const reference: Stroke = {
  at: 0,
  hz: D4,
  duration: 1.5,
  weight: 1,
  tilt: .28,
  vibrato: 8,
  fingers: [[0, 0], [1.5, 0]],
}
function pressureWave(p: number, b: number) {
  // atan2 sums a decaying harmonic series. The corner of the travelling
  // string passes the bridge once per period, rounded by damping at the hair.
  return atan2(b * sin(p), 1 - b * cos(p))
}
function fiddle(single: boolean) {
  const bridge = new Float64Array(length)
  const strokes = single ? [reference] : score
  const first = single ? .02 : picture
  for (const [index, n] of strokes.entries()) {
    const rand = random(23649 + 3473 * index), drift = low(12), pitchNoise = low(24), grain = low(3600)
    const bite = band(4330, 1.5), scratch = band(1730, 1.8), split = low(945)
    const start = round(rate * (first + n.at * beat)), short = n.duration < .45
    const bow = index % 2 === 0 ? 1 : -1
    let phase = 0, trem = .21 * index, finger = 1, scrape = 0, previousPressure = 0
    for (let i = 0; i < rate * (n.duration + .303); ++i) {
      const t = i / rate, u = t / n.duration
      while (finger + 1 < n.fingers.length && t >= n.fingers[finger][0]) ++finger
      const [a, h] = n.fingers[finger - 1], [b, k] = n.fingers[finger]
      const bend = mix(h, k, smooth(a, b, t))
      const vibrato = n.vibrato * smooth(.059, short ? .143 : .251, t) * (1 - .52 * smooth(.77, 1, u))
      trem += turn / rate * (5.32 + .77 * n.tilt + .49 * sin(turn * .86 * t + index) + .443 * u)
      const vibratoWave = sin(trem) + .119 * sin(trem * 2 + .677)
      const unstable = pitchNoise(rand() * 2 - 1)
      const cents = bend + vibratoWave * vibrato + unstable * (72 + 257 * exp(-32 * t)) +
        .78 * sin(turn * 2.43 * t)
      const hz = n.hz * 2 ** (cents / 1200)
      phase += hz * turn / rate
      if (phase >= turn) {
        phase -= turn
        scrape = .69 * scrape + .31 * (2 * rand() - 1)
      }
      const attack = smooth(0, short ? .019 : .028, t),
        release = exp(-max(0, t - n.duration) * (short ? 38 : index === 8 ? 16 : 24))
      const undulation = .655 + .281 * sin(PI * min(1, u)) + .295 * exp(-((t - .067) ** 2) / .0036) -
        .153 * exp(-((u - .397) ** 2) / .012)
      const pressure = (.82 + .175 * n.tilt) * undulation + 1.61 * drift(rand() * 2 - 1) +
        .051 * sin(trem + .332)
      const distance = .124 - .034 * n.tilt + .027 * cos(3 * u + .812 * index) + .017 * scrape
      const edge = .47 + .53 * pressure
      const alpha = exp(-hz / (edge * (6056 - .997 * n.hz) * release ** .26))
      const excitation = pressureWave(phase, alpha) -
        .222 * pressureWave(phase + turn * distance, alpha * .974) -
        .201 * pressureWave(phase - turn * distance, alpha * .978) + .14 * sin(phase + .3)
      const air = rand() * 2 - 1
      const grit = bite(air) + .57 * scratch(air)
      const change = min(1, abs(k - h) * .009) * sin(PI * clamp((t - a) / (b - a)))
      const friction = (.083 + .549 * exp(-t * 41) + .093 * change) * grit + .079 * grain(air) * excitation
      const impulse = .269 * exp(-37 * t) * smooth(0, .003, t) * grit
      const drive = (excitation - .58 * split(excitation)) * (1 + .114 * scrape) * pressure * attack +
        friction * smooth(0, .004, t) + impulse
      const tone = .83 * drive + .17 * previousPressure
      previousPressure = drive
      bridge[start + i] += bow * n.weight * release * smooth(.303, .232, t - n.duration) * tone
    }
  }
  // Two damped bridge reflections make shallow combs whose relative phase
  // changes with every slide. They stay inside the body, under 3 ms apart.
  for (const [path, loss, tap, pan] of [[79, .383, .087, -.521], [109, -.418, .111, .553]]) {
    const flex = new Float64Array(path)
    const soften = low(6231)
    for (let i = 0; i < length; i++) {
      const j = i % path
      const reflected = soften(flex[j])
      flex[j] = bridge[i] + reflected * loss
      add(i, reflected * tap, pan)
    }
  }
  // Air cavity, skin modes and bridge. Each radiates in a slightly different
  // direction. Their damping carries the note across quick bow changes.
  const modes = [
    [303, 6, .32, -.16],
    [448, 7, .37, .21],
    [564, 5.7, .47, -.02],
    [703, 5.2, .31, -.18],
    [872, 6.8, .45, .17],
    [1122, 7, .26, .01],
    [1369, 6.9, .293, -.19],
    [1730, 6, .405, .15],
    [1911, 7.73, .213, -.24],
    [2271, 6.2, .282, .29],
    [2687, 4.75, .307, -.27],
    [3209, 5.3, .359, .21],
    [3838, 5.1, .164, .17],
    [4778, 3.75, .121, -.18],
    [5571, 4.31, .087, .12],
  ]
  for (const [hz, q, gain, pan] of modes) {
    const response = band(hz, q)
    for (let i = 0; i < length; i++) add(i, response(bridge[i]) * gain, pan)
  }
  for (let i = 0; i < length; ++i) {
    add(i, bridge[i] * .145, 0)
    if (i > 27) add(i, bridge[i - 27] * .038, -.61)
    if (i > 63) add(i, bridge[i - 63] * .042, .57)
  }
}

const frame = (n: number) => picture + n / 24
const sPan = (p: number) => min(.89, max(-.89, p))
function paint(at: number, seconds: number, sound: (t: number, i: number, u: number) => void) {
  const start = round(at * rate), end = min(length, start + round(seconds * rate))
  for (let i = start; i < end; i++) {
    const t = (i - start) / rate
    sound(t, i, t / seconds)
  }
}
// Each plaque has a little ceramic body with a bright metallic stud.
// Split, rapidly damped modes make the impact much shorter than a bell.
function chink(at: number, hz: number, amp: number, pan: number, tau: number) {
  paint(at, 6 * tau, (t, i, u) => {
    const p = turn * hz * t
    const ring = sin(p + .4) * .573 + sin(p * 1.072 + .037) * .314 +
      exp(-2 * t / tau) * (.418 * sin(p * 2.736) + .281 * sin(p * 3.409))
    const a = amp * smooth(0, .00049, t) * exp(-t / tau) * smooth(1, .78, u)
    add(i, ring * a, pan)
  })
}
// Air moving through the gaps in the mechanical head and the paper lanterns.
function brush(at: number, duration: number, p: number, q: number, hz: number, gain: number, rng: () => number) {
  const puff = band(hz, 1.13), paper = band(3.74 * hz, 1.6), dust = band(8.64 * hz, 1.5), flutter = low(33)
  paint(at, duration, (_, i, u) => {
    const a = sin(PI * u) ** 1.862, x = rng() * 2 - 1
    add(
      i,
      (puff(x) * 2.126 + paper(x) * .734 + dust(x) * .182) * a * gain * (.85 + 6.26 * flutter(x)),
      mix(p, q, u),
    )
  })
}
function flight() {
  const rand = random(218691)
  for (let j = 0; j < 2; j++) {
    const rumble = band(149 + 51 * j, .89), flutter = band(591 + 159 * j, 1.726)
    paint(.179, 7.096, (t, i, u) => {
      const x = 2 * rand() - 1
      const shape = .86 + .182 * sin(2.01 * t + .764 * j) + .125 * sin(3.866 * t + .311 * j)
      const a = smooth(0, .992, t) * smooth(1, .744, u) * shape
      add(i, (rumble(x) * .344 + flutter(x) * .094) * a, j === 0 ? -.664 : .621)
    })
  }
  // The travelling bend rolls along the 29 collars. Each cycle takes
  // 143 / 1.727 frames. At each bend, groups of adjacent plates tap in turn.
  for (let k = -3; k < 5; k++) {
    for (let collar = 0; collar < 29; collar++) {
      const s = .668 + .568 * collar
      const u = (PI * (k + .5) + .554 * s + .03) / (turn * 1.727)
      const pull = smooth(.508, .94, u)
      const position = (1.04 + 3.704 * pull - s * .857) / (5.292 + 5.216 * pull)
      if (u < 0 || u > .994 || position < -1.21) continue
      const at = frame(143 * u) + .016 * (rand() - .5)
      const gain = smooth(-1.21, -.87, position) * (1 - .759 * pull) * (.63 + .37 * rand())
      const pan = sPan(position * .84)
      const freq = 1150 + rand() * 599 + 16 * collar
      const scale = rand()
      if (scale > .681) chink(at + .017, freq * 1.58, gain * .092, pan, .069)
      for (let j = 0; j < 3; j++) {
        const when = at + j * .019 + .007 * rand()
        const a = (1 - .239 * j) * gain
        chink(when, freq * (.85 + .328 * rand()), a * .267, sPan(pan + .066 * j), .013 + .007 * rand())
        chink(when + .003, freq * .42, a * .129, pan, .007)
        if (scale > .421) chink(when + .011, 1.891 * freq, a * .089, pan, .028)
      }
    }
  }
  // The paws circle in pairs and the whiskers flick with the turn of the head.
  for (let i = 0; i < 6; i++) {
    const at = frame(24.998 * i + 1.81), g = i > 3 ? .078 : .202
    brush(at, .539, .18, -.66, 384 + rand() * 151, g, rand)
    brush(at + .112, .588, .293, -.574, 661 + rand() * 93, g * .662, rand)
  }
  brush(frame(1), .743, -.7, .184, 282, .326, rand)
  brush(frame(29), 1.008, .511, .144, 321, .352, rand)
  brush(frame(69), 1.431, .38, -.692, 241, .271, rand)
  for (const [f, w] of [[44, 1], [122, .29]]) {
    chink(frame(f), 675, .109 * w, .367, .011)
    chink(frame(f + 2), 1305, .079 * w, .347, .016)
  }
}
function wish() {
  const rand = random(1843133)
  const formation = frame(28), release = frame(54), flash = frame(103)
  // Three light rings gather against the tongue before breaking free.
  for (let j = 0; j < 3; j++) {
    const t = formation + .206 * j
    chink(t, 1718 + j * 334, .083 + .034 * j, .542, .093)
    chink(t + .073, 2724 + j * 311, .065, .428, .121)
    let angle = turn * .161 * j
    paint(t, release - t + .221, (x, i, u) => {
      angle += turn / rate * (1522 + 51 * j + 36 * sin(turn * (.873 * x + j)) + 405 * u ** 2)
      const a = .034 * sin(PI * u) ** 2 * (1 + .534 * cos(13 * x + j * 1.77))
      add(i, a * (sin(angle) + .25 * sin(2 * angle)), .433 + .163 * sin(turn * (.783 * x + j / 3)))
    })
  }
  // Launch pressure, tongue click and the lower wooden jaw clicking shut.
  brush(release - .092, .339, .161, .63, 276, .583, rand)
  chink(release, 1032, .203, .403, .042)
  chink(release + .013, 2211, .174, .552, .075)
  paint(release, .212, (t, i, u) => {
    const c = smooth(0, .005, t) * exp(-26 * t) * smooth(1, .69, u)
    add(
      i,
      c * (.236 * sin(turn * (141 * t + 3.7 * (1 - exp(-21.4 * t)))) + .17 * sin(turn * (275 * t + 9 * t * t))),
      .392,
    )
  })
  chink(frame(74), 541, .17, .21, .024)
  chink(frame(74) + .018, 2712, .084, .21, .022)
  // A moving whistle surrounded by fizz. Its pitch follows the acceleration
  // and the apparent slowdown of the pearl at the top of its flight.
  let phase = 0
  const flutter = low(29), flare = band(3818, 1.281), gale = band(1602, 2.06)
  const sweep = flash - release
  paint(release, sweep + .018, (t, i, u) => {
    const noise = rand() * 2 - 1, ripple = flutter(noise)
    const hz = 825 + 958 * smooth(.01, .816, u) + 292 * sin(PI * u) + 322 * smooth(.742, .994, u) + 189 * ripple
    phase += turn * hz / rate
    const pan = .514 + .167 * sin(PI * u) - .21 * u
    const a = smooth(0, .066, u) * smooth(1, .961, u)
    const pitch = (.044 + .016 * sin(turn * (3.24 * t + 1.682 * u * u)) + .084 * ripple) *
      (sin(phase) + .278 * sin(2.003 * phase) + .272 * sin(phase * 1.526)) * smooth(1, .663, u)
    add(i, a * (pitch + .127 * flare(noise) + .114 * gale(noise)), pan)
  })
  for (let j = 0; j < 67; j++) {
    const u = (j + .44 * rand()) / 67
    const pan = .484 + .233 * sin(PI * u) - .25 * u - .162 * rand()
    chink(release + sweep * u, 2321 + 1866 * rand(), .038 + .075 * rand(), pan, .012 + .01 * rand())
  }
}
// A bright pressure front, a low falling report and two much softer
// reflections among the roof tiles. Each shell differs in scale and colour.
function firework(f: number, pan: number, size: number, colour: number) {
  const rand = random(681 * f + colour), start = frame(f)
  const report = (at: number, amount: number, q: number, reflection: number) => {
    const body = band(91 / size, .843), woody = band(309 / size, 1.113), charge = band(1187 / size, 1.359)
    const edge = band(5398 / size, 1.229)
    const seconds = 1.533 * size
    paint(at, seconds, (t, i, u) => {
      const x = rand() * 2 - 1, s = t / size
      const high = (edge(x) * .76 + charge(x) * .922) * exp(-40 * s)
      const low = (body(x) * 3.798 + woody(x) * .978) * exp(-5.372 * s)
      const pulse = sin(turn * (47.481 * s + 2.816 * (1 - exp(-31.9 * s)))) * .414 * exp(-10.621 * s) *
        smooth(0, .009, s)
      const attack = smooth(0, .0015 + .009 * reflection, t)
      const y = attack * amount * (high * (1 - .693 * reflection) + low + pulse) * smooth(1, .727, u)
      add(i, y, mix(q, q * .69, clamp(3 * u)))
    })
  }
  report(start, .884 * size, pan, 0)
  report(start + .128 + rand() * .018, .242 * size, -pan * .73, 1)
  report(start + .216 + rand() * .058, .168 * size, pan * .91, .937)
  // Thin paper casings break into short sprays. Sparks inherit the picture's
  // golden-angle fan and travel outwards from the individual shell position.
  for (let j = 0; j < 109; j++) {
    const a = j * 2.399963, h = -.998 + j / 55
    const u = rand(), startle = start + .014 + sqrt(size) * (.091 + 1.023 * (u ** 1.381))
    const q = sPan(pan + .571 * sqrt(1 - h * h) * cos(a) * u)
    const duration = (.017 + rand() * .069) * size
    const hz = (2600 + rand() * 3904) * (colour === 2 ? 1.22 : 1)
    const spark = band(hz, 1.378), snap = band(hz * .45, 1.64)
    const gain = (.073 + .243 * rand() ** 2) * (1 - .584 * u)
    paint(startle, duration, (t, i, k) => {
      const v = 2 * rand() - 1, p = spark(v) + snap(v)
      const ring = sin(turn * hz * (.721 * t + 2.39 * t * t)) * (.067 + .031 * colour)
      add(i, gain * (p + ring) * smooth(0, .00064, t) * exp(-6.13 * k) * smooth(1, .751, k), q)
    })
    if (j % 7 === colour) chink(startle, 1484 + 2228 * rand(), .027 + .021 * rand(), q, .048 + .046 * rand())
    if (j % 4 === 0) {
      const crack = band(1444 + 1574 * rand(), .878)
      paint(startle + .009 + rand() * .086, .044, (t, i, v) => {
        const pop = crack(rand() * 2 - 1) * .467 + sin(turn * hz * .742 * t) * .059
        add(i, pop * exp(-7.936 * v) * smooth(0, .0009, t) * smooth(1, .629, v) * (.993 - .562 * u), q)
      })
    }
  }
}
function world() {
  flight()
  wish()
  firework(103, .343, 1.133, 0)
  firework(108, -.564, .887, 1)
  firework(119, .621, .937, 2)
  firework(130, -.262, .677, 3)
}

function emit() {
  // Remove near-DC drift before measuring the common stereo gain. Leave
  // headroom for the other players, including the final firework shells.
  let peak = 0
  for (const channel of [left, right]) {
    const dc = low(21)
    for (let i = 0; i < length; i++) {
      const x = channel[i]
      const value = (x - dc(x)) * smooth(0, .005, i / rate) * smooth(8, 7.57, i / rate)
      if (!Number.isFinite(value)) throw new Error('Non-finite signal')
      channel[i] = value
      peak = max(peak, abs(value))
    }
  }
  if (peak <= 0) throw new Error('Silent part')
  const out = Buffer.alloc(length * 4), gain = 32767 * .733 / peak
  for (let i = 0; i < length; i++) {
    out.writeInt16LE(round(gain * left[i]), 4 * i)
    out.writeInt16LE(round(gain * right[i]), 4 * i + 2)
  }
  for (let p = 0; p < out.length;) p += writeSync(1, out, p, out.length - p)
}
switch (process.argv[2]) {
  case 'music':
    fiddle(false)
    break
  case 'note':
    fiddle(true)
    break
  case 'world':
    world()
    break
  default:
    throw new Error('Usage: ./play music|world|note')
}
emit()
