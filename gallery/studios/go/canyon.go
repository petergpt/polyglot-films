package main

// 9. The river is cut into a stack of tilted sandstone beds. A train
// crosses the gorge while its exhaust rises into the opposite wind.
func canyon(v *world) {
	v.bearing = V{-1.24, .7, 1}
	v.far = 523
	v.offset = 26
	v.radius = 1.17
	v.skyTop = rgb(0x18648e)
	v.skyLow = rgb(0xf8d29e)
	v.haze = rgb(0xc78d73)
	v.deep = rgb(0x0f5553)
	v.shallow = rgb(0x81b18c)
	v.mirror = .51
	v.stratus = .63
	v.cloud = rgb(0xdba297)
	v.cloudLit = rgb(0xffead1)
	v.vignette = .33
	v.exposure = .995
	v.contrast = 1.082
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{-22.73 + 35.92*t, 20.67 + 14.23*t, 2.51 + 19.34*t}, .259-.231*t, .594-.316*t, .774+.076*t)
	}
	river := func(z float64) float64 { return 12.1*sin(.045*(z-69)) + .048*(z-69)*sin(.079*z) }
	v.height = func(x, z, dx float64) (float64, float64) {
		center := river(z)
		roughness := rough(.111*x, .117*z)
		q := abs(x - center + 1.4*roughness)
		h := -3.1 + .67*roughness
		h += 6.26*s(7.1, 14.56, q) + 8.91*s(16.2, 18.92, q) + 2.4*s(18.84, 23.5, q) + 10.11*s(23.7, 27.21, q)
		h += 8*s(39., 43.19, q) + 2.82*s(43.31, 51.5, q)
		h += 1.81 * crag(x*.18, z*.175, 5, .48) * s(4, 16, q)
		if z > 82 {
			h += 12.1 * s(74, 101, z) * s(.012, .65, rough(x*.042, z*.037)) * s(24., 43., q)
			h += 15.8 * s(119, 152, z) * s(.11, .59, rough(x*.036, z*.031)) * s(28., 51., q)
			h += 20.6*s(185, 252, z) + 25.1*s(238, 281, z)*noise(x*.018, z*.044)
		}
		shelf := s(7., 1.7, abs(z-71)) * s(22., 32., q)
		return mix(h, 24.37, shelf), q
	}
	v.paint = func(p patch) V {
		basin := rgb(0x942f1b).mix(rgb(0xef9145), s(-1.18, .64, noise(.078*p.x, p.h*.167+.098*p.z)))
		sunlight := p.sun * p.shadow
		return basin.mul(V{.51, .41, .58}.plus(V{.69, .83, .66}, sunlight)).scale(.49 + .54*p.occlusion + .28*p.n.y)
	}
	stone := bark()
	v.before = func(f *film) {
		for j := 0; j < f.h; j++ {
			sy := (f.horizon - float64(j) - .5) / f.focus
			for i := 0; i < f.w; i++ {
				k := j*f.w + i
				d := float64(f.dep[k])
				if d > 445 {
					continue
				}
				X := f.eye.x + (f.pan+(float64(i)+.5-.5*float64(f.w))/f.focus)*d
				Y := f.eye.y + sy*d
				Z := f.eye.z + d
				a, b := stone.sample(.069*(X+.51*Z), .111*(Y+.14*X), .081*d/f.focus)
				h := Y - .087*X + .051*Z + .31*noise(X*.16, Z*.153)
				seam := pow4(clamp(1 - abs(noise(h*1.77, .043*X+.022*Z))))
				layers := .91 + .13*a + .064*b + .16*noise(.76*h, .39) + .123*noise(h*4.1, .441) - .17*seam
				c := f.img[k].scale(max(.12, layers))
				f.img[k] = c.mix(rgb(0xf8b984), .24*s(1.1, .14, abs(frac(h*.153+.03*a)-.8)*8))
			}
		}
		f.trestle()
		f.express(-26.5 + 58.5*f.t)
		for j := 0; j < f.h; j++ {
			v := (f.horizon - float64(j) - .5) / f.focus
			for i := 0; i < f.w; i++ {
				k := j*f.w + i
				z := float64(f.dep[k]) + f.eye.z
				if z < 68.72 || z > 73.98 {
					continue
				}
				x := f.eye.x + (z-f.eye.z)*(f.pan+(float64(i)-.5*float64(f.w))/f.focus)
				y := f.eye.y + (z-f.eye.z)*v
				shade := .95 + .26*noise(.148*x+.196*y, y*.336) + .093*rough(x*3.86, y*3.18)
				if y > 24.93 {
					shade += .26 * s(25.91, 27.63, y)
					x0 := x - (-26.5 + 58.5*f.t)
					shade += .19 * sin(5.71*y) * s(-5.26, -3.16, x0)
				}
				f.img[k] = f.img[k].scale(shade)
			}
		}
	}
	v.customAir = func(f *film, c V, u, v, d float64) V {
		if d < 1e5 {
			haze := fogFactor(d*.0022 + safe(d-87)*.0066)
			return c.mix(rgb(0xfab99a).mix(rgb(0xb5c1cc), s(112, 398, d)), haze)
		}
		return c
	}
	v.after = func(f *film) {
		t := f.t
		for j := 0; j < 3127; j++ {
			a := frac(rng(j*5+15) + 1.57*t)
			start := t - .71*a
			pulse := .61 + .38*sin(start*48) + .26*sin(start*26)
			radius := (.12 + 2.28*a) * (.64 + .56*pulse)
			x := -26.5 + 58.5*start - 1.29 - a*4.8 + radius*2.12*index(j*5+9)
			y := 29.21 + a*11.04 + 1.65*radius*index(j*5+10) + .21*sin(54*start) + .94*a*sin(23*start)
			z := 71. + radius*index(j*5+11)
			alpha := (1 - a) * (.17 + .24*rng(j*5+13))
			vapor := rgb(0x54474a).mix(rgb(0xf4dcc2), clamp(.39+.43*index(j*5+10)+a*.57))
			f.puff(V{x, y, z}, radius*.78, radius*.71, vapor, alpha)
		}
	}
}

func (f *film) trestle() {
	dark, copper, stone := rgb(0x211e26), rgb(0x734033), rgb(0x8a5e45)
	for _, z := range []float64{69.48, 72.52} {
		for _, sign := range []float64{-1, 1} {
			for j := 0; j < 4; j++ {
				x := sign * (20.5 + float64(j)*7)
				f.box(V{x, 1.4, z - .56}, 1.49, 21.5, 1.32, stone)
				f.box(V{x, 21.94, z - .71}, 1.99, 1.69, 1.51, dark)
			}
		}
		curve := func(q float64) V { return V{q, 21.4 - 14.1*sq(q/21), z} }
		for j := -14; j < 14; j++ {
			x := 1.5 * float64(j)
			a, b := curve(x), curve(x+1.5)
			c, d := V{x, 24.4, z}, V{x + 1.5, 24.4, z}
			f.stem(a, b, .27, .27, dark)
			f.stem(a, c, .121, .121, dark)
			f.stem(a.add(V{0, -1.35, 0}), b.add(V{0, -1.35, 0}), .13, .13, dark)
			f.stem(a.add(V{0, -1.35, 0}), b, .064, .064, copper)
			f.stem(a.add(V{0, -1.35, 0}), a, .068, .068, dark)
			if j%2 == 0 {
				f.stem(a, d, .073, .073, copper)
			} else {
				f.stem(b, c, .073, .073, copper)
			}
			if z < 71 {
				f.stem(a, a.add(V{0, 0, 3.04}), .19, .19, dark)
			}
		}
		f.box(V{0, 23.94, z - .12}, 86, .64, .24, dark)
		for j := -35; j <= 35; j++ {
			x := float64(j)
			f.stem(V{x, 24.54, z}, V{x, 25.43, z}, .032, .032, dark)
		}
		f.stem(V{-38, 25.43, z}, V{38, 25.43, z}, .041, .041, dark)
	}
	f.box(V{0, 24.42, 69.36}, 93, .39, 3.28, copper)
	for _, z := range []float64{70.29, 71.71} {
		f.box(V{0, 24.8, z}, 97, .21, .14, dark)
	}
	for j := -80; j <= 80; j++ {
		f.box(V{float64(j) * .5, 24.71, 69.47}, .22, .13, 3.21, dark)
	}
}
func (f *film) express(x float64) {
	dark, red, brass := rgb(0x17151a), rgb(0x8a2012), rgb(0xd9a040)
	wheel := func(X, r float64) {
		hub := V{X, 25. + r, 70.03}
		angle := -x / r
		at := func(phi, rr float64) V { return hub.add(V{rr * cos(phi), rr * sin(phi), 0}) }
		for j := 0; j < 20; j++ {
			a, b := float64(j)*pi*.1+angle, float64(j+1)*pi*.1+angle
			f.tri(hub, at(a, r), at(b, r), dark)
			f.stem(at(a, r*.81).add(V{0, 0, -.032}), at(b, r*.81).add(V{0, 0, -.032}), .043, .043, red)
			if j%2 == 0 {
				f.stem(hub.add(V{0, 0, -.05}), at(a, r*.82).add(V{0, 0, -.05}), .026, .026, brass)
			}
		}
	}
	for i := 0; i < 7; i++ {
		m := x - 12.6 - 8.25*float64(i)
		for _, pos := range []float64{-3.09, -2.24, 2.21, 3.12} {
			wheel(m+pos, .407)
		}
		f.box(V{m, 25.67, 69.97}, 7.96, 2.04, 2.07, red)
		f.box(V{m, 25.88, 69.92}, 7.96, .11, 2.17, brass)
		for j := 0; j < 8; j++ {
			u := m - 3.22 + .92*float64(j)
			f.box(V{u, 26.36, 69.93}, .7, .94, .11, dark)
			c := rgb(0xf9b968).scale(.51 + .37*rng(j*221+i))
			if rng(72*i+j) < .31 {
				c = rgb(0x4a4441)
			}
			f.box(V{u, 26.41, 69.91}, .54, .8, .04, c)
			f.box(V{u, 27.06, 69.89}, .536, .146, .03, rgb(0xc6a777))
			f.box(V{u, 26.97, 69.88}, .69, .075, .049, dark)
			f.box(V{u, 26.28, 69.81}, .77, .087, .13, brass)
			f.box(V{u - .39, 25.71, 69.84}, .066, 1.76, .18, rgb(0x431811))
			f.box(V{u, 26.08, 69.922}, .55, .11, .08, rgb(0x57180b))
		}
		f.box(V{m, 27.46, 69.91}, 8.01, .12, 2.15, brass)
		f.box(V{m, 27.71, 69.84}, 8.07, .349, 2.31, dark)
		f.box(V{m, 28.1, 70.34}, 7.71, .093, .62, rgb(0x604540))
		f.box(V{m, 25.55, 69.91}, 7.96, .14, 2.2, dark)
		f.box(V{m - 3.76, 25.73, 69.91}, .28, 1.88, 2.2, rgb(0x4d1315))
		for j := 0; j < 5; j++ {
			f.box(V{m + 2.98 - 1.49*float64(j), 28.18, 70.82}, .19, .19, .32, dark)
		}
		f.box(V{m, 27.95, 70.32}, 7.31, .31, 1.24, rgb(0x372928))
		f.box(V{m - 4.16, 25.72, 70.3}, .61, .42, 1.31, dark)
	}
	f.box(V{x - 4.27, 25.91, 69.92}, 8.46, .38, 2.19, dark)
	f.box(V{x - 6.73, 26.26, 70.02}, 2.44, 2.23, 2.07, red)
	f.box(V{x - 6.77, 28.43, 69.82}, 2.79, .22, 2.51, dark)
	f.box(V{x - 6.63, 27.2, 69.93}, 1.32, .96, .14, brass)
	f.box(V{x - 6.63, 27.32, 69.89}, 1.13, .77, .09, rgb(0xd79643))
	f.box(V{x - 6.54, 27.27, 69.84}, .096, .86, .09, dark)
	for j := 0; j < 8; j++ {
		f.box(V{x - 7.72 + .16*float64(j), 26.79, 69.98}, .046, 1.36, .091, rgb(0x602115))
	}
	f.box(V{x - 6.67, 28.04, 69.82}, 1.46, .12, .11, dark)
	f.box(V{x - 6.63, 26.41, 69.91}, 1.43, .12, .14, brass)
	for j := 0; j < 34; j++ {
		q := float64(j) * tau / 34
		k := float64(j+1) * tau / 34
		p := V{x - .42, 26.98 + .88*cos(q), 71. + .88*sin(q)}
		b := V{x - .42, 26.98 + .88*cos(k), 71. + .88*sin(k)}
		c := dark.plus(V{42, 42, 39}, safe(cos(q)))
		f.quad(p, b, b.add(V{-5.28, 0, 0}), p.add(V{-5.28, 0, 0}), c)
		f.tri(p, b, V{x - .42, 26.98, 71}, dark)
	}
	for j := 0; j < 6; j++ {
		X := x - 1.3 - .753*float64(j)
		f.box(V{X, 26.54, 70.08}, .067, .95, .29, rgb(0x815529))
		f.box(V{X, 27.48, 70.24}, .067, .32, .49, rgb(0x815529))
	}
	f.stem(V{x - 5.62, 27.41, 69.99}, V{x - .41, 27.41, 69.99}, .042, .042, brass)
	f.stem(V{x - 5.62, 26.44, 69.99}, V{x - .41, 26.44, 69.99}, .035, .035, brass)
	f.taper(V{x - 1.29, 27.59, 71}, .23, .46, 1.62, 15, dark)
	f.taper(V{x - 1.29, 29., 71}, .54, .54, .21, 15, brass)
	f.taper(V{x - 3.35, 27.7, 71}, .42, .39, .61, 15, brass)
	for i := 0; i < 3; i++ {
		wheel(x-1.36-float64(i)*1.58, .737)
	}
	wheel(x-6.33, .494)
	wheel(x-7.43, .494)
	u := -x / .737
	f.stem(V{x - 4.52 + .46*cos(u), 25.74 + .46*sin(u), 69.88}, V{x - 1.36 + .46*cos(u), 25.74 + .46*sin(u), 69.88}, .079, .079, rgb(0xe8cca6))
	for j := 0; j < 8; j++ {
		z := 70.11 + .28*float64(j)
		f.stem(V{x - .37, 26.44, z}, V{x + .56, 25.17, z}, .048, .079, brass)
	}
	f.box(V{x + .52, 25.11, 69.83}, .16, .17, 2.33, red)
	f.puff(V{x - .25, 27.61, 70.48}, .53, .46, V{487, 307, 144}, 1.)
}
