package main

// 2. A moving wind front strips sand from the knife edge of a barchan.
func dune(v *world) {
	v.water = false
	v.bearing = V{-1.69, .51, 1}
	v.far = 460
	v.offset = 15
	v.radius = 1.14
	v.sunRadius = .012
	v.stratus = .201
	v.wind = -.078
	v.skyTop = rgb(0x133965)
	v.skyLow = rgb(0xfbd8aa)
	v.cloud = rgb(0xb76752)
	v.cloudLit = rgb(0xffe2a7)
	v.sunlight = rgb(0xffbd72)
	v.haze = rgb(0xf99c64)
	v.contrast = 1.084
	v.vignette = .395
	v.exposure = .94
	v.bloom = .118
	rim := func(z float64) (float64, float64) {
		return .215*(z-10) + 4.8*sin(.188*z-.72) - 1.83, 5.24 + 1.42*sin(.118*z-.68) + .8*cos(.31*z-.52)
	}
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{-2.89 + 8.31*t, 7.23 + 1.51*t - .41*sin(t*pi), .6 + 7.4*t}, .158-.45*t, .39+.022*t, .724+.024*sin(pi*t))
	}
	v.height = func(x, z, dx float64) (float64, float64) {
		X, H := rim(z)
		q := x - X
		h := H + smoothmin(.28*q, -.75*q, .09)
		h -= .004 * sq(max(0., z-21.))
		h += .083*rough(.37*x+4, z*.28) + .024*noise(x*.92, z*1.18)
		h = smoothmax(h, -.38+.56*noise(x*.092, z*.091), 4)
		left := x + 12 + 3.85*sin(z*.16-.9) + .39*z
		h = smoothmax(h, 4.1+1.09*cos(z*.2+.91)+smoothmin(.35*left, -.68*left, .14), 1.57)
		right := x - 12 - 3.2*sin(z*.147+.43) - .1*z
		h = smoothmax(h, 3.54+1.38*cos(z*.184)+smoothmin(.41*right, -.58*right, .09), 1.4)
		// Larger transverse dunes fold back into the haze.
		for j := 0; j < 8; j++ {
			k := float64(j)
			length := 1 + .19*k
			base := 33. + k*25 + k*k*2.86
			if abs(z-base) > length*66 {
				continue
			}
			across := x / length
			bend := z - base + length*(5.1*sin(.16*across+4*k)+3.9*sin(.247*across+2.13*k))
			crest := 3.61 + length*(3.21+1.43*sin(across*.166+k)+.91*sin(across*.27+2*k)+noise(x*.07, 8.3*k)) + k*1.27
			h = smoothmax(h, crest+smoothmin(.33*bend, -.47*bend, .19*length), 2.82*length)
		}
		ripple := .085*noise(.28*x, .43*z) + .019*noise(1.2*x, 1.44*z)
		return h + ripple, 0
	}
	v.paint = func(p patch) V {
		light := clamp(.34*p.shadow + .79*sqrt(p.sun)*p.shadow)
		grain := .042 * rough(.19*p.x, .123*p.z)
		c := rgb(0x3c2436).mix(rgb(0x80312b), clamp(.42+.43*p.n.x-.23*p.n.z))
		bright := rgb(0xd45215).mix(rgb(0xffbb5d), s(0., .82, p.sun))
		return c.mix(bright, light).scale(.83+grain+.22*p.occlusion).plus(V{32, 21, 9}, p.shadow*p.sun)
	}
	v.customAir = func(f *film, c V, u, v, d float64) V {
		if d > 1e5 {
			return c.plus(f.sunlight, .18*bell((u+.72)*1.61))
		}
		X, Y, Z := f.eye.x+u*d, f.eye.y+v*d, f.eye.z+d
		// The wind crosses the ridgeline. Its wash changes the phase of
		// fine ripples only, not the solid dune geometry.
		if d < 94 {
			wave := X + .25*Z + .34*noise(.69*X, .34*Z) + .085*noise(X*2.4, Z*1.31) + .23*Y
			phase := 26*wave + .68*sin(5.1*Z) - .79*f.t
			q := sin(phase) + .32*sin(phase*2+.82)
			mask := s(42., 5., d) * smoothmin(1., 1.64*s(.13, .59, v*-1)+.33, .12)
			c = c.scale(1 + .082*q*mask)
			sparkle := noise(94*X, 91*Z)
			c = c.gain(9.5*mask*sparkle).plus(V{32, 26, 15}, mask*s(.79, .97, sparkle))
		}
		air := fogFactor(.011 * d)
		ray := .16 * bell((u+.59)*2.)
		return c.mix(f.haze, air*.91).plus(f.sunlight, air*ray)
	}
	v.after = func(f *film) {
		// Suspended dust moves in coherent gusts with large and fine grains.
		for j := 0; j < 14900; j++ {
			n := j * 13
			z := 2.14 + 26*rng(n)
			t := f.t
			age := frac(rng(n+1) + t*(1.5+rng(n+2)))
			gust := .14 + .86*bell((z-(23.-14*t))/6.)
			uptake := s(.02, .27, age) * s(1., .33, age)
			plume := .41 + .72*noise(z*.83-3*t, age*3)
			amp := gust * max(.08, plume) * uptake
			if amp < .022 || z < f.eye.z+1.95 {
				continue
			}
			x, h := rim(z)
			drift := age * (.87 + 6.4*rng(n+3)) * (.5 + .57*gust)
			y := h + .07 - .087*drift + gust*1.7*sqrt(age)*rng(n+4) + .32*index(n+5)*age
			pos := V{x + drift + .13*index(n+6), y, z + .33*age}
			if j < 2450 {
				f.puff(pos, .32+.83*age, .11+.31*age, V{305, 195, 95}, amp*.225)
			} else {
				f.puff(pos, .009+.021*age, .003+.009*age, V{335, 228, 98}, amp*1.24)
			}
		}
	}
}
