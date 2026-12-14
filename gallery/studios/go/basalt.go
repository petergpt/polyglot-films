package main

// 13. A pressurised channel of basalt. Plates of cooling crust drift
// downhill at a varying rate around two islands of solid black glass.
func basalt(v *world) {
	v.water = false
	v.far = 245
	v.offset = 14
	v.radius = 1.19
	v.bearing = V{-.25, .17, 1}
	v.contrast = 1.125
	v.bloom = .331
	v.exposure = .983
	v.vignette = .37
	v.skyTop = rgb(0x191639)
	v.skyLow = rgb(0xbb4142)
	v.sunRadius = 0
	v.stratus = .91
	v.wind = .178
	v.cloud = rgb(0x1b1530)
	v.cloudLit = rgb(0x823131)
	v.sunlight = rgb(0xfb7032)
	center := func(z float64) float64 { return 2.87*sin(.242*z-.61) + .11*z - 1.51 }
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{-1.89 + 4.71*t, 5.48 - 1.31*t, .48 + 6.41*t}, .157-.196*t, .243+.076*t, .657+.033*t)
	}
	v.height = func(x, z, dx float64) (float64, float64) {
		river := x - center(z)
		fault := rough(.64*x, .59*z)
		bank := abs(river) + .51*fault - 2.92 + .79*noise(z*.23, x*.14)
		bank = max(bank, 1.15-hypot(river+1.71, (z-19.5)*.46)+.21*fault)
		bank = max(bank, 1.25-hypot(river-2.64, (z-13.7)*.59)+.26*fault)
		if z > 57 {
			bank += s(57, 66, z) * 8
		}
		heat := s(.43, -.29, bank)
		crust := .87 + .34*crag(x*.83, z*.69, 6, .47) + .39*rough(x*.43, z*.41)
		h := .033*z + max(.067, crust)*(1-heat)*s(-.42, .95, bank)
		h += .14*safe(bank) + .054*fault
		h += max(0., 10.1-.61*hypot(x-15, z-52)) + max(0., 15.1-.41*hypot(x+31, z-73))
		h += max(0., 23.1-.61*hypot(x-9, z-139))
		h += s(33, 84, z) * (6.4*crag(.076*x, .063*z, 6, .54) + 3.51*noise(.11*x, .082*z))
		return h, heat
	}
	v.paint = func(p patch) V {
		glint := .23 + .64*safe(p.n.y) + .46*safe(p.n.x)
		rock := rgb(0x0b1117).mix(rgb(0x4d4743), glint*.41)
		glow := bell((p.x-center(p.z))*.28) * (.8 + .45*p.n.y)
		return V{rock.x*glint + 67*glow, rock.y*glint + 9*glow, p.mat}
	}
	crust := bark()
	v.customAir = func(f *film, c V, u, v, d float64) V {
		if d > 1e5 {
			return c
		}
		X, Y, Z := f.eye.x+d*u, f.eye.y+d*v, f.eye.z+d
		t := f.t
		along := X - center(Z)
		material := c.z
		q, b := crust.sample(.132*(X+.38*Z), .194*(Z-.61*Y), d*.19/f.focus)
		c = V{c.x, c.y, 1.03 * c.y}.scale(max(.31, .91+.37*q+.11*b))
		if material < .93 {
			cinder := noise(6.9*X+7.6*Y, 6.8*Z)
			luster := pow4(clamp(.19 + .43*b + .23*q + .24*cinder))
			local := bell(.19 * along)
			c = c.scale(1+.29*cinder).plus(V{134, 58, 41}, luster*local)
			incision := s(.09, .004, abs(.51*q+.61*b+.33*noise(2.6*Y, Z*1.8)))
			vein := s(.19, .77, cinder+.27*noise(X+.47*t, Z*1.71))
			c = c.plus(V{236, 39, 1}, incision*vein*local)
		}
		if material > .002 {
			// A laminar core moves fastest. Warped fronts tear apart the skin.
			vel := 1.24 - .41*sq(along*.29)
			z := Z + vel*(5.47*t)
			a, b := crust.sample(along*.14+noise(z*.41, .23*X)*.06, z*.093, d*.11/f.focus)
			r, s0 := crust.sample(along*.37+.026*b, z*.24+.043*a, d*.275/f.focus)
			convex := rough(along*1.22+.26*b, .59*z+.16*a)
			lava := s(.62, -.18, abs(convex)+.16*b+.21*r)
			melt := clamp(.79*lava + .21*a + .28*s0 + .24)
			red := rgb(0x2d0b12).mix(rgb(0xe42804), s(.01, .64, melt))
			bright := V{409, 107, 3}.mix(V{457, 254, 64}, s(.58, 1., melt))
			red = red.mix(bright, s(.28, .69, melt))
			red = red.plus(V{281, 117, 19}, pow8(clamp(1.11-abs(r+.36*b)))*.64)
			c = c.mix(red, material)
		}
		air := fogFactor(.0087 * d)
		hue := rgb(0xa74330).mix(rgb(0x453342), s(4., 19., Y))
		c = c.mix(hue, air*.74)
		return c.plus(V{124, 23, 2}, .41*bell((X-center(Z))*.23)*s(12, 43, d))
	}
	v.after = func(f *film) {
		t := f.t
		for i, p := range []V{{center(19.1), .81, 19.1}, {center(29.1), 1.06, 29.1}, {center(12.1) - .61, .52, 12.1}} {
			for j := 0; j < 2977; j++ {
				n := j*11 + i*771
				age := frac(t-.26*float64(i)-.071+.045*index(n)) * 6.
				if age > 2.64 {
					continue
				}
				speed := 2.91 + 8.64*pow4(rng(n+1))
				h := age * (speed - 4.91*age)
				if h < 0 {
					continue
				}
				dv := V{age * 2.81 * index(n+2), h, age * 2.2 * index(n+3)}
				pos := p.add(dv)
				size := .012 + .087*pow8(rng(n+4))
				glow := V{517, 177, 21}.mix(V{217, 39, 2}, s(.51, 1.74, age))
				f.puff(pos, size, size*1.26, glow, .95)
				f.puff(pos, size*2.89, size*2.92, V{403, 53, 5}, .091)
			}
		}
		for j := 0; j < 698; j++ {
			k := j*7 + 93
			age := frac(t*.73 + rng(k))
			z := 16 + 52*rng(k+1)
			x := center(z) + 3.4*index(k+2) - age*4
			y := z*.037 + age*(5.14+6.91*rng(k+3))
			r := (1.71 + age*2.08) * (.54 + .51*rng(k+4))
			f.puff(V{x, y, z}, r*1.38, r, V{145, 53, 48}.mix(rgb(0x2d2133), s(.08, .71, age)), .164*s(0., .069, age)*s(1., .36, age))
		}
		// The hot layer just above the melt bends the view of the far bank.
		if f.state == nil {
			f.state = make([]V, f.w*f.h)
		}
		original := f.state.([]V)
		copy(original, f.img)
		for y := 0; y < f.h*3/4; y++ {
			v := float64(y) / float64(f.h)
			for x := 0; x < f.w; x++ {
				p := float64(x) / float64(f.w)
				heat := bell((p-.48)/.28) * bell((v-.36)/.29)
				if heat < .18 {
					continue
				}
				a := noise(p*54.+t*3.5, v*34.+t*22.54)
				b := noise(p*46.+t*6., v*28.+t*15.6)
				ix := clampI(x+int(a*heat*f.focus*.0048), 0, f.w-1)
				iy := clampI(y+int(b*heat*f.focus*.0031), 0, f.h-1)
				f.img[y*f.w+x] = original[iy*f.w+ix]
			}
		}
		for j := 0; j < 1620; j++ {
			k := j*8 + 813
			age := frac(t*1.31 + rng(k))
			z := 8.4 + 28*rng(k+1)
			x := center(z) + 2.37*index(k+2) - age*3.42 + .57*sin(11*age+float64(k))
			y := .033*z + age*(1.18+7.21*rng(k+3))
			f.puff(V{x, y, z}, .009, .019, V{459, 147, 17}, .9*s(1., .24, age))
		}
	}
}
