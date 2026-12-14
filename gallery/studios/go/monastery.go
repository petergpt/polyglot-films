package main

// 6. A mountain monastery above a cloud inversion. The gust travels
// along catenaries and lifts the flags before a flock rises from the eaves.
func monastery(v *world) {
	v.water = false
	v.bearing = V{-.187, .165, 1}
	v.far = 492
	v.offset = 26
	v.radius = 1.056
	v.skyTop = rgb(0x223558)
	v.skyLow = rgb(0xff9452)
	v.haze = rgb(0x846482)
	v.cloud = rgb(0x9a5553)
	v.cloudLit = rgb(0xffbb54)
	v.sunlight = rgb(0xffac44)
	v.stratus = .598
	v.wind = .076
	v.sunRadius = .031
	v.contrast = 1.052
	v.vignette = .27
	v.bloom = .111
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{-17.44 + 13.5*t, 28.7 + 5.7*t, .5 + 6.35*t}, .287-.145*t, .481-.032*t, .777+.082*t)
	}
	v.height = func(x, z, dx float64) (float64, float64) {
		crags := 1.71*crag(.187*x, .091*z, 6, .54) + .36*rough(.66*x, .61*z)
		terrain := -9. + 3*noise(x*.071, z*.072)
		if z > 84 {
			terrain += s(84, 105, z) * (29 + (.58*abs(x)+19*rough(x*.018, z*.036))*.61 + 7*crag(x*.048, z*.047, 5, .48))
		}
		// The projecting shelf is level under the monastery's timber base.
		platform := min(x+6.84, z-51.4, 42-x, 91-z)
		top := 22.6 + .46*noise(x*.27, z*.23)
		cliff := smoothmin(top, top+platform*2.95+crags, 1.16)
		cliff += s(3., -3., platform) * crags
		bluff := 9. + s(42, 56, z)*12 + max(-21., min(23., .95*(x-21)+13.4*sin(z*.162)+crags*1.51))
		if z < 43 {
			bluff -= smoothmax(0, 41-z, 6) * 1.35
		}
		return max(terrain+crags, cliff, bluff) - 42*s(45, 28, z), 0
	}
	v.paint = func(p patch) V {
		rock := rgb(0x271d2e).mix(rgb(0x856455), s(.13, .92, p.n.y+.26*p.curve+.17*rough(p.x*.22, p.z*.26)))
		grove := rgb(0x162b2a).mix(rgb(0x797132), s(-.04, .93, p.n.y))
		color := rock.mix(grove, s(.29, .91, p.n.y+.58*noise(.32*p.x, .4*p.z)))
		return color.scale(.37+.46*p.occlusion).plus(V{167, 81, 32}, p.shadow*p.sun)
	}
	cliff := bark()
	v.before = func(f *film) {
		for y := 0; y < f.h; y++ {
			for x := 0; x < f.w; x++ {
				i := y*f.w + x
				d := float64(f.dep[i])
				if d > 114 {
					continue
				}
				X := f.eye.x + d*(f.pan+(float64(x)-float64(f.w)*.5)/f.focus)
				Y := f.eye.y + d*(f.horizon-float64(y))/f.focus
				Z := d + f.eye.z
				a, b := cliff.sample(.044*(X+.33*Z), .062*(Y-.41*Z), d*.062/f.focus)
				f.img[i] = f.img[i].scale(max(.13, .89+.26*a+.23*b))
			}
		}
		for i := 0; i < 3700; i++ {
			x, z := -18+52*rng(i*4+78), 48.+34*rng(i*4+79)
			h := f.land.point(x, z)
			if h < 3 || h > 35 || x > -3.2 && x < 24.3 && z > 52.6 && z < 72 {
				continue
			}
			if h < 17 && rng(i*4+80) > .57 {
				continue
			}
			f.conifer(V{x, h - .14, z}, .81+2.25*rng(i*4+81), i)
		}
		f.box(V{10.5, 18.13, 52.36}, 27, 5.37, 14, rgb(0x4f3942))
		f.box(V{10.5, 23.3, 51.69}, 28, .3, 15, rgb(0xb08564))
		f.temple(V{9.3, 23.64, 59.3}, 12.65, 10.75, 5)
		f.temple(V{-.26, 23.59, 54.67}, 6.72, 7.4, 3)
		f.temple(V{20.85, 23.55, 56.32}, 8.64, 7.4, 3)
		f.temple(V{9.71, 23.55, 52.52}, 8.62, 5.5, 2)
		f.temple(V{-.74, 23.43, 68.22}, 6.39, 6.53, 4)
		for i := 0; i < 45; i++ {
			x := -2.75 + float64(i)*.62
			f.box(V{x, 23.59, 51.62}, .17, .74, .17, rgb(0x3e1c1a))
			f.box(V{x, 24.25, 51.52}, .66, .154, .21, rgb(0x96361c))
			if i%3 == 0 {
				f.box(V{x, 23.34, 51.74}, .31, .32, .32, rgb(0xf99b31))
				f.stem(V{x, 21.21, 52.14}, V{x, 23.38, 51.28}, .16, .12, rgb(0x482125))
			}
		}
		for _, anchor := range []V{{-2.6, 24.2, 51.7}, {7, 24.2, 51.7}, {23.8, 24.2, 51.7}} {
			f.stem(anchor, anchor.add(V{0, 3.3, 0}), .043, .031, rgb(0x513121))
		}
		// Copper-hour light softens by storey underneath each wide eave.
		for j := 0; j < f.h; j++ {
			for i := 0; i < f.w; i++ {
				k := j*f.w + i
				z := float64(f.dep[k]) + f.eye.z
				if z < 51.2 || z > 73 {
					continue
				}
				X := f.eye.x + (z-f.eye.z)*(f.pan+(float64(i)-float64(f.w)*.5)/f.focus)
				Y := f.eye.y + (z-f.eye.z)*(f.horizon-float64(j))/f.focus
				if X < -4.8 || X > 26 || Y < 19. {
					continue
				}
				a := frac((Y - 23.6) / 2.06)
				grain := rough(X*1.51+z*.76, Y*1.08)
				if f.img[k].x < 260 {
					f.img[k] = f.img[k].scale(.91 - .24*s(.47, .86, a) + .075*grain)
				}
			}
		}
		f.pennants(V{-32, 30.9, 7.1}, V{7, 27.41, 51.7}, 46, 4.35, .83, 0)
		f.pennants(V{-35, 26.9, 6.1}, V{-2.6, 27.4, 51.7}, 41, 3.5, .84, 3)

	}
	v.customAir = func(f *film, c V, u, v, d float64) V {
		t := f.t
		glow := 1 / (1 + 12*sq(u+.187) + 14*sq(v-.14))
		if d < 1e5 {
			mist := fogFactor(d*.0046 + safe(d-78)*.0081)
			c = c.mix(rgb(0x765468).mix(rgb(0xffac62), glow*.76), mist)
		}
		for k := 0; k < 3; k++ {
			z := 38. + float64(k)*48 - f.eye.z
			if d < z {
				break
			}
			y := f.eye.y + v*z
			center := 14.91 + float64(k)*6.19
			if y > center+16 {
				continue
			}
			a, b := f.clouds.read((f.eye.x+u*z)*.0051+.136*t, .026*y-.016*t+float64(k)*.18)
			smoke := s(-.73, .64, a+.43*b+.61) * s(center+12, center-4, y+3.12*b)
			cloud := rgb(0x624f6d).mix(rgb(0xff915b), clamp(glow*.71+.2*a+.29*s(center-4, center+9, y)))
			c = c.mix(cloud, smoke*.97*s(z, z+13, d))
		}
		c = c.mix(rgb(0x78546a), s(-.19, -.47, v)*s(48, 93, d)*.86)
		return c.plus(V{76, 37, 14}, glow*glow)
	}
	v.after = func(f *film) {
		for j := 0; j < 34; j++ {
			q := float64(j)
			t := f.t
			flight := max(0., t-.33*rng(j+45))
			x := -1.34 + 4.74*index(j*4) - flight*27.
			z := 55. - 22*flight + 3.5*index(j*4+1)
			y := 29 + 2.1*index(j*4+2) + 10.67*flight + 1.85*sin(q*1.47+t*7.34)
			f.swift(V{x, y, z}, .37+.18*rng(j*4+3), t*66.3+q*.84, .33*sin(q+t*5), rgb(0x1e1623), -1)
		}
	}
}
func (f *film) pennants(a, b V, n int, sag, size float64, offset int) {
	palette := []V{rgb(0x12538a), rgb(0xfbe0ab), rgb(0xec2e14), rgb(0x128a63), rgb(0xffad0a)}
	line := func(t float64) V {
		p := a.mix(b, t)
		p.y -= 4 * sag * t * (1 - t)
		p.y += sin(pi*t) * .12 * sin(11*t+f.t*16)
		return p
	}
	for i := 0; i < n; i++ {
		A, B := line(float64(i)/float64(n)), line((float64(i)+.91)/float64(n))
		f.stem(A, line(float64(i+1)/float64(n)), .019, .019, rgb(0x322124))
		pigment := palette[(i+offset)%5]
		root := float64(i)
		gust := .48 + .31*sin(.34*root+13*f.t) + .21*cos(.07*root+7.66*f.t)
		length := size * (.82 + .24*rng(i*12+offset))
		point := func(u, v float64) V {
			p := A.mix(B, u)
			wave := sin(.95*u + v*6.51 + root*1.69 - 27*f.t)
			p.y -= length * v * (1.01 - .59*gust + .17*wave)
			p.x -= length * v * (.25 + .66*gust + .16*wave)
			p.z += length * v * (.34*gust + .42*sin(16*f.t+.71*root+2*u+3*v))
			return p
		}
		for j := 0; j < 6; j++ {
			for k := 0; k < 4; k++ {
				u, v := float64(k)/4, float64(j)/6
				a, b := point(u, v), point(u+.25, v)
				c, d := point(u+.25, v+1./6), point(u, v+1./6)
				normal := b.sub(a).cross(d.sub(a)).unit()
				c0 := pigment.scale(.55 + .63*abs(normal.dot(V{-.6, .55, -.58})))
				f.quad(a, b, c, d, c0)
			}
		}
	}
}
