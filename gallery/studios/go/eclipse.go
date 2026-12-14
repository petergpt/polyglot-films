package main

import "math"

// 15. A low flight across a flooded salt pan at second and third contact.
// Apparent diameters and the timing of totality are exaggerated for this shot.
func eclipse(v *world) {
	v.water = false
	v.bloom = .119
	v.contrast = 1.061
	v.vignette = .31
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{-.89 + 1.61*t, 1.36 + .33*cos(t*pi), 6.67 * t}, .019+.059*t, .554-.012*sin(t*pi), .697+.031*sin(t*pi))
	}
	v.direct = func(f *film) {
		t, F, w, h := f.t, f.focus, f.w, f.h
		// The Moon moves more slowly at contact. A displaced, noisy limb
		// leaves a short chain of bright beads before and after totality.
		clock := 2*t - 1.
		dx := clock * (.031 + .067*clock*clock)
		dy := .0027 + .247*dx
		shift := hypot(dx, dy)
		sunY := .195 + .025*t
		sx := .123 - .034*t
		const disk = .083
		const moon = .096
		light := s(.011, .084, shift)
		dusk := s(.049, .0097, shift)
		dark := s(.024, .012, shift)
		spark := bell((shift - (moon - disk + .0014)) / .0047)
		// Direction of the single point surviving at the advancing limb.
		px, py := -disk*dx/shift, -disk*dy/shift
		flare := V{1, .78, .51}.mix(V{.91, .91, 1}, dark)
		day := rgb(0x598eb0).mix(rgb(0x102143), .62*dusk)
		zenith := day.mix(rgb(0x040817), dark)
		hem := rgb(0xffc27a).mix(rgb(0xf66747), .79*dusk)
		duskSky := rgb(0x8b496e).mix(rgb(0x4b345b), .78*dark)
		// Mountains are assembled from several distant ridges. Each has
		// its own distance, glacial cap and facets.
		type skyline struct{ ceiling, steep, crust, phase float64 }
		var ridge [4][]skyline
		for m := range ridge {
			ridge[m] = make([]skyline, w)
			k := float64(m)
			d := 481. - 93*k
			for x := 0; x < w; x++ {
				u := (float64(x)+.5-.5*float64(w))/F + f.pan
				X := (u*(d-f.eye.z) + f.eye.x) / d
				tall := .017 + .016*(3.-k) + .015*noise(X*6, 3+k)
				a := max(0., .156-abs(X+.486)*.62)
				b := max(0., .068-abs(X-.471)*.54)
				c := max(0., .124-abs(X-.649)*.71)
				if m == 1 {
					tall += a + .31*b
				}
				if m == 2 {
					tall += b + c
				}
				if m == 3 {
					tall *= .65
					tall += .032 * s(.24, .78, abs(X))
				}
				p := .0061 * fb(X*69, k+2, 5, .55)
				profile := tall + .014*rough(X*16, k+.782) + p
				if m == 3 {
					profile = tall + .006*rough(X*17, k+.691)
				}
				top := (profile*d - f.eye.y) / (d - f.eye.z)
				ridge[m][x] = skyline{max(.0013, top), tall, p, X}
			}
		}
		upper := int(f.horizon + .5)
		for y := 0; y < upper; y++ {
			v := (f.horizon - float64(y) - .5) / F
			B := v - sunY
			// The low atmosphere still sees light during the occultation.
			horizonGlow := hem.mix(duskSky, s(.007, .124, v))
			lit := hem.mix(day, s(.022, .464, v))
			c0 := lit.mix(horizonGlow.mix(zenith, s(.023, .226, v)), dusk)
			for x := 0; x < w; x++ {
				id := y*w + x
				u := (float64(x)+.5-.5*float64(w))/F + f.pan
				A := u - sx
				r := hypot(A, B)
				c := c0
				k := .32 / (v + .069)
				a, b := f.clouds.read(u*.38*k-.132*t, -.41*k-.13*t)
				haze := s(-.09, .61, a+.27*b) * s(.413, .14, v)
				c = c.mix(rgb(0xffdbac).mix(rgb(0x9f5876), dusk), haze*(.48-.33*dark))
				c = c.plus(flare, (104*light+12)*(1./(1+sq(r*4))+.73/(1+sq(r*9))))
				rm := hypot(A-dx, B-dy)
				limb := rm - moon
				if abs(limb) < .003 {
					limb += .00054 * rough((A-dx)*390, (B-dy)*390)
				}
				visible := s(-.00051, .00051, limb)
				if r < .451 {
					D := max(0., r-disk)
					X, Y := A/max(.0001, r), B/max(.0001, r)
					// Radial field lines sweep outwards, bending into a pair of long
					// streamers along an inclined coronal belt.
					tilt := Y + .28*X
					band := bell(tilt * 2.81)
					ox, oy := X+.42*Y*D, Y-.22*X*D
					tangle := noise(ox*9+.27*t, oy*9-.21*t) + .49*noise(ox*24, oy*24)
					ox += D * (.54*tangle + .82*D*Y)
					oy += D * (.31*tangle - .81*D*X)
					fibre := .72*noise(ox*84, oy*84) + .41*noise(ox*204, oy*204) + .33*noise(ox*371, oy*371)
					strength := safe(.78 + .44*tangle + .23*fibre)
					streamer := strength * (.77 + .77*band) / (1 + sq(D/(.043+.046*band)))
					core := 1. / (1 + sq(D/.018))
					ring := 2.77 * bell((r-moon)/.0038)
					edge := 2.33 * bell(limb/.0025)
					val := (.08 + .93*dusk) * s(.438, .31, r) * visible
					c = c.plus(V{131, 174, 208}, val*(.83*streamer+.87*core+.32*ring+.47*edge))
					tongue := noise(ox*32+1, oy*31-1)
					prominence := s(.27, .82, tongue) * bell((r-moon-.0051)/.0054)
					c = c.plus(V{415, 56, 23}, prominence*val)
				}
				cover := s(.008, .001, limb)
				inner := V{5., 7., 17.}.mix(c0, .42*light+.21*(1-dark))
				c = c.mix(inner, (1.-visible)*cover)
				disc := s(disk+.00061, disk-.00061, r)
				c = c.plus(flare, (641+200*s(.084, .062, r))*disc*visible)
				if spark > .0011 {
					a, b := A-px, B-py
					// Three aperture directions brighten around the diamond.
					glint := 248 / (1. + 2701*(a*a+b*b))
					glint += 172 * bell(b/.00211) * bell(a/.119)
					glint += 119 * (bell((b+.972*a)/.00172) + bell((b-.972*a)/.00172)) * bell(b/.048)
					c = c.plus(V{1., .91, .76}, glint*spark)
				}
				// The earth remains in the penumbra out towards the horizon.
				if v < .297 {
					for m := 3; m >= 0; m-- {
						p := ridge[m][x]
						if v > p.ceiling {
							continue
						}
						k := float64(m)
						below := p.ceiling - v
						q := p.phase + .21*below*index(m)
						a, b := f.clouds.read(q*.87-.02*v+k*.04, v*1.71)
						cut := .24 + .77*s(-1., .88, a+.63*b+.31*(p.steep-p.ceiling)*35)
						base := rgb(0x171522).mix(rgb(0xc0695d), (.17+.63*light)*(1.13-.27*k))
						base = base.mix(rgb(0x553e65), s(1.1, 0., k)*.46)
						stria := .18 + .36*a
						if v > .045 {
							// Narrow gullies diverge below the snow line.
							summit := -.486
							if m == 2 {
								summit = .622
							}
							side := 2*s(summit-.117, summit+.117, p.phase) - 1
							stria = crag((q+.22*side*v+.011*b)*109, v*41, 5, .51)
							base = base.scale(1. + s(.045, .081, v)*(-.09+.27*stria))
						}
						ice := s(.117, .182, v+.022*a+.016*b+.31*p.crust+.042*stria)
						c = base.scale(.63+.52*cut+.36*s(.063, 0, v)).mix(rgb(0xffc092).mix(rgb(0x957fa5), dark), ice*cut)
						c = c.plus(V{31, 12, 12}, .46*bell(A*3)*(1.4-.37*k))
						break
					}
				}
				f.img[id] = c
				f.dep[id] = 1e6
			}
		}
		if dusk > .02 {
			for j := 0; j < 2104; j++ {
				i := j * 7
				U := .93*index(i) - .036*t
				altitude := .58*rng(i+1) + t*.024
				r := hypot(U-sx-dx, altitude-sunY-dy)
				if r < moon+.013 || altitude < .184 {
					continue
				}
				bright := pow4(rng(i + 2))
				rx := max(.97, F*(.00081+.00129*bright))
				x := (U-f.pan)*F + .5*float64(w)
				y := f.horizon - F*altitude
				tint := rgb(0xafccfe).mix(rgb(0xffd7b5), rng(i+3))
				f.speck(x, y, 1000, rx, rx, tint, dusk*(.13+.82*bright)*s(.171, .417, altitude)*s(.112, .34, r))
			}
		}
		for y := upper; y < h; y++ {
			v := max(.00001, (float64(y)+.5-f.horizon)/F)
			d := f.eye.y / v
			z := d + f.eye.z
			center := .35 + .061*z + .63*sin(.579*z)
			spread := 1.16 + .44*sin(.4*z) + .044*d
			rowlight := s(.048, .28, v)
			for x := 0; x < w; x++ {
				id := y*w + x
				u := (float64(x)+.5-.5*float64(w))/F + f.pan
				X := f.eye.x + d*u
				// A very shallow film of brine. The low ridges keep their own
				// silhouettes, only flecks on the far side are submerged.
				da, db := f.clouds.read(.084*X+.025*t, .27*z+.13*t)
				amount := (.0012 + .0041*rowlight) * F
				ix := clampI(x+int(da*amount), 0, w-1)
				iy := clampI(int(f.horizon-v*F+.5+db*amount), 0, upper-1)
				bounce := f.img[iy*w+ix]
				water := bounce.scale(.83-.17*rowlight).plus(rgb(0x22537d), .113+.13*rowlight)
				if d > 68 {
					f.img[id] = water
					continue
				}
				a, b := f.clouds.read(.045*X, .052*z)
				fine, grain := f.clouds.read(.42*X, .56*z)
				low := abs(X-center) - spread + .51*a + .23*b + .074*fine
				if low < -.45 {
					f.img[id] = water
					continue
				}
				// A staggered jittered lattice generates predominantly hexagonal
				// deposits. The runner-up vector identifies the sun-facing slope.
				xp, zp := X*.674+.024*a+.008*grain, z*.731+.027*b+.013*fine
				cx, cz := int(math.Floor(xp)), int(math.Floor(zp))
				first, second := 9., 9.
				var uy, vy float64
				for j := cz - 1; j <= cz+1; j++ {
					k := .5 * float64(j&1)
					for i := cx - 1; i <= cx+1; i++ {
						seed := 37*i + 619*j
						dx := xp - float64(i) - k - .21*index(seed)
						dz := zp - float64(j) - .44 - .19*index(seed+1)
						q := sq(dx) + sq(dz)
						if q < first {
							second = first
							vy = uy
							first = q
							uy = dz
						} else if q < second {
							second = q
							vy = dz
						}
					}
				}
				seam := second - first
				ridge := s(.127+.021*grain, .001, seam)
				shine := s(-.71, .81, vy-uy+.61*grain)
				grazed := s(.19, .067, seam) * s(.024, .11, seam) * (1 - shine)
				salt := rgb(0xffd2a0).mix(rgb(0x8298cb), dusk).mix(rgb(0x415f8d), dark)
				salt = salt.mix(rgb(0x7997bb), .31+.14*b).scale(.89 + .15*fine + .16*grain + .11*b)
				salt = salt.scale(1. - .46*grazed + .61*(shine-.22)*ridge)
				high := clamp(.49 + 2.65*low + .86*ridge + .24*grain)
				frost := .49 + .41*s(.31, -.31, low) + .13*grain
				salt = salt.mix(water, clamp(frost-.54*ridge))
				dry := high * s(68, 17, d)
				f.img[id] = water.mix(salt, dry)
			}
		}
	}
}
