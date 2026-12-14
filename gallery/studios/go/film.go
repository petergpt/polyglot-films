package main

import (
	"fmt"
	"math"
	"os"
	"time"
)

// Each location defines a distinct camera path, atmospheric optics,
// sculpted landforms and the objects that cross the terrain.
type world struct {
	far, offset, radius                             float64
	bearing                                         V
	skyTop, skyLow, haze, sunlight, cloud, cloudLit V
	air, sunRadius, stratus, wind                   float64
	water                                           bool
	wave, flow                                      float64
	deep, shallow                                   V
	mirror, waterline                               float64
	exposure, contrast, vignette, bloom             float64
	height                                          terrainFn
	paint                                           shaderFn
	roof                                            terrainFn
	roofPaint                                       shaderFn
	direct                                          func(*film)
	shot                                            func(*film)
	mirrorObjects                                   func(*film)
	before                                          func(*film)
	after                                           func(*film)
	customSky                                       func(*film, float64, float64) V
	customAir                                       func(*film, V, float64, float64, float64) V
	customWater                                     func(*film, V, V, float64, float64, float64, float64) V
}
type film struct {
	world
	w, h, id            int
	t                   float64
	eye                 V
	pan, horizon, focus float64
	sun                 V
	land, ceiling       *land
	img, reflect        []V
	dep, rdep           []float32
	print               []byte
	edges               []edge
	clouds, ripples     atlas
	small, blur         []V
	sw, sh              int
	reflected           bool
	state               any
}

func newWorld() world {
	return world{
		far: 585, offset: 24, radius: .92,
		bearing: V{.19, .135, 1},
		skyTop:  rgb(0x377899), skyLow: rgb(0xffe8c8), haze: rgb(0x88b9be), sunlight: rgb(0xffc684), cloud: rgb(0x9babb8), cloudLit: rgb(0xffebcc),
		air: .006, sunRadius: .017, stratus: .48, wind: .047,
		water: true, wave: 1, flow: 1, deep: rgb(0x0d4554), shallow: rgb(0x42a797), mirror: .93, waterline: 1,
		exposure: 1, contrast: 1.04, vignette: .22, bloom: .17,
	}
}
func begin(id, w, h int) *film {
	v := newWorld()
	switch id {
	case 1:
		karst(&v)
	case 2:
		dune(&v)
	case 3:
		grotto(&v)
	case 4:
		reef(&v)
	case 5:
		summitLight(&v)
	case 6:
		monastery(&v)
	case 7:
		capeLight(&v)
	case 8:
		spring(&v)
	case 9:
		canyon(&v)
	case 10:
		autumn(&v)
	case 11:
		slot(&v)
	case 12:
		polar(&v)
	case 13:
		basalt(&v)
	case 14:
		falls(&v)
	case 15:
		eclipse(&v)
	default:
		panic("unknown location")
	}
	n := w * h
	f := &film{world: v, w: w, h: h, id: id, img: make([]V, n), dep: make([]float32, n), edges: make([]edge, w), print: make([]byte, 3*n)}
	f.sw, f.sh = (w+7)/8, (h+7)/8
	f.small, f.blur = make([]V, f.sw*f.sh), make([]V, f.sw*f.sh)
	if v.water {
		f.reflect = make([]V, n)
		f.rdep = make([]float32, n)
	}
	quality := clampI(int(float64(w)*1.65), 1600, 5000)
	if os.Getenv("WILD_DRAFT") != "" {
		quality = clampI(w*2, 800, 1920)
	}
	if v.height != nil {
		f.land = survey(quality, f.far, f.offset, f.radius, f.bearing, v.height, v.paint)
	}
	if v.roof != nil {
		f.ceiling = survey(quality, f.far, f.offset, f.radius, V{f.bearing.x, -f.bearing.y, f.bearing.z}, v.roof, v.roofPaint)
	}
	f.clouds = texture(1024, func(x, y float64) (float64, float64) {
		return tilefb(x, y, 8, 7, .56), tilefb(x+.31, y-.124, 16, 6, .56)
	})
	if v.water {
		f.ripples = texture(512, func(x, y float64) (float64, float64) {
			return tilefb(x, y, 16, 5, .46), tilefb(x-.27, y+.19, 32, 4, .45)
		})
	}
	return f
}
func (f *film) camera(eye V, pan, horizon, focal float64) {
	f.eye, f.pan, f.horizon, f.focus = eye, pan, horizon*float64(f.h), focal*float64(f.w)
}
func (f *film) render(t float64) {
	f.t = t
	f.sun = f.bearing
	f.shot(f)
	if f.direct != nil {
		f.direct(f)
		f.finish()
		return
	}
	start := time.Now()
	stage := func(label string) {
		if os.Getenv("WILD_PROFILE") != "" {
			fmt.Fprintln(os.Stderr, label, time.Since(start))
			start = time.Now()
		}
	}
	for i := range f.dep {
		f.dep[i] = 1e6
	}
	f.landscape(f.land, false, false)
	if f.ceiling != nil {
		f.landscape(f.ceiling, false, true)
	}
	stage("mesh")
	if f.before != nil {
		f.before(f)
	}
	f.light(false)
	stage("light")
	if f.water {
		for i := range f.rdep {
			f.rdep[i] = 1e6
		}
		f.landscape(f.land, true, false)
		if f.ceiling != nil {
			f.landscape(f.ceiling, true, true)
		}
		stage("mirror")
		if f.mirrorObjects != nil {
			f.img, f.dep, f.reflect, f.rdep = f.reflect, f.rdep, f.img, f.dep
			f.reflected = true
			f.eye.y = -f.eye.y
			f.mirrorObjects(f)
			f.eye.y = -f.eye.y
			f.reflected = false
			f.img, f.dep, f.reflect, f.rdep = f.reflect, f.rdep, f.img, f.dep
		}
		f.reflected = true
		f.light(true)
		f.reflected = false
		stage("reflection air")
		f.surface()
		stage("lake")
	}
	if f.after != nil {
		f.after(f)
	}
	stage("event")
	f.finish()
	stage("print")
}
func (f *film) sky(u, v float64) V {
	if f.customSky != nil {
		return f.customSky(f, u, v)
	}
	t := f.t
	r := sq(u-f.sun.x) + sq(v-f.sun.y)
	up := clamp(max(v, 0.) / sqrt(u*u+v*v+1))
	frac := up / (up + .22)
	hue := f.skyLow.mix(f.skyTop, clamp(frac*1.54))
	sunMask := 1.
	if f.stratus > 0 && v > -.015 {
		k := .22 / (v + .11)
		px, py := u*k*.38+.33-f.wind*t, -k*.54+.435
		c, l := f.clouds.read(px, py)
		lit, _ := f.clouds.read(px+.002-f.sun.x*.01, py+.009)
		amount := c*.61 + l*.165 + f.stratus - .54 - .2*up
		alpha := s(-.16, .37, amount) * s(-.022, .079, v)
		sunlight := .66 + .7*(c-lit) - amount*.91 + .34/(1+9*r)
		col := f.cloud.mix(f.cloudLit, clamp(sunlight))
		hue = hue.mix(col, alpha)
		sunMask = 1 - .69*alpha
	}
	rad := f.sunRadius
	if rad > 0 {
		disc := s(sq(rad+.0008), sq(rad-.0008), r)
		hue = hue.plus(f.sunlight, (.255/(1+r*9)+.46/(1+r*240)+.63/(1+r*1350))*sunMask)
		hue = hue.plus(V{1, .98, .92}, 350*disc*sunMask)
	}
	return hue
}
func fogFactor(x float64) float64 { return 1 - 1/((1+x*.5)*(1+x*.5)) }
func (f *film) airlight(c V, u, v, d float64) V {
	if f.customAir != nil {
		return f.customAir(f, c, u, v, d)
	}
	if d > 1e5 {
		return c
	}
	aura := 1 / (1 + 8*sq(u-f.sun.x) + 14*sq(v-f.sun.y))
	fogColor := f.haze.mix(f.skyLow, .2+.48*aura)
	return c.mix(fogColor, fogFactor(f.air*d)).plus(f.sunlight, .16*aura*fogFactor(d*.012))
}
func (f *film) light(mirror bool) {
	dst, dep := f.img, f.dep
	start := 0
	if mirror {
		dst = f.reflect
		dep = f.rdep
		start = clampI(int(f.horizon-.07*f.focus), 0, f.h)
	}
	for y := start; y < f.h; y++ {
		v := (f.horizon - float64(y) - .5) / f.focus
		if mirror {
			v = -v
		}
		for x := 0; x < f.w; x++ {
			i := y*f.w + x
			u := (float64(x)+.5-.5*float64(f.w))/f.focus + f.pan
			d := float64(dep[i])
			c := dst[i]
			if d > 1e5 {
				c = f.sky(u, v)
			}
			dst[i] = f.airlight(c, u, v, d)
		}
	}
}

// A sloping, moving normal perturbs the geometric mirror pass. The
// camera-to-bed and camera-to-surface ranges control water absorption.
func (f *film) surface() {
	w, h := f.w, f.h
	F := f.focus
	t := f.t * f.flow
	for y := max(0, int(f.horizon)); y < h; y++ {
		v := (float64(y) + .5 - f.horizon) / F
		if v < .0001 {
			continue
		}
		d := f.eye.y / v
		z := f.eye.z + d
		for x := 0; x < w; x++ {
			i := y*w + x
			if d >= float64(f.dep[i]) {
				continue
			}
			u := (float64(x)+.5-.5*float64(w))/F + f.pan
			X := f.eye.x + d*u
			da, db := f.ripples.read(.047*X+.021*t, .207*z+.23*t)
			a, b := f.ripples.read(.023*X-.019*t, .089*z-.105*t)
			nx, nz := f.wave*(.29*da+.17*db+.56*a), f.wave*(.42*db+.38*da+.42*b+.62*a)
			amount := F * clamp(.25+v*6)
			ix := clampI(x+int(.012*amount*nx), 0, w-1)
			iy := clampI(y+int(.022*amount*nz), clampI(int(f.horizon), 0, h-1), h-1)
			c := f.reflect[iy*w+ix]
			waterdepth := max(0., (float64(f.dep[i])-d)*v)
			shallow := 1 / (1 + waterdepth*f.waterline)
			tint := f.deep.mix(f.shallow, .84*shallow)
			tint = tint.mix(f.img[i], shallow*shallow)
			fresnel := .1 + .88*pow4(1-clamp(v+.057*nz))
			gleam := 1 / (1 + sq((u-f.sun.x+.068*nx)/.023) + sq((v-f.sun.y+.072*nz)/.014))
			glitter := max(0., gleam-.1)
			c = tint.mix(c, clamp(fresnel*f.mirror)).plus(f.sunlight, (gleam*.58+glitter*1.94)*s(.0, .004, f.sunRadius))
			if f.customWater != nil {
				c = f.customWater(f, c, tint, X, z, d, waterdepth)
			}
			f.img[i] = c
			f.dep[i] = float32(d)
		}
	}
}

func (f *film) finish() {
	w, h := f.w, f.h
	sw, sh := f.sw, f.sh
	for i := range f.small {
		f.small[i] = V{}
	}
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			c := f.img[y*w+x]
			l := c.light()
			if l > 142 {
				k := (y>>3)*sw + (x >> 3)
				f.small[k] = f.small[k].plus(c, clamp((l-142)/168)/64)
			}
		}
	}
	for pass := 0; pass < 2; pass++ {
		for y := 0; y < sh; y++ {
			for x := 0; x < sw; x++ {
				z := V{}
				for k := -3; k <= 3; k++ {
					z = z.add(f.small[y*sw+clampI(x+k, 0, sw-1)])
				}
				f.blur[y*sw+x] = z.scale(1. / 7)
			}
		}
		for y := 0; y < sh; y++ {
			for x := 0; x < sw; x++ {
				z := V{}
				for k := -3; k <= 3; k++ {
					z = z.add(f.blur[clampI(y+k, 0, sh-1)*sw+x])
				}
				f.small[y*sw+x] = z.scale(1. / 7)
			}
		}
	}
	for y := 0; y < h; y++ {
		py := max(0., float64(y)/8-.4375)
		j := int(py)
		fy := py - float64(j)
		j2 := min(j+1, sh-1)
		yy := (float64(y) + .5 - .5*float64(h)) / float64(h)
		for x := 0; x < w; x++ {
			px := max(0., float64(x)/8-.4375)
			i := int(px)
			fx := px - float64(i)
			i2 := min(i+1, sw-1)
			glow := f.small[j*sw+i].mix(f.small[j*sw+i2], fx).mix(f.small[j2*sw+i].mix(f.small[j2*sw+i2], fx), fy)
			xx := (float64(x) + .5 - .5*float64(w)) / float64(w)
			vig := 1 - f.vignette*(xx*xx*1.55+yy*yy)
			k := y*w + x
			c := f.img[k].plus(glow, f.bloom)
			n := hashpixel(x, y) * 2.65
			c = c.scale(f.contrast * f.exposure * vig).gain(90*(1-f.contrast) + n + .5)
			f.print[3*k] = filmbyte(c.x)
			f.print[3*k+1] = filmbyte(c.y)
			f.print[3*k+2] = filmbyte(c.z)
		}
	}
}
func filmbyte(x float64) byte {
	if x > 221 {
		x = 256 - 35/(1+(x-221)/35)
	}
	return byte(math.Max(0, x))
}
