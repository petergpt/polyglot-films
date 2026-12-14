package main

import "math"

// 7. A steel-blue crossing. The lantern turns across torn cloud while the
// camera rides the swell and breaking water obscures the foot of the tower.
func capeLight(v *world) {
	v.water = false
	v.bearing = V{.34, .245, 1}
	v.sunRadius = .019
	v.skyTop = rgb(0x05112e)
	v.skyLow = rgb(0x4c8ead)
	v.haze = rgb(0x507486)
	v.sunlight = rgb(0x88d4ed)
	v.cloud = rgb(0x101c31)
	v.cloudLit = rgb(0x5a8bad)
	v.wind = -.182
	v.stratus = .87
	v.exposure = 1.02
	v.bloom = .231
	v.vignette = .33
	v.far = 285
	v.radius = 1.14
	v.offset = 22
	lamp := V{-8.7, 17.41, 51.5}
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{4.7 - 9.42*t, 3.18 + .48*sin(10.3*t+.7), .12 + 6.47*t}, -.037+.02*t, .55+.056*t+.012*cos(t*9.4), .665+.023*t)
	}
	v.height = func(x, z, dx float64) (float64, float64) {
		ridge := .63*crag(x*.263, z*.206, 5, .49) + .39*noise(x*.16, z*.17)
		h := -7.
		d := hypot((x+8.7)*.69, z-51.5)
		h = max(h, min(5.76+.19*ridge, 11.3-1.01*d+2.43*ridge))
		d = hypot(x+1, z-46)
		h = max(h, min(3.8+ridge, 5.42-d*.73+1.51*ridge))
		h = max(h, 3.-hypot(.72*(x+19), z-43)*.61+1.35*ridge)
		h = max(h, 2.65-hypot(x-13, .67*(z-24))*.66+1.6*ridge)
		if z > 70 {
			edge := abs(x-31+3.17*sin(z*.38))*.73 + abs(z-118)
			h = max(h, 13.-1.2*edge+2.38*ridge)
			h = max(h, 17.-hypot(.59*(x-59), z-156)*.73+2.43*ridge)
			h = max(h, 24.-hypot(.32*(x+95), z-118)*.91+2.46*ridge)
		}
		return h, ridge
	}
	v.paint = func(p patch) V {
		shade := clamp(.09 + .59*safe(p.n.y) + .24*p.mat + .18*p.curve)
		return rgb(0x020614).mix(rgb(0x354959), shade).plus(V{72, 103, 108}, p.sun*p.shadow*shade)
	}
	stone := bark()
	v.before = func(f *film) {
		for j := 0; j < f.h; j++ {
			Y := (f.horizon - float64(j) - .5) / f.focus
			for i := 0; i < f.w; i++ {
				k := j*f.w + i
				d := float64(f.dep[k])
				if d > 238 || f.eye.y+d*Y < -1.4 {
					continue
				}
				x := f.eye.x + d*(f.pan+(float64(i)+.5-float64(f.w)*.5)/f.focus)
				a, b := stone.sample(.11*(x+.61*d), .18*(f.eye.y+Y*d-.21*d), d*.13/f.focus)
				f.img[k] = f.img[k].scale(max(.11, .75+.44*a+.32*b))
			}
		}
		f.ocean(lamp)
		p := V{lamp.x, 5.36, lamp.z}
		red, white, trim := rgb(0x9b2522), rgb(0xc6c7ba), rgb(0x161923)
		f.taper(p, 2.19, 1.94, 1.16, 38, rgb(0x41424a))
		for i := 0; i < 4; i++ {
			c := white
			if i%2 == 1 {
				c = red
			}
			r := 1.87 - .157*float64(i)
			f.taper(p.add(V{0, 1.16 + float64(i)*2.25, 0}), r, r-.157, 2.25, 52, c)
			f.box(p.add(V{-.31, 1.58 + float64(i)*2.2, -r + .02}), .4, .89, .17, trim)
			f.box(p.add(V{-.31, 1.66 + float64(i)*2.2, -r - .02}), .241, .68, .08, V{315, 195, 82})
		}
		f.taper(p.add(V{0, 10.13, 0}), 1.24, 1.96, .42, 32, white)
		f.taper(p.add(V{0, 10.56, 0}), 2.04, 2.04, .15, 32, trim)
		f.taper(p.add(V{0, 10.69, 0}), 1.28, 1.17, .68, 32, rgb(0xafb0ac))
		f.taper(p.add(V{0, 11.34, 0}), 1.11, 1.11, 1.46, 24, V{361, 214, 97})
		for i := 0; i < 28; i++ {
			a := tau * float64(i) / 28
			d := V{cos(a), 0, sin(a)}
			q := p.plus(d, 1.93).add(V{0, 10.69, 0})
			f.stem(q, q.add(V{0, .95, 0}), .027, .023, trim)
			other := p.add(V{1.93 * cos(a+tau/28), 11.64, 1.93 * sin(a+tau/28)})
			f.stem(q.add(V{0, .95, 0}), other, .037, .037, trim)
			if i%2 == 0 {
				k := p.plus(d, 1.13).add(V{0, 11.28, 0})
				f.stem(k, k.add(V{0, 1.61, 0}), .067, .067, trim)
			}
		}
		f.taper(p.add(V{0, 12.75, 0}), 1.53, .24, 1.24, 25, red)
		f.taper(p.add(V{0, 13.92, 0}), .19, .035, 1.07, 9, trim)
		// Keeper's cottage, lantern windows, truss and walkway.
		q := V{-5.24, 5.46, 49.6}
		f.box(q, 3.81, 2.21, 3.14, rgb(0x7b8383))
		f.box(q.add(V{-.92, .46, -.02}), .69, 1.02, .18, V{286, 168, 79})
		f.box(q.add(V{.61, .46, -.02}), .69, 1.02, .18, V{286, 168, 79})
		roof := q.add(V{0, 2.21, -.33})
		f.quad(roof.add(V{-2.26, 0, 0}), roof.add(V{2.26, 0, 0}), roof.add(V{2.26, 1.46, 1.91}), roof.add(V{-2.26, 1.46, 1.91}), rgb(0x581619))
		f.box(q.add(V{1.26, 2.08, 1.27}), .53, 2.12, .48, trim)
		f.box(q.add(V{1.26, 4.1, 1.21}), .69, .11, .64, trim)
		f.box(q.add(V{0, 2.11, -.31}), 4.5, .15, .45, trim)
		for _, x := range []float64{-.92, .61} {
			f.box(q.add(V{x, .93, -.051}), .79, .077, .14, trim)
			f.box(q.add(V{x, .38, -.09}), .89, .12, .16, trim)
			f.box(q.add(V{x, .44, -.055}), .067, 1.09, .11, trim)
			for _, l := range []float64{-.39, .39} {
				f.box(q.add(V{x + l, .42, -.045}), .125, 1.19, .13, trim)
			}
		}
		for i := 0; i <= 18; i++ {
			foot := p.add(V{-4 + .61*float64(i), -.47, -4.51})
			f.stem(foot, foot.add(V{0, 1.57, 0}), .043, .043, trim)
			if i < 18 {
				f.stem(foot.add(V{0, 1.49, 0}), foot.add(V{.61, 1.49, 0}), .052, .052, trim)
			}
		}
		for y := 0; y < f.h; y++ {
			for x := 0; x < f.w; x++ {
				id := y*f.w + x
				z := float64(f.dep[id]) + f.eye.z
				if z < 47.28 || z > 53.7 || f.img[id].x > 232 {
					continue
				}
				Y := f.eye.y + (z-f.eye.z)*(f.horizon-float64(y))/f.focus
				if Y < 5.55 {
					continue
				}
				X := f.eye.x + (z-f.eye.z)*(f.pan+(float64(x)-.5*float64(f.w))/f.focus)
				joint := s(.38, .06, abs(frac(Y*3.16)-.5))
				f.img[id] = f.img[id].scale(.86 + .135*rough(X*1.35, Y*1.71) - .13*joint)
			}
		}
	}
	v.customAir = func(f *film, c V, u, v, d float64) V {
		if d < 1e5 {
			c = c.mix(f.haze, fogFactor(.0037*d+.013*safe(d-59.)))
			if d > 31 {
				mask := s(34., 126., d) * bell((v+.021)/.116)
				c = c.mix(rgb(0x5994a9), .53*mask)
			}
		}
		if d < 90 && f.eye.y+d*v < 1.65 {
			X := f.eye.x + d*u
			Z := f.eye.z + d
			q, b := f.clouds.read(X*.16+f.t*.15, Z*.19+f.t*.61)
			foam := s(.05, .69, f.eye.y+d*v+.15*b) * s(-.18, .76, q+b*.23)
			c = c.scale(.88+.16*q+.14*b).mix(rgb(0xa9cbd9), .71*foam)
		}
		// Closest points of a camera ray and the rotating beam axis.
		q := V{u, v, 1}
		A := lamp.sub(f.eye)
		a := 3.27 * (f.t - .57)
		B := V{sin(a), -.067, -cos(a)}.unit()
		k, m := q.dot(B), A.dot(B)
		t := (q.dot(A) - k*m) / max(.0001, q.dot(q)-k*k)
		s0 := k*t - m
		if s0 > 0 && t > .19 && t < d+1 {
			miss := q.scale(t).sub(A.plus(B, s0))
			width := .63 + .077*s0
			intensity := s(1.33, .021, miss.dot(miss)/(width*width)) / (1 + s0*.033)
			vapor := .69 + .16*rough(u*17-4.5*f.t, v*26)
			c = c.plus(V{289, 174, 69}, intensity*vapor)
		}
		halo := bell(hypot(u-A.x/A.z, v-A.y/A.z) * 14.1)
		return c.plus(V{309, 169, 59}, halo*.62)
	}
	v.after = func(f *film) {
		// Origins follow the exposed edges of the three rocks. The
		// foreground breaker hits their left-facing shoulder first.
		f.capeBreaker(0, V{-8.7, 0, 51.5}, V{-.61, 0, -.79}, .94)
		f.capeBreaker(1, V{-1, 0, 46}, V{-.08, 0, -1}, .89)
		f.capeBreaker(2, V{13, 0, 24}, V{-.97, 0, -.24}, 1)
	}
}

func (f *film) capeBreaker(rock int, centre, front V, energy float64) {
	const period = 6. / 1.48
	time := 6*f.t + .32*float64(rock)*period
	cycle := math.Floor(time / period)
	elapsed := time - cycle*period
	if elapsed > 3.51 {
		return
	}
	// Each cleft throws a different tongue of water. The wave runs
	// along the rock, throwing up a high jet and smaller fans to either side.
	type tongue struct {
		across, delay, rise, side, out, width float64
		drops                                 int
	}
	crests := [...]tongue{

		{-2.18, .018, 4.32, -2.8, -1.51, .44, 1210},
		{-1.46, .074, 7.36, -3.07, -1.45, .49, 2411},
		{-.78, .099, 8.12, -2.1, .81, .31, 2543},
		{-.28, .14, 9.54, -.58, 3.24, .22, 3591},
		{.12, .22, 8.25, .16, 1.57, .25, 2321},
		{.64, .251, 6.93, 1.25, 4.48, .27, 2627},
		{1.28, .317, 5.11, 1.88, 2.81, .41, 1760},
		{1.97, .36, 3.89, 2.25, 3.33, .39, 1238},
		{.41, .454, 4.59, .29, 1.69, .49, 2096},
		{-1.21, .188, 5.18, -2.65, -.62, .29, 1863},
		{-.43, .323, 7.32, -1.09, 2.84, .25, 1232},
		{-.16, .391, 5.36, -.12, .88, .52, 1208},
	}
	across := V{front.z, 0, -front.x}
	for n, p := range crests {
		k := n*51929 + rock*4613 + int(cycle)*574929
		age := elapsed - p.delay - .035*index(k+1)
		if age < 0 || age > 2.91 {
			continue
		}
		axis := centre.plus(across, p.across+.13*index(k+2))
		// Find the outer contact with the swell by marching inwards from
		// open sea. Avoid emitting inside the rock or across empty water.
		level := .34 + .21*index(k+3)
		root := axis
		for j := 0; j < 156; j++ {
			q := axis.plus(front, 15.5-.1*float64(j))
			if f.land.point(q.x, q.z) > level {
				root = q.plus(front, .17)
				break
			}
		}
		root.y = level
		peak := p.rise * energy * (1 + .063*index(k+4))
		for i := 0; i < p.drops; i++ {
			key := k + i*23
			// Narrow coherent filaments share a nozzle, speed and release
			// time. The fine fringe carries farther on the wind.
			group := k + 502*99 + (i%25)*79
			lag := .053 + .117*index(group) + .094*index(key+1)
			t := age - max(.0, lag+.16*sq(index(key+2)))
			if t <= 0 {
				continue
			}
			foam := i%6 == 0
			haze := i%11 == 0
			size := rng(key + 3)
			speed := peak * (.88 + .187*index(group+1) + .079*index(key+4) + .08*index(key+5) - .19*sq(lag*4))
			if foam {
				speed *= .84
			}
			if haze {
				speed *= .94
			}
			// The spray is ballistic. More exposed drops lose upward
			// momentum sooner and approach the wind speed more quickly.
			drag := .16 + .91*(1-size)
			if haze {
				drag += 1.34
			}
			y := level + t*(speed-(4.905+.49*drag)*t)
			if y < -.14 {
				continue
			}
			along := p.side + .71*index(group+2) + .58*index(key+6)
			normal := p.out + 1.02*index(group+3) + .41*index(key+7)
			inertia := t / (1 + .418*drag*t)
			at := root.plus(across, inertia*along+p.width*(.77*index(group+4)+.58*index(key+8)))
			at = at.plus(front, normal*inertia+.23*index(key+9))
			gust := .24 * noise(root.x+.49*at.z, 1.9*elapsed)
			at.x -= (4.86 + gust + 1.14*index(group+5)) * (t - inertia)
			at.z -= (.48 + .49*index(group+6)) * (t - inertia)
			at.y = y + .061*index(key+10)
			drop := s(-.14, .28, y) * s(0, .064, t)
			vY := speed - (9.81+.98*drag)*t
			lit := clamp(.35 + .094*y + .26*index(group+7) + .21*index(key+11))
			tone := rgb(0x5d8b9c).mix(rgb(0xd5f9ff), lit)
			if haze {
				r := (.089 + .33*pow4(size)) * (.79 + .81*t)
				f.puff(at, r*(1+.64*t), r, tone, drop*.103*s(1.73, .31, t))
			} else if foam {
				r := (.038 + .083*size) * (.93 + .32*t)
				f.puff(at, r, r*(.92+.064*abs(vY)), tone, drop*(.21+.17*size)*s(1.36, .21, t))
			} else {
				r := (.011 + .033*pow4(size)) * (1 - .18*clamp(t))
				f.puff(at, r, r+.0071*abs(vY), tone, drop*(.19+.57*size)*s(2.16, .58, t))
			}
		}
	}
}

// The wave grid travels with the camera. Each directional band has a
// distinct phase velocity and second harmonic. Heights and derivatives share
// a trigonometric recurrence along a row, including the steep crests.
func (f *film) ocean(lamp V) {
	n, m := min(1712, max(602, f.w)), min(630, max(342, f.h*7/11))
	var g *land
	if f.state == nil {
		g = &land{make([]ridge, m), n}
		all := make([]summit, m*n)
		for j := 0; j < m; j++ {
			g.rows[j].v = all[j*n : (j+1)*n]
		}
		f.state = g
	} else {
		g = f.state.(*land)
	}
	type wave struct{ k, l, a, w float64 }
	waves := [6]wave{{.19, .54, .44, 12.4}, {-.61, .99, .262, 18.4}, {1.18, 1.61, .12, 22.2}, {-1.46, 3.65, .082, 30.5}, {4.12, 6.4, .036, 39.1}, {-6.79, 11.52, .021, 53.2}}
	var sn, cs, stepS, stepC [6]float64
	for j := 0; j < m; j++ {
		d := 3.28 * math.Pow(76, float64(j)/float64(m-1))
		r := &g.rows[j]
		r.z = f.eye.z + d
		r.step = d * float64(f.w+7) / (f.focus * float64(n-1))
		r.x0 = f.eye.x + f.pan*d - r.step*.5*float64(n-1)
		for k, p := range waves {
			sn[k], cs[k] = math.Sincos(p.k*r.x0 + p.l*r.z + p.w*f.t + float64(k)*.71)
			stepS[k], stepC[k] = math.Sincos(p.k * r.step)
		}
		for i := 0; i < n; i++ {
			x := r.x0 + float64(i)*r.step
			height, sx, sz := 0., 0., 0.
			for k, p := range waves {
				b := sn[k]
				q := cs[k]
				height += p.a * (b + .26*b*b)
				delta := p.a * q * (1 + .52*b)
				sx += p.k * delta
				sz += p.l * delta
				sn[k], cs[k] = b*stepC[k]+q*stepS[k], q*stepC[k]-b*stepS[k]
			}
			eye := V{f.eye.x - x, f.eye.y - height, -d}.unit()
			norm := V{-sx, 1, -sz}.unit()
			reflected := norm.scale(2 * norm.dot(eye)).sub(eye)
			sky := clamp(.49*reflected.y + .15)
			col := rgb(0x010b15).mix(rgb(0x296079), sky)
			roughness := noise(x*3.6, r.z*3.1+4.8*f.t)
			foam := s(.58, 1.19, height+.32*roughness)
			col = col.mix(rgb(0xa0cbd2), foam)
			moon := pow32(safe(reflected.dot(f.sun.unit())))
			towards := V{lamp.x - x, lamp.y - height, lamp.z - r.z}.unit()
			star := pow32(safe(reflected.dot(towards)))
			col = col.plus(V{113, 172, 196}, moon*.62).plus(V{302, 147, 52}, star*.73)
			r.v[i].h = float32(height)
			r.v[i].paint(col)
		}
	}
	f.landscape(g, false, false)
}
