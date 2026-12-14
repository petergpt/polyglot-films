package main

import "math"

// 3. Meltwater has carved a channel under a blue glacier. A tooth of ice
// breaks loose, accelerating under gravity and throwing a ring of spray.
func grotto(v *world) {
	v.far = 102
	v.offset = 8
	v.radius = .964
	v.haze = rgb(0x28bedc)
	v.skyTop = rgb(0x66c8ea)
	v.skyLow = rgb(0xfff8ed)
	v.sunRadius = .01
	v.bearing = V{-.086, .073, 1}
	v.sunlight = rgb(0xdcfdff)
	v.cloud = rgb(0x70bde0)
	v.cloudLit = rgb(0xfff6fe)
	v.stratus = .55
	v.wave = .52
	v.flow = .76
	v.mirror = 1.1
	v.deep = rgb(0x02385a)
	v.shallow = rgb(0x17d0db)
	v.bloom = .113
	v.contrast = 1.09
	v.vignette = .41
	v.exposure = .91
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{-1.21 + 2.21*t, 1.38 - .49*t, .2 + 6.45*t}, .027-.085*t, .605-.06*t, .606+.078*t)
	}
	shape := func(x, z float64) (float64, float64, float64) {
		offset := .78*sin(z*.43) + .46*sin(z*.63+.86)
		w := 5.1 + .85*cos(z*.84) + .31*noise(x*.43, z*.63)
		ch := (x - offset) / w
		wave := .28*rough(x*.69, z*.57) + .11*crag(x*1.83, z*1.6, 4, .45)
		return ch, w, wave
	}
	v.height = func(x, z, dx float64) (float64, float64) {
		if z > 37 {
			far := s(43, 65, z)
			return -4 + far*(10+8*rough(x*.09, z*.11)+5*crag(x*.15, z*.23, 5, .54)), 1
		}
		q, w, r := shape(x, z)
		edge := abs(q) + .076*noise(x*.61, z*.83)
		top := -1.55 + 9.17*s(.58, 1.34, edge)*s(37, 23, z) + r*.8
		if z > 23 {
			top -= .075 * (z - 23)
		}
		return top, .8 * w
	}
	v.roof = func(x, z, dx float64) (float64, float64) {
		q, w, r := shape(x, z)
		arch := .79 + .84*w*sqrt(max(.015, 1-q*q*.72))
		bands := .5 * sin(.27*z+1.8*x+.79*noise(x*.68, z*.42))
		return arch + r*.91 + bands + .42*sin(z*1.47) + s(23, 32, z)*38, 0
	}
	glass := func(p patch, top bool) V {
		X, Y, Z := p.x, p.h, p.z
		if Z > 37 {
			return rgb(0x3e8fb7).mix(rgb(0xf7ffff), clamp(.2+.87*p.n.y+.22*p.sun))
		}
		u := .49*X + .17*Y + .03*Z
		v := .29*Z - .18*Y
		pocket := rough(u+.57*noise(v, .4*u), v+.34*noise(u, .5*v))
		n := p.n
		if top {
			n = n.scale(-1)
		}
		view := V{-X, 1.24 - Y, 3.37 - Z}.unit()
		half := V{-X * .13, -.21, 1}.unit().add(view).unit()
		edge := pow4(1 - clamp(n.dot(view)))
		spec := pow32(safe(n.dot(half)))
		hue := .26 + .28*pocket + .31*n.z + .58*s(11, 31, Z)
		col := rgb(0x061638).mix(rgb(0x0968a3), s(-.58, .63, hue))
		col = col.mix(rgb(0x29ddd9), s(.12, 1.13, hue))
		// Directional scattering bleaches thin sections of the ice.
		transmission := .27 + .11*sin(Z*2.41+X*1.7) + .14*pocket + .44*edge
		if top {
			transmission += .45 * bell((X+1.16+.91*sin(Z*.72))/1.5)
		}
		return col.scale(.69+.52*transmission).plus(V{38, 106, 101}, safe(transmission)).plus(V{185, 230, 255}, spec*.95+.09*edge)
	}
	v.paint = func(p patch) V { return glass(p, false) }
	v.roofPaint = func(p patch) V { return glass(p, true) }
	fissures := bark()
	v.customAir = func(f *film, c V, u, v, d float64) V {
		glow := 1 / (1 + sq(u+.09)*64 + sq(v-.07)*88)
		if d < 1e5 {
			if d < 37 {
				y := f.eye.y
				if f.reflected {
					y = -y
				}
				X, Y, Z := f.eye.x+u*d, y+v*d, f.eye.z+d
				tx, ty := .14*(X+.7*Z), .155*(Y+.16*X)
				a, b := fissures.sample(tx, ty, d*.148/f.focus)
				sheet := Y*.95 + X*.31 + .35*sin(.57*Z) + .13*b + .17*noise(X*.27, Z*.397)
				fault := s(.096, .002, abs(frac(sheet)-.57))
				fine := pow8(clamp(1 - abs(.46*b+.28*a+.44*noise(X+Y, Z))))
				light := .28 + .72*s(.1, 2.1, Y)
				c = c.scale(1+.17*min(2., a)+.09*b).plus(V{68, 168, 160}, light*(.18*fault+.24*fine))
			}
			fog := rgb(0x168ecc).mix(rgb(0xcbfbfe), glow)
			c = c.mix(fog, fogFactor(d*.013))
		}
		return c.plus(V{88, 164, 166}, glow*fogFactor(min(d, 45)*.047))
	}
	const x0, z0 = 1.35, 12.3
	top, _ := v.roof(x0, z0, .01)
	const release = .452
	const shaftRadius = .415
	length := top + .18 - 1.14
	// The visible shard bends slightly along its axis. Intersect that
	// same curve with y=0, first in time for the tip, then in length
	// for each cross section entering the water.
	pose := func(t float64) (V, float64) {
		age := max(0., 6*(t-release))
		root := V{x0 - .05*age, top + .18 - 4.9*age*age, z0}
		return root, .14*s(.342, .45, t) + .29*age
	}
	axis := func(root V, tilt, q float64) V {
		return root.plus(V{sin(tilt), -cos(tilt), 0}, q*length).plus(V{cos(tilt), sin(tilt), 0}, iceBend(q))
	}
	lo, hi := release, release+math.Sqrt((top+.18)/4.9)/6
	submerged := hi
	for k := 0; k < 32; k++ {
		t := (lo + hi) * .5
		root, tilt := pose(t)
		if axis(root, tilt, 1).y > 0 {
			lo = t
		} else {
			hi = t
		}
	}
	crash := hi
	cut := func(seconds float64) (float64, float64) {
		root, tilt := pose(min(submerged, crash+seconds/6))
		a, b := 0., 1.
		for k := 0; k < 20; k++ {
			q := (a + b) * .5
			if axis(root, tilt, q).y > 0 {
				a = q
			} else {
				b = q
			}
		}
		return axis(root, tilt, b).x, shaftRadius * (.019 + .981*math.Pow(1-b, .74)) * .91
	}
	// Each packet of spray remembers its actual launch point. The
	// expanding front follows the mean impulse of the entering shaft.
	const drops = 4800
	var origins [drops]V
	for n := range origins {
		lag := rng(n*6+991) * .39
		center, radius := cut(lag)
		origins[n] = V{center, radius, lag}
	}
	var waveX float64
	camera := v.shot
	v.shot = func(f *film) {
		camera(f)
		dt := clamp(6*(f.t-crash)/.39) * .39
		waveX, _ = cut(.5 * dt)
	}
	v.customWater = func(f *film, c, tint V, X, Z, D, depth float64) V {
		dt := 6 * (f.t - crash)
		if dt <= 0 {
			return c
		}
		dx, dz := X-waveX, Z-z0
		rad := hypot(dx, dz)
		// Preserve the small white cap under the falling shard, then let
		// the open water carry the reflected cave instead of this foam.
		first := c
		if dt < .5 {
			a := rad - dt*2.15
			mask := s(-1.73, -.5, a) * s(.27, .02, a)
			roll := sin(18*a + .13*noise(X*7, Z*6))
			first = c.scale(1+.45*mask*roll).plus(V{113, 185, 202}, mask*(.69*pow8(max(0., roll))+.13))
			if dt < .271 {
				return first
			}
		}
		wake := f.glacierWake(c, tint, X, Z, D, depth, dx, dz, rad, dt)
		if dt < .5 {
			return first.mix(wake, s(.271, .5, dt))
		}
		return wake
	}
	iceEvent := func(f *film) {
		t := f.t
		// Two irregular combs of icicles under the arch.
		for j := 0; j < 138; j++ {
			x := 3.65 * index(j*7+9)
			z := 6. + 17*rng(j*7+10)
			if hypot(x-x0, z-z0) < 1.71 || z < f.eye.z+2.7 {
				continue
			}
			y := f.ceiling.point(x, z)
			if y < 1.7 || y > 6.51 {
				continue
			}
			size := .31 + 1.42*pow4(rng(j*7+11))
			f.crystal(V{x, y + .3, z}, .035+.074*size, size, .043*index(j*7+13), j)
			a := frac(t*4.2 + rng(j*7+14))
			if j%4 == 1 {
				f.puff(V{x, y - size - a*a*4.83, z}, .012, .025, V{356, 388, 445}, .8)
			}
		}
		// The lip breaks, a fracture opens and the shaft comes down.
		root, tilt := pose(t)
		if root.y > 0 {
			f.shard(root, shaftRadius, length, tilt)
			if t < .45 {
				tick := frac(t * 8.2)
				p := axis(root, tilt, 1)
				p.y -= tick * tick * 1.91
				f.puff(p, .031, .055, V{388, 451, 455}, 1.1)
			}
		}
		dt := 6 * (t - crash)
		if dt > 0 {
			for n, source := range origins {
				seed := n*6 + 991
				a := dt - source.z
				if a < 0 {
					continue
				}
				angle := tau * rng(seed+1)
				r := .025 + source.y + (1.25+2.14*rng(seed+2))*a
				h := a*(1.42+4.39*rng(seed+3)) - 4.91*a*a
				if h < 0 {
					continue
				}
				X := source.x + r*cos(angle)
				Z := z0 + r*sin(angle)
				radius := .003 + .021*pow4(rng(seed+4))
				f.puff(V{X, h, Z}, radius, 1.68*radius, V{225, 276, 312}, .29+.67*rng(seed+5))
			}
			foamX, foamRadius := cut(dt)
			for n := 0; n < 354; n++ {
				q := float64(n) * 2.388
				t := rng(n*3 + 14)
				r := (.91+.94*t)*dt + .053*index(n+449)
				center := mix(foamX, waveX, s(.11, .49, dt))
				r += foamRadius * .55 * s(.51, .07, dt)
				size := s(.0, .116, dt)
				f.puff(V{center + r*cos(q), .035 + index(n*3+16)*.076, z0 + r*sin(q)}, .077+.068*size, .039+.022*size, rgb(0xc7fdff), (.13+.11*size)*s(2.53, .47, dt))
			}
		}
	}
	v.after = iceEvent
	v.mirrorObjects = iceEvent
}
func (f *film) crystal(root V, radius, length, tilt float64, seed int) {
	const sides = 16
	count := 9
	slant := V{sin(tilt), -cos(tilt), 0}
	cross := V{cos(tilt), sin(tilt), 0}
	flange := func(q float64, i int) V {
		phi := tau * float64(i) / sides
		r := radius * (.024 + .976*math.Pow(1-q, .77)) * (.87 + .15*noise(q*8, float64(seed)) + .13*index(i%sides+seed))
		r *= 1 + .026*noise(.45*float64(i%sides), q*11.4)
		return root.plus(slant, q*length+pow8(1-q)*.073*index(seed+i%sides)).plus(cross, cos(phi)*r+.14*radius*sin(q*5.9)).plus(V{0, 0, 1}, sin(phi)*r)
	}
	var prev [sides + 1]V
	for i := 0; i <= sides; i++ {
		prev[i] = flange(0, i)
	}
	for j := 1; j <= count; j++ {
		q := float64(j) / float64(count)
		cur := flange(q, 0)
		for i := 0; i < sides; i++ {
			next := flange(q, i+1)
			a, b := prev[i], prev[i+1]
			n := b.sub(a).cross(cur.sub(a)).unit()
			if j == 1 {
				f.tri(a, b, root, rgb(0x7fdaef).gain(45*index(i)))
			}
			eye := f.eye.sub(a).unit()
			edge := pow4(1 - abs(n.dot(eye)))
			refl := n.scale(2 * n.dot(eye)).sub(eye)
			shot := .34 + .41*refl.y + .25*refl.x + .37*n.x + .38*index(seed+i*3585)
			shade := rgb(0x08365b).mix(rgb(0x97e4ff), clamp(shot))
			glint := pow8(safe(refl.z)) + .91*edge + .8*pow16(abs(n.x))
			shade = shade.plus(V{212, 245, 245}, glint+.09*q+.11*rng(i+seed+7*j))
			f.tri(a, b, cur, shade)
			f.tri(b, next, cur, shade.gain(4))
			prev[i] = cur
			cur = next
		}
		prev[sides] = cur
	}
}
func iceBend(t float64) float64 { return .055 * sin(5.5*t) }
func (f *film) shard(root V, radius, length, tilt float64) {
	const nr = 100
	const nh = 143
	slant := V{sin(tilt), -cos(tilt), 0}
	cross := V{cos(tilt), sin(tilt), 0}
	var last, ink [nr + 1]V
	for j := 0; j <= nh; j++ {
		t := float64(j) / nh
		var a, b V
		for i := 0; i <= nr; i++ {
			phi := tau * float64(i%nr) / nr
			dx, dz := cos(phi), sin(phi)
			fluting := noise(dx*5, dz*5+t)
			grain := rough(4*dx+9*dz, 8*t)
			rim := .056 * noise(dx*7, dz*3) * pow8(1-t)
			rad := radius * (.019 + .981*math.Pow(1-t, .74)) * (.91 + .08*fluting + .026*grain)
			n := cross.scale(dx).plus(V{0, 0, 1}, dz)
			p := root.plus(slant, t*length+rim).plus(n, rad).plus(cross, iceBend(t))
			normal := n.plus(slant, .12+.21*noise(dx+4*dz, t*13)).plus(cross, .24*fluting+.16*grain).unit()
			eye := f.eye.sub(p).unit()
			edge := pow4(1 - abs(normal.dot(eye)))
			reflection := normal.scale(2 * normal.dot(eye)).sub(eye)
			light := clamp(.47 + .18*grain + .32*fluting + .21*reflection.y + .24*sin(7*dx-4*t))
			frost := s(.29, .01, abs(noise(8*dx+1.3*dz, 9*t-.41*grain)))
			glint := pow8(safe(reflection.z)) + .91*edge + .7*pow16(abs(normal.x)) + .68*pow8(clamp(.9-.7*abs(dx+.62)+.23*grain))
			pigment := rgb(0x042650).mix(rgb(0x39b4db), light).plus(V{152, 203, 222}, .32*frost+.63*glint+.16*t)
			if i > 0 {
				if j > 0 {
					f.triGrad(last[i-1], last[i], a, ink[i-1], ink[i], b)
					f.triGrad(last[i], a, p, ink[i], b, pigment)
				} else {
					f.tri(a, p, root, rgb(0x77cde1).gain(11*index(i)))
				}
				last[i-1] = a
				ink[i-1] = b
			}
			a = p
			b = pigment
		}
		last[nr] = a
		ink[nr] = b
	}
}

// Resolve the reflected ray against the ice cave mirror. Fractional
// sampling prevents the narrow, moving highlights from stepping in pixels.
func (f *film) iceReflection(px, py float64) V {
	px = min(float64(f.w-1), max(0., px))
	py = min(float64(f.h-1), max(f.horizon, py))
	x, y := int(px), int(py)
	x1, y1 := min(x+1, f.w-1), min(y+1, f.h-1)
	u, v := px-float64(x), py-float64(y)
	top := f.reflect[y*f.w+x].mix(f.reflect[y*f.w+x1], u)
	bottom := f.reflect[y1*f.w+x].mix(f.reflect[y1*f.w+x1], u)
	return top.mix(bottom, v)
}

func (f *film) glacierWake(c, tint V, X, Z, D, depth, dx, dz, r, dt float64) V {
	// A spreading gravity-wave packet. Shorter waves lag behind the
	// front, with cross ripples scrambling the phase and local slope.
	offset := r - dt*2.1
	if r < .018 || offset > .58 || offset < -2.79 || dt > 2.72 {
		return c
	}
	u, v := (X-f.eye.x)/D, f.eye.y/D
	coarse, chop := f.ripples.read(.116*X+.018*dt, .139*Z-.041*dt)
	a, b := f.ripples.read(.279*X-.054*dt, .493*Z+.064*dt)
	q := offset + .077*coarse + .039*chop + .017*a
	packet := s(-2.44, -.68, q) * s(.43, .024, q) * s(.0, .52, r)
	settle := s(2.72, 1.38, dt)
	footprint := s(.44, 2.58, f.focus*v*.46/D)
	coverage := packet * settle * footprint * s(.021, .42, depth)
	if coverage < .002 {
		return c
	}
	dx /= r
	dz /= r
	phase := q*(10.74-2.21*q) + .77*dt
	amplitude := .087 * packet * settle * footprint * (.91 + .31*chop + .16*b) / sqrt(.61+.67*r)
	// Differentiate along and across the front. The small transverse
	// component divides a sunlit crest into separate glints.
	cross := amplitude * (.31*a + .17*b + .29*chop)
	xSlope, zSlope := -dz*cross+.0061*coarse, dx*cross+.0083*chop
	px, py := .5*float64(f.w)+f.focus*(u-f.pan)-.5, f.horizon+v*f.focus-.5
	travel := .62 + .19*s(.024, .269, v)
	// Three shutter samples keep sharp mountain edges from flickering
	// where the slope turns fastest. Hold the surrounding cave fixed.
	shutter := .009 * (2.1*(10.74-4.42*q) - .77)
	var lit V
	for j := -1; j <= 1; j++ {
		phi := phase + float64(j)*shutter
		wave := sin(phi) + .36*sin(1.73*phi+1.93*coarse+1.23*dt) + .24*sin(1.89*phi+2.49*a-1.32*dt)
		radial := amplitude * wave
		hx := dx*radial + xSlope
		hz := dz*radial + zSlope
		// Reflect the incoming camera ray (u,-v,1) about (-hx,1,-hz).
		normal2 := 1 + hx*hx + hz*hz
		incidence := v + u*hx + hz
		k := 2 * incidence / normal2
		z := 1 - k*hz
		ru, rv := (u-k*hx)/z, (k-v)/z
		ix := px + f.focus*(ru-u)*travel
		iy := py + f.focus*(rv-v)*travel
		reflected := f.iceReflection(ix, iy)
		cosine := clamp(incidence / sqrt(normal2*(1+u*u+v*v)))
		fresnel := clamp(f.mirror * (.1 + .88*pow4(1-cosine)))
		sample := tint.mix(reflected, fresnel)
		sun := 1 / (1 + sq((ru-f.sun.x)/.026) + sq((rv-f.sun.y)/.017))
		sample = sample.plus(f.sunlight, sun*(.54+1.92*sun))
		weight := .25
		if j == 0 {
			weight = .5
		}
		lit = lit.plus(sample, weight)
	}
	return c.mix(lit, s(.0, .76, coverage))
}
