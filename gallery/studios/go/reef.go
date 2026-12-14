package main

// 4. A steep aerial looking down through sun-flecked water. Three whale
// sharks swim through an opening in the reef as silver fish part around them.
func reef(v *world) {
	v.contrast = 1.08
	v.bloom = .124
	v.vignette = .32
	v.exposure = 1.014
	camera := func(t float64) (float64, float64, float64) {
		return -1.91 + 5.16*t, -.82 + 2.37*t, 18.1 + 1.82*cos(t*pi)
	}
	v.shot = func(f *film) {
		cx, cy, _ := camera(f.t)
		f.camera(V{cx, cy, 0}, .021*sin(tau*f.t), .52-.047*f.t, .803)
	}
	coral := mip(texture(1024, func(x, y float64) (float64, float64) {
		a := tilefb(x, y, 8, 7, .64)
		b := tilefb(y+.13, x-.21, 32, 5, .64)
		q := tilefb(x+.023*a, y+.018*b, 16, 6, .67)
		return a + .61*q - .49*abs(b), b + .44*q
	}))
	v.direct = func(f *film) {
		w, h, t, F := f.w, f.h, f.t, f.focus
		cx, cy, D := camera(t)
		B := D + 4.73
		for y := 0; y < h; y++ {
			Y := (f.horizon-float64(y)-.5)*B/F + cy
			for x := 0; x < w; x++ {
				i := y*w + x
				X := ((float64(x)+.5-.5*float64(w))/F+f.pan)*B + cx
				// Fingers of shallow reef, separated by a ribbon of pale sand.
				p := Y - X*.36
				a, b := coral.sample(.062*X+.35, .062*Y+.14, B/F*.06)
				q, k := coral.sample(.22*Y+.28, .22*X-.06, B/F*.22)
				ridge := 1.47*noise(.33*X+3, .35*Y) + .63*noise(.72*X, .71*Y) + .28*a + .13*q
				land := max(p-4.1, -p-6.46) + ridge + .82*sin(X*.94)
				bottom := clamp(.5 + .48*land)
				chasm := s(.11, -5.2, p+1.4+.36*a)
				deep := rgb(0x089ea8).mix(rgb(0x026581), chasm)
				shoal := deep.mix(rgb(0x77e4cf), s(-4.6, .86, land+.49*b)*.91)
				ripple := sin(Y*17 + X*7 + 3.9*noise(X*1.3, Y))
				water := shoal.scale(1 + .065*a + .047*b + .026*q + .02*ripple)
				patch := rgb(0x043e49).mix(rgb(0x247967), clamp(.51+.38*a+.42*q+.17*b))
				patch = patch.mix(rgb(0xaead6a), clamp(.23+.2*b+.23*q+.33*noise(X*.7+2, Y*.86)))
				patch = patch.scale(.92 + .19*b + .18*k + .13*q)
				lagoon := water.mix(patch, s(.14, .94, bottom+.16*b+.14*q))
				foam := s(.3, .92, land+.6*q) * s(.21, .88, b-k) * s(2.1, -.02, land+.25*sin(X*1.4-4*t))
				lagoon = lagoon.plus(V{94, 109, 96}, foam)
				f.img[i] = lagoon
				f.dep[i] = float32(B)
			}
		}
		car := V{-5.9 + 11.7*t, -1.6 + 3.67*t, D + 1.8 + .54*sin(tau*t-.31)}
		f.whaleShark(car, 8.95, .34+.13*cos(4.94*t), t*17.1)
		f.whaleShark(V{car.x - 4.39, car.y + 2.41, D + 3.3 + .27*sin(7*t)}, 5.74, .43+.17*sin(6*t), t*22.76+1.02)
		f.whaleShark(V{car.x + 3.62, car.y - 2.16, D + 2.54}, 6.84, .21+.19*sin(4.42*t), t*18.72+3.12)
		// The school moves apart around the leading edge of the largest fish.
		for n := 0; n < 350; n++ {
			a := float64(n)
			x := 3.71 + 3.19*index(n*4+8) - t*4.25
			y := 1.2 + 2.19*index(n*4+9) + .62*sin(a+.94*t)
			swerve := bell((x - car.x - 3.65) / 2.7)
			dir := 1.
			if y < car.y+.83 {
				dir = -1
			}
			y += 1.98 * swerve * dir
			p := V{x, y, D + 1.8 + index(n*4+10)}
			u := .041 + .034*rng(n*4+11)
			e := V{-u, .41*u*dir*cos(t*18.4+a) + swerve*u*dir, 0}
			c := rgb(0x579b99).gain(29 * noise(a, 5*t))
			f.stem(p.add(e), p.sub(e), u*.28, .004, c)
			f.puff(p.add(e), .021, .021, V{341, 415, 393}, .66*s(.26, 1., sin(a+16*t)))
		}
		// A separable defocus on the receiver keeps shadows soft even where
		// the water is clear. The larger ray displacement is toward the right.
		radius := max(2, int(.007*F))
		for j := 0; j < h; j++ {
			v := 0.
			for i := -radius; i < w; i++ {
				if i+radius < w && float64(f.dep[j*w+i+radius]) < B-.01 {
					v++
				}
				if i-radius-1 >= 0 && float64(f.dep[j*w+i-radius-1]) < B-.01 {
					v--
				}
				if i >= 0 {
					f.rdep[j*w+i] = float32(v) / float32(2*radius+1)
				}
			}
		}
		for i := 0; i < w; i++ {
			v := 0.
			for j := -radius; j < h; j++ {
				if j+radius < h {
					v += float64(f.rdep[(j+radius)*w+i])
				}
				if j-radius-1 >= 0 {
					v -= float64(f.rdep[(j-radius-1)*w+i])
				}
				u, r := i+int(.024*F), j-int(.019*F)
				if r >= 0 && u < w && float64(f.dep[r*w+u]) >= B-.01 {
					f.img[r*w+u] = f.img[r*w+u].scale(1 - .31*v/float64(2*radius+1))
				}
			}
		}
		// Refraction and highlights are recomputed over the moving geometry.
		for y := 0; y < h; y++ {
			Y := (f.horizon-float64(y)-.5)*D/F + cy
			for x := 0; x < w; x++ {
				i := y*w + x
				X := ((float64(x)+.5-.5*float64(w))/F+f.pan)*D + cx
				a, b := f.ripples.read(.082*X-.11*t, .147*Y+.095*t)
				l, m := f.ripples.read(.193*X+.062*t, .227*Y+.372*t)
				nx, ny := a+.39*m, b*.71+.59*l
				u := clampI(int(float64(x)+.5+.00091*F*nx), 0, w-1)
				r := clampI(int(float64(y)+.5+.00119*F*ny), 0, h-1)
				idx := r*w + u
				c := f.img[idx]
				if float64(f.dep[idx]) < B-.01 {
					c = c.mix(rgb(0x17a2a1), .091)
				}
				lens := s(.26, .018, abs(a+b*.33+m*.21)) * s(.88, .25, abs(m))
				lens += .76 * s(.19, .01, abs(l-a*.4+b*.58))
				c = c.scale(1+.066*nx+.035*ny+.086*lens).plus(V{18, 29, 26}, .53*lens)
				focus := bell((X + 5 + .3*Y) / 3.9)
				glint := s(.396, .012, sq(nx-.68)+sq(ny+.68))
				c = c.plus(V{279, 259, 219}, .82*focus*pow4(glint))
				f.reflect[i] = c
			}
		}
		f.img, f.reflect = f.reflect, f.img
	}
}

func (f *film) whaleShark(core V, L, angle, beat float64) {
	front := V{cos(angle), sin(angle), 0}
	side := V{-front.y, front.x, 0}
	axis := func(t float64) V {
		wave := (.007 + .107*t*t*t) * sin(7.6*t-beat)
		return core.plus(front, L*(.46-t)).plus(side, L*wave)
	}
	at := func(t, u, v float64) V { return axis(t).plus(side, u*L).plus(V{0, 0, 1}, L*v) }
	radius := func(t float64) float64 {
		edge := .087 * (1 - .62*t - .3*t*t)
		head := sqrt(1 - sq(1-clamp(t/.093)))
		return edge * head * (.92 + .111*bell((t-.19)/.15)) * s(1.07, .87, t)
	}
	const along, across = 310, 100
	var prev, col [across + 1]V
	for j := 0; j <= along; j++ {
		t := float64(j) / along
		r := radius(t)
		var last, shade V
		for i := 0; i <= across; i++ {
			u := float64(i) / across
			q := pi * (u - .5)
			p := at(t, r*sin(q), -r*.76*cos(q))
			// Spot rows follow the widening body instead of screen coordinates.
			rows := u*10.9 + .25*noise(t*29+L, .42+u*12)
			x := frac(t*42+.31*noise(t*33+L, 10*u)+.088*rows) - .5
			y := frac(rows) - .5
			white := s(.062, .014, x*x+y*y) * s(.93, .6, t) * s(.027, .156, t) * (.82 + .32*noise(45*t+L, 16*u))
			bar := s(.13, .01, abs(frac(t*14+.05*sin(u*17))-.37)) * .18
			edge := clamp(abs(u-.5) * 2)
			skin := rgb(0x06253b).mix(rgb(0x1c5968), .41+.31*noise(t*16, u*5))
			skin = skin.mix(rgb(0xd5f2d7), clamp(.89*white+bar+.31*pow8(edge)))
			skin = skin.scale(.78 + .26*cos(q-.31) + .12*noise(t*33, u*9))
			if t > .15 && t < .31 {
				skin = skin.scale(1 - .64*pow4(edge)*pow8(sin(101*t+u)))
			}
			skin = skin.plus(V{32, 38, 35}, s(.004, .048, t)*s(.17, .05, t)*.42)
			eye := sq((t-.055)/.012) + sq((abs(u-.5)-.362)/.052)
			skin = skin.mix(rgb(0x81a590), s(1.55, .88, eye)).mix(rgb(0x001622), s(.94, .27, eye))
			if i > 0 {
				if j > 0 {
					f.triGrad(prev[i-1], prev[i], p, col[i-1], col[i], skin)
					f.triGrad(prev[i-1], last, p, col[i-1], shade, skin)
				}
				prev[i-1] = last
				col[i-1] = shade
			}
			last, shade = p, skin
		}
		prev[across] = last
		col[across] = shade
	}
	for _, s := range []float64{-1, 1} {
		var lead, trail, lc, tc V
		for k := 0; k <= 42; k++ {
			t := float64(k) / 42
			span := s * (.043 + .164*t)
			turn := .021 * sin(beat*.42) * t
			aft := .246 + .122*t + .074*t*t
			A := at(aft, span, -.005+t*t*.049+turn)
			B := at(aft+.182*(1-t)*(1-.22*t), span, .008+t*t*.049+turn)
			gray := .13 + .23*t + .19*noise(t*17, L*s)
			silver := pow8(sin(t*49 + .14))
			ac := rgb(0x0d304c).mix(rgb(0x458578), gray).gain(29 * silver)
			bc := rgb(0x286573).mix(rgb(0x0e3b49), gray)
			if k > 0 {
				f.triGrad(lead, trail, A, lc, tc, ac)
				f.triGrad(trail, A, B, tc, ac, bc)
			}
			lead, trail, lc, tc = A, B, ac, bc
		}
		f.triGrad(at(.59, s*.037, 0), at(.71, s*.041, 0), at(.705, s*.096, .01), rgb(0x11485a), rgb(0x346275), rgb(0x0c3442))
	}
	// Dorsal fin and vertically asymmetric crescent tail.
	f.triGrad(at(.38, 0, -.043), at(.54, 0, -.043), at(.515, -.012, -.137), rgb(0x1f6168), rgb(0x175659), rgb(0x032b39))
	sweep := .093 * sin(beat-7.6)
	tail := at(.884, 0, 0)
	for _, sign := range []float64{-1, 1} {
		high := sign * .147
		if sign > 0 {
			high = .089
		}
		f.triGrad(tail, at(.957, 0, .021*sign), at(1.02, sweep, high), rgb(0x275661), rgb(0x215862), rgb(0x143646))
	}
}
