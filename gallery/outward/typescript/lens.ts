import { earth } from './earth.ts'
import {
  abs,
  blend,
  cos,
  cross,
  eye,
  join,
  lerp,
  max,
  min,
  norm,
  orbit,
  place,
  round,
  sat,
  sin,
  smooth,
  sqrt,
  up,
} from './math.ts'
import type { Col, M, V } from './math.ts'
import { Model } from './mesh.ts'
import type { Mesh } from './mesh.ts'

export type Studio = {
  target?: V
  span?: number
  yaw?: number
  pitch?: number
  distance?: number
  sun?: V
  sky?: Col
  ground?: Col
  ambient?: V
  direct?: V
  bounce?: V
  fill?: number
  directGain?: number
  warmth?: number
  contrast?: number
  vignette?: number
  focus?: number
  slab?: number
  aperture?: number
  softness?: number
  ao?: number
  haze?: number
  hazeStart?: number
  fog?: Col
  glow?: number
  noise?: number
  horizon?: number
}
function view(m: M, p: V): M {
  const o: M = [m[0], m[3], m[6], m[1], m[4], m[7], m[2], m[5], m[8], 0, 0, 0]
  return join(o, place(-p[0], -p[1], -p[2]))
}
function cameraFor(s: V): M {
  const x = norm(cross(up, s)), y = norm(cross(s, x))
  return [...x, ...y, ...s, 0, 0, 0]
}
function ch(x: number) {
  return x > 255 ? 255 : x < 0 ? 0 : x | 0
}
function enc(r: number, g: number, b: number) {
  return (ch(r) << 16) | (ch(g) << 8) | ch(b)
}
function shoulder(x: number) {
  return x > 212 ? 255 - 1849 / (x - 169) : x
}
const infinity = -1e6
const AO_TAPS = 16
const P_SHADOW = 14
const shadow: Array<number> = []
const rings: Array<[number, number]> = []
for (let i = 0; i < P_SHADOW; i++) {
  const a = 2.399963 * i, s = sqrt((i + .4) / P_SHADOW)
  shadow.push(cos(a) * s, sin(a) * s)
}
for (let i = 0; i < 32; i++) {
  const a = 2.399963 * i, r = sqrt((i + .3) / 32)
  rings.push([cos(a) * r, sin(a) * r])
}
export class Lens {
  width: number
  height: number
  W: number
  H: number
  ss: number
  L: number
  basis: M = eye
  camera: M = eye
  light: M = eye
  sunFromCamera: M = eye
  cameraFromSun: M = eye
  pixel = 0
  spixel = 0
  distance = 0
  span = 0
  z: Float32Array
  normal: Int32Array
  paint: Uint32Array
  shadows: Float32Array
  raw: Uint32Array
  depth: Float32Array
  data: Buffer
  field: Float32Array
  temp: Float32Array
  scratch = new Float32Array(1024)
  options: Studio = {}
  palettes: Uint32Array
  dots = new Float32Array(4 * 4 * AO_TAPS * 6)
  blur = new Int32Array(32 * 2 * 41)
  fieldW = 0
  fieldH = 0
  model: Model
  tri = 0
  verts = 0
  Lx = 0
  Ly = 0
  Lz = 0
  Hx = 0
  Hy = 0
  Hz = 0
  ar = 1
  ag = 1
  ab = 1
  dr = 1
  dg = 1
  db = 1
  br = 1
  bg = 1
  bb = 1
  strength = 1
  fill = 1
  radius = 1
  shade = 1
  haze = 0
  hazeStart = 0
  fog = 0
  constructor(w: number, h: number, ss = 2) {
    this.width = w
    this.height = h
    this.ss = ss
    const W = this.W = w * ss, H = this.H = h * ss, L = this.L = round(min(3072, max(800, w * 1.6)))
    this.z = new Float32Array(W * H)
    this.normal = new Int32Array(W * H)
    this.paint = new Uint32Array(W * H)
    this.shadows = new Float32Array(L * L)
    this.raw = new Uint32Array(w * h)
    this.data = Buffer.alloc(w * h * 3)
    this.depth = new Float32Array(w * h)
    this.fieldW = Math.ceil(w / 4)
    this.fieldH = Math.ceil(h / 4)
    this.field = new Float32Array(this.fieldW * this.fieldH * 3)
    this.temp = new Float32Array(this.field.length)
    this.palettes = new Uint32Array(h)
    this.model = new Model((mesh, m, c) => this.draw(mesh, m, c))
    for (let r = 0; r <= 40; r++) {
      for (let i = 0; i < 32; i++) {
        this.blur[r * 64 + i * 2] = round(rings[i][0] * r * .5)
        this.blur[r * 64 + i * 2 + 1] = round(rings[i][1] * r * .5)
      }
    }
  }
  begin(opt: Studio) {
    const target = opt.target ?? [0, 1, 0], dir = norm(opt.sun ?? [-.65, 1, .45])
    this.basis = orbit(opt.yaw ?? .48, opt.pitch ?? .48)
    this.camera = view(this.basis, target)
    this.light = view(cameraFor(dir), target)
    this.sunFromCamera = join(view(cameraFor(dir), [0, 0, 0]), this.basis)
    this.cameraFromSun = view(this.sunFromCamera, [0, 0, 0])
    this.span = opt.span ?? 16
    this.distance = opt.distance ?? this.span * 2.7
    this.pixel = this.span / this.W
    this.spixel = this.span * 1.19 / this.L
    this.options = opt
    this.tri = 0
    this.verts = 0
    this.z.fill(infinity)
    this.shadows.fill(infinity)
    this.field.fill(0)
    const l = this.sunFromCamera
    this.Lx = l[2]
    this.Ly = l[5]
    this.Lz = l[8]
    const H = norm([l[2], l[5], 1 + l[8]])
    this.Hx = H[0]
    this.Hy = H[1]
    this.Hz = H[2]
    const ambient = opt.ambient ?? [.88, .94, 1.12],
      d = opt.direct ?? [1.09, 1, .86],
      b = opt.bounce ?? [1.13, .78, .52]
    this.ar = ambient[0]
    this.ag = ambient[1]
    this.ab = ambient[2]
    this.dr = d[0]
    this.dg = d[1]
    this.db = d[2]
    this.br = b[0]
    this.bg = b[1]
    this.bb = b[2]
    this.strength = opt.directGain ?? 1
    this.fill = opt.fill ?? 1
    this.radius = opt.softness ?? .045
    this.shade = opt.ao ?? 1
    this.haze = opt.haze ?? .13
    this.hazeStart = opt.hazeStart ?? 0
    this.fog = opt.fog ?? opt.sky ?? 0xfce5c8
    for (let i = 0; i < this.height; i++) {
      this.palettes[i] = blend(
        opt.ground ?? 0xffcdb2,
        opt.sky ?? 0xa3d6e2,
        smooth(-.1, opt.horizon ?? 1, i / this.height),
      )
    }
    for (let i = 0; i < 16; i++) {
      for (let j = 0; j < AO_TAPS; j++) {
        const t = (j + .58) / AO_TAPS, a = i * 8.9472 + j * 2.399963
        const r = this.ss * .87 + (t * t) * .53 / this.pixel,
          x = round(cos(a) * r),
          y = round(sin(a) * r),
          k = (i * AO_TAPS + j) * 6
        this.dots[k] = x
        this.dots[k + 1] = y
        this.dots[k + 2] = x + y * this.W
        this.dots[k + 3] = x * this.pixel
        this.dots[k + 4] = y * this.pixel
        this.dots[k + 5] = (x * x + y * y) * this.pixel * this.pixel + 1e-7
      }
    }
    return this.model
  }
  draw(mesh: Mesh, m: M, c: number) {
    const p = mesh.p, idx = mesh.idx
    const a = join(this.camera, m), b = join(this.light, m)
    const n = p.length / 6
    this.verts += n
    this.tri += idx.length / 3
    if (this.scratch.length < 9 * n) this.scratch = new Float32Array(n * 12)
    const q = this.scratch,
      d = this.distance,
      hx = this.W * .5 - .5,
      hy = this.H * .5 - .5,
      hl = this.L * .5 - .5,
      iz = 1 / this.pixel,
      il = 1 / this.spixel
    // Inverse-transpose normals also work on non-uniformly scaled shells.
    const xx = a[4] * a[8] - a[5] * a[7], xy = a[5] * a[6] - a[3] * a[8], xz = a[3] * a[7] - a[4] * a[6]
    const yx = a[7] * a[2] - a[8] * a[1], yy = a[8] * a[0] - a[6] * a[2], yz = a[6] * a[1] - a[7] * a[0]
    const zx = a[1] * a[5] - a[2] * a[4], zy = a[2] * a[3] - a[0] * a[5], zz = a[0] * a[4] - a[1] * a[3]
    for (let j = 0, k = 0; j < p.length; j += 6, k += 9) {
      const x = p[j], y = p[j + 1], z = p[j + 2], nx = p[j + 3], ny = p[j + 4], nz = p[j + 5]
      const cameraZ = x * a[2] + y * a[5] + z * a[8] + a[11]
      const f = d / max(.0001, d - cameraZ)
      q[k] = (x * a[0] + y * a[3] + z * a[6] + a[9]) * iz * f + hx
      q[k + 1] = (x * a[1] + y * a[4] + z * a[7] + a[10]) * iz * f + hy
      q[k + 2] = cameraZ * f
      const u = xx * nx + yx * ny + zx * nz,
        v = xy * nx + yy * ny + zy * nz,
        w = xz * nx + yz * ny + zz * nz,
        inv = 510.9 / sqrt(u * u + v * v + w * w + 1e-30)
      q[k + 3] = u * inv + 511.5
      q[k + 4] = v * inv + 511.5
      q[k + 5] = w * inv + 511.5
      q[k + 6] = (x * b[0] + y * b[3] + z * b[6] + b[9]) * il + hl
      q[k + 7] = (x * b[1] + y * b[4] + z * b[7] + b[10]) * il + hl
      q[k + 8] = x * b[2] + y * b[5] + z * b[8] + b[11]
    }
    this.raster(q, idx, c, false)
    if ((c >>> 24) !== 7 && (c >>> 24) !== 3) this.raster(q, idx, c, true)
  }
  raster(p: Float32Array, idx: Uint32Array, c: number, lit: boolean) {
    const w = lit ? this.L : this.W,
      h = lit ? this.L : this.H,
      zbuf = lit ? this.shadows : this.z,
      nbuf = this.normal,
      colour = this.paint,
      o = lit ? 6 : 0
    for (let i = 0; i < idx.length; i += 3) {
      let a = idx[i] * 9 + o, b = idx[i + 1] * 9 + o, d = idx[i + 2] * 9 + o
      const px = p[a], py = p[a + 1], qx = p[b], qy = p[b + 1], rx = p[d], ry = p[d + 1]
      const area = (qx - px) * (ry - py) - (rx - px) * (qy - py)
      if (area < .00001 || max(px, qx, rx) < 0 || min(px, qx, rx) >= w || max(py, qy, ry) < 0 || min(py, qy, ry) >= h) {
        continue
      }
      let tmp
      if (p[a + 1] > p[b + 1]) {
        tmp = a
        a = b
        b = tmp
      }
      if (p[b + 1] > p[d + 1]) {
        tmp = d
        d = b
        b = tmp
      }
      if (p[a + 1] > p[b + 1]) {
        tmp = a
        a = b
        b = tmp
      }
      const x0 = p[a], y0 = p[a + 1], x1 = p[b], y1 = p[b + 1], x2 = p[d], y2 = p[d + 1]
      const yB = max(0, Math.ceil(y0)), yE = min(h, Math.ceil(y2))
      if (yE <= yB) continue
      const slope = (x2 - x0) / (y2 - y0),
        s0 = y1 === y0 ? 0 : (x1 - x0) / (y1 - y0),
        s1 = y2 === y1 ? 0 : (x2 - x1) / (y2 - y1)
      const inv = 1 / ((x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0))
      const bx = (y2 - y0) * inv, by = (x0 - x2) * inv, cx = (y0 - y1) * inv, cy = (x1 - x0) * inv
      const za = p[a + 2], zb = p[b + 2] - za, zc = p[d + 2] - za, dzdx = zb * bx + zc * cx
      const ax = lit ? 0 : p[a + 3], ay = lit ? 0 : p[a + 4], az = lit ? 0 : p[a + 5]
      const bx0 = lit ? 0 : p[b + 3] - ax, by0 = lit ? 0 : p[b + 4] - ay, bz0 = lit ? 0 : p[b + 5] - az
      const cx0 = lit ? 0 : p[d + 3] - ax, cy0 = lit ? 0 : p[d + 4] - ay, cz0 = lit ? 0 : p[d + 5] - az
      for (let y = yB; y < yE; y++) {
        const yl = y - y0, xf = x0 + slope * yl, xs = y < y1 ? x0 + s0 * yl : x1 + s1 * (y - y1)
        const from = max(0, Math.ceil(min(xf, xs))), to = min(w, Math.ceil(max(xf, xs)))
        if (to <= from) continue
        let f = bx * (from - x0) + by * yl, g = cx * (from - x0) + cy * yl, z = za + zb * f + zc * g
        const end = y * w + to
        if (lit) { for (let j = y * w + from; j < end; j++, z += dzdx) if (z > zbuf[j]) zbuf[j] = z }
        else {for (let j = y * w + from; j < end; j++, z += dzdx, f += bx, g += cx) {
            if (z > zbuf[j]) {
              zbuf[j] = z
              colour[j] = c
              nbuf[j] = ((ax + f * bx0 + g * cx0) << 20) | ((ay + f * by0 + g * cy0) << 10) |
                ((az + f * bz0 + g * cz0) | 0)
            }
          }}
      }
    }
  }
  // Angular horizon estimate in view space. A neighbour behind the tangent
  // plane of the visible surface contributes nothing, including on slopes.
  ambient(x: number, y: number, k: number, z: number, nx: number, ny: number, nz: number, sx: number, sy: number) {
    const table = this.dots, map = this.z, step = this.ss
    const i = (((x / step | 0) & 3) + 4 * ((y / step | 0) & 3)) * AO_TAPS * 6
    const slope = (nz * this.distance - nx * sx - ny * sy) / (this.distance + z)
    let a = 0
    const test = x < .55 / this.pixel || x >= this.W - .55 / this.pixel || y < .55 / this.pixel ||
      y >= this.H - .55 / this.pixel
    for (let j = i; j < i + AO_TAPS * 6; j += 6) {
      if (test && (x + table[j] < 0 || x + table[j] >= this.W || y + table[j + 1] < 0 || y + table[j + 1] >= this.H)) {
        continue
      }
      const dz = map[k + table[j + 2]] - z
      if (abs(dz) > 1.2) continue
      const d = table[j + 3] * nx + table[j + 4] * ny + slope * dz
      if (d < .0007) continue
      const dist = table[j + 5] + dz * dz
      const portion = d / sqrt(dist) - .035
      if (portion > 0) a += min(1, portion) / (1 + dist * 7)
    }
    return max(.26, 1 - this.shade * a * (2.05 / AO_TAPS))
  }
  // Variable-radius sun. Estimate blocker separation at five points, then
  // compare the receiver plane on a spiral disk to keep grazing shadows soft.
  lightAt(x: number, y: number, z: number, nx: number, ny: number, nz: number, nd: number) {
    const l = this.sunFromCamera, w = this.L, r = this.spixel
    const u = (x * l[0] + y * l[3] + z * l[6]) / r + w * .5 - .5, v = (x * l[1] + y * l[4] + z * l[7]) / r + w * .5 - .5
    const p = x * l[2] + y * l[5] + z * l[8], f = (u + .5) | 0, g = (v + .5) | 0
    if (f < 2 || f > w - 3 || g < 2 || g > w - 3) return 1
    const lx = -(nx * l[0] + ny * l[3] + nz * l[6]) / max(.16, nd),
      ly = -(nx * l[1] + ny * l[4] + nz * l[7]) / max(.16, nd)
    const bias = r * (.48 + .53 * (abs(lx) + abs(ly)))
    const m = this.shadows, k = f + g * w
    const intercept = p + bias + r * ((f - u) * lx + (g - v) * ly)
    const gap = m[k] - intercept, d1 = m[k - 2] - intercept + 2 * r * lx, d2 = m[k + 2] - intercept - 2 * r * lx
    const d3 = m[k - w * 2] - intercept + 2 * r * ly, d4 = m[k + w * 2] - intercept - 2 * r * ly
    if (max(gap, d1, d2, d3, d4) < 0) return 1
    const dist = (max(0, gap) + max(0, d1) + max(0, d2) + max(0, d3) + max(0, d4)) * .2
    const rad = min(13, 1.75 + dist * this.radius / r)
    if (min(gap, d1, d2, d3, d4) > r * rad * 1.4 && rad < 4) return 0
    const radius = min(rad, f - 1, g - 1, w - f - 2, w - g - 2)
    let dark = 0
    for (let i = 0; i < P_SHADOW * 2; i += 2) {
      const a = ((u + .5 + radius * shadow[i]) | 0) - f, b = ((v + .5 + radius * shadow[i + 1]) | 0) - g
      if (m[k + a + w * b] > intercept + r * (a * lx + b * ly)) dark++
    }
    return 1 - dark / P_SHADOW
  }
  shadeAt(ix: number, iy: number, k: number, bg: number) {
    const z = this.z[k]
    if (z < -1e4) return bg
    const c = this.paint[k], material = c >>> 24
    if (material === 7) return c & 0xffffff
    if (material === 3) return c | 0xff000000
    const normal = this.normal[k]
    const ax = (normal >>> 20) - 511, ay = (normal >> 10 & 1023) - 511, az = (normal & 1023) - 511
    const norm = 1 / sqrt(ax * ax + ay * ay + az * az + .00001), nx = ax * norm, ny = ay * norm, nz = az * norm
    if (material === 9) return earth(nx, ny, nz, c & 255)
    const sx = (ix + .5 - this.W * .5) * this.pixel, sy = (iy + .5 - this.H * .5) * this.pixel
    const d = this.distance / (this.distance + z)
    const x = sx * d, y = sy * d, q = z * d
    const nd = nx * this.Lx + ny * this.Ly + nz * this.Lz
    const ao = this.ambient(ix, iy, k, z, nx, ny, nz, sx, sy)
    const lum = nd > .001 ? this.lightAt(x, y, q, nx, ny, nz, nd) : 0
    const elevation = ny * this.basis[4] + nz * this.basis[7]
    const facing = max(
      0,
      min(1, (nz * this.distance - nx * sx - ny * sy) / sqrt(this.distance * this.distance + sx * sx + sy * sy)),
    )
    const fres = 1 - facing, fr3 = fres * fres * fres
    const reflectedY = 2 * facing * elevation - (this.basis[7] * this.distance - sy * this.basis[4]) / this.distance
    const nl = max(0, nd)
    let sky = .524 + elevation * .136 + .078 * max(0, nx)
    let ground = .055 + .134 * max(0, -elevation)
    let sun = (nl * .577 + (nl > 0 ? .088 : 0)) * lum
    let nh = max(0, nx * this.Hx + ny * this.Hy + nz * this.Hz)
    nh *= nh
    nh *= nh
    nh *= nh
    nh *= nh
    let gloss = nh * nh * .135 * lum
    let rim = fr3 * (.06 + max(0, elevation) * .13) + .025 * max(0, reflectedY)
    let tint = 0, shine = 0
    if (material === 1) {
      gloss = (.55 * nh * nh * nh * nh * nh + .055 * nh) * lum
      rim += .17 * fr3 + .135 * sat((reflectedY - .72) * 5)
      shine = .11 * sat(1 - abs(reflectedY - .58) * 18)
    } else if (material === 2) {
      const strip = 1 - abs(reflectedY - .53) * 9
      shine = .24 * sat(strip) + .08 * fr3
      tint = .26 * sat(strip + .8) + .10
      gloss = (.95 * nh * nh * nh * nh + .28 * nh) * lum
      sky = .21 + .66 * sat((reflectedY + .10) * 2.9)
      ground = .39 * sat(-reflectedY * 2.5)
      sun = nl * .37 * lum
      rim += .22 * fr3
    } else if (material === 4 || material === 6) {
      gloss = nh * nh * nh * lum
      rim += .24 * fr3 + .105 * sat((reflectedY + .16) * 6)
      shine = .11 * sat(1 - abs(reflectedY - .55) * 5)
      sky += .14
      if (material === 6) {
        shine *= .55
        rim *= .7
        sky -= .245
        sun = nl * .36 * lum
      }
    } else if (material === 5) {
      rim = fr3 * .14
      gloss = 0
      sun *= .94
      sky += .05
    } else if (material === 8) {
      gloss *= .3
      rim *= .2
      ground *= .36
    }
    const a = sky * ao * this.fill, b = ground * ao * this.fill, s = sun * (.53 + .47 * ao) * this.strength
    const high = (gloss * ao * this.strength) * 255
    const reflection = (rim + shine) * ao * 255 * this.fill
    const r = (c >> 16 & 255) * (a * this.ar + b * this.br + s * this.dr + tint * ao) + high * this.dr +
      reflection * (this.ar * .83 + .17)
    const g = (c >> 8 & 255) * (a * this.ag + b * this.bg + s * this.dg + tint * ao) + high * this.dg +
      reflection * (this.ag * .83 + .17)
    const bl = (c & 255) * (a * this.ab + b * this.bb + s * this.db + tint * ao) + high * this.db +
      reflection * (this.ab * .83 + .17)
    const fog = min(.94, max(0, (this.hazeStart - q) * this.haze * 9 / this.span))
    return enc(
      lerp(shoulder(r), this.fog >> 16 & 255, fog),
      lerp(shoulder(g), this.fog >> 8 & 255, fog),
      lerp(shoulder(bl), this.fog & 255, fog),
    ) | (min(180, max(0, high - 100)) << 24)
  }
  resolve() {
    const { width: w, height: h, ss, W, z, paint, raw, depth, field, fieldW } = this
    for (let y = 0; y < h; y++) {
      const bg = this.palettes[y]
      for (let x = 0; x < w; x++) {
        const i = y * w + x, k = y * ss * W + x * ss
        let c: number, nearest = z[k]
        if (ss === 1) c = this.shadeAt(x, y, k, bg)
        else if (
          paint[k] === paint[k + 1] && paint[k] === paint[k + W] && paint[k] === paint[k + W + 1] &&
          max(z[k], z[k + 1], z[k + W], z[k + W + 1]) - min(z[k], z[k + 1], z[k + W], z[k + W + 1]) < this.pixel * 8
        ) {
          c = this.shadeAt(x * ss, y * ss, k, bg)
        } else {
          const a = this.shadeAt(x * 2, y * 2, k, bg), b = this.shadeAt(x * 2 + 1, y * 2, k + 1, bg)
          const d = this.shadeAt(x * 2, y * 2 + 1, k + W, bg), e = this.shadeAt(x * 2 + 1, y * 2 + 1, k + W + 1, bg)
          const lo = ((a & 0xff00ff) + (b & 0xff00ff) + (d & 0xff00ff) + (e & 0xff00ff) + 0x20002) >>> 2
          const hi =
            (((a >>> 8) & 0xff00ff) + ((b >>> 8) & 0xff00ff) + ((d >>> 8) & 0xff00ff) + ((e >>> 8) & 0xff00ff) +
              0x20002) >>>
            2
          c = (lo & 0xff00ff) | ((hi & 0xff00ff) << 8)
          nearest = max(nearest, z[k + 1], z[k + W], z[k + W + 1])
        }
        raw[i] = c
        depth[i] = nearest < -1e4 ? -100 : nearest * this.distance / (this.distance + nearest)
        // Keep the far planet in its own focal plane. A clear sample has no material.
        if (z[k] > -1e4 && paint[k] >>> 24 === 9) depth[i] = -.801
        const glow = c >>> 24
        if (glow) {
          const j = 3 * ((y >> 2) * fieldW + (x >> 2)), f = glow / 4080
          field[j] += (c >> 16 & 255) * f
          field[j + 1] += (c >> 8 & 255) * f
          field[j + 2] += (c & 255) * f
        }
      }
    }
  }
  spread() {
    const w = this.fieldW,
      h = this.fieldH,
      field = this.field,
      tmp = this.temp,
      r = max(1, round(this.width / 490)),
      f = 1 / (2 * r + 1)
    for (let pass = 0; pass < 3; pass++) {
      for (let y = 0; y < h; y++) {
        for (let a = 0; a < 3; a++) {
          const p = (y * w) * 3 + a
          let v = 0
          for (let x = -r; x <= r; x++) v += field[p + max(0, x) * 3]
          for (let x = 0; x < w; x++) {
            tmp[p + x * 3] = v * f
            v += field[p + min(w - 1, x + r + 1) * 3] - field[p + max(0, x - r) * 3]
          }
        }
      }
      for (let x = 0; x < w * 3; x++) {
        let v = 0
        for (let y = -r; y <= r; y++) v += tmp[x + max(0, y) * 3 * w]
        for (let y = 0; y < h; y++) {
          field[x + y * 3 * w] = v * f
          v += tmp[x + min(h - 1, y + r + 1) * 3 * w] - tmp[x + max(0, y - r) * 3 * w]
        }
      }
    }
  }
  print() {
    const { width: w, height: h, depth, raw, data, field, fieldW, blur } = this
    const opts = this.options, glare = opts.glow ?? 1.14, focus = opts.focus ?? 0, slab = opts.slab ?? .56
    const aperture = (opts.aperture ?? 1.61) * w / 1920 * 16 / this.span
    const vignette = opts.vignette ?? .16,
      contrast = opts.contrast ?? 1.055,
      noise = opts.noise ?? 2.65,
      warmth = opts.warmth ?? 0
    let state = 9781521
    for (let y = 0; y < h; y++) {
      const fy = y * 2 / h - 1, row = 3 * w * (h - 1 - y)
      for (let x = 0; x < w; x++) {
        const j = x + w * y, z = depth[j], col = raw[j]
        const blurSize = min(40, round(2 * max(0, abs(z - focus) - slab) * aperture), max(2, round(w / 75)))
        let r = col >> 16 & 255, g = col >> 8 & 255, b = col & 255
        if (blurSize > 1) {
          const offset = blurSize * 64
          let weight = 1
          const pattern = blurSize > 6 ? 2 : blurSize > 3 ? 4 : 8
          for (let i = 0; i < 64; i += pattern) {
            const u = x + blur[offset + i], v = y + blur[offset + i + 1]
            if (u < 0 || u >= w || v < 0 || v >= h) continue
            const n = u + v * w
            if (depth[n] > z + .32 && abs(depth[n] - focus) < abs(z - focus) * .75) continue
            const a = raw[n]
            r += a >> 16 & 255
            g += a >> 8 & 255
            b += a & 255
            weight++
          }
          r /= weight
          g /= weight
          b /= weight
        }
        // Bilinear sampling keeps large pin lights smooth across tile edges.
        const mx = min(fieldW - 1.001, max(0, (x - 1.5) * .25)), my = min(this.fieldH - 1.001, max(0, (y - 1.5) * .25))
        const ix = mx | 0, iy = my | 0, tx = mx - ix, ty = my - iy, lo = (ix + iy * fieldW) * 3, hi = lo + 3 * fieldW
        const ll = glare * (1 - tx) * (1 - ty),
          lr = glare * tx * (1 - ty),
          hl = glare * (1 - tx) * ty,
          hr = glare * tx * ty
        r += field[lo] * ll + field[lo + 3] * lr + field[hi] * hl + field[hi + 3] * hr
        g += field[lo + 1] * ll + field[lo + 4] * lr + field[hi + 1] * hl + field[hi + 4] * hr
        b += field[lo + 2] * ll + field[lo + 5] * lr + field[hi + 2] * hl + field[hi + 5] * hr
        const fx = x * 2 / w - 1, p = fx * fx + .68 * fy * fy, k = (1 - vignette * p * p * .43) * contrast
        state = (Math.imul(state, 1664525) + 1013904223) | 0
        const black = (1 - contrast) * 105 + ((state >>> 0) * 2.3283064365386963e-10 - .5) * noise
        const i = row + 3 * x
        data[i] = ch(r * k * (1 + warmth) + black + .5)
        data[i + 1] = ch(g * k + black + .5)
        data[i + 2] = ch(b * k * (1 - warmth) + black + .5)
      }
    }
  }
  finish() {
    const a = performance.now()
    this.resolve()
    const b = performance.now()
    this.spread()
    this.print()
    const c = performance.now()
    if (process.env.PROFILE) {
      console.error(
        (this.tri / 1000).toFixed(0) + 'k triangles, shade ' + (b - a).toFixed(1) + ' ms, post ' + (c - b).toFixed(1) +
          ' ms',
      )
    }
    return this.data
  }
}
