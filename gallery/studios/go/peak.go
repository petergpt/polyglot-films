package main

import "math"

// 5. First direct sun strikes the summit and races down the eastern face.
// The land stores three light-independent attributes for the advancing terminator.
func summitLight(v *world) {
	v.water = false
	v.bearing = V{-1.54, .51, 1}
	v.far = 685
	v.offset = 28
	v.radius = .99
	v.vignette = .271
	v.contrast = 1.071
	v.bloom = .135
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{-7. + 16.2*t, 27.6 + 5.9*t, .72 + 11.41*t}, .027-.116*t, .608-.029*t, .792+.056*sin(t*pi*.73))
	}
	type mountain struct{ x, z, h, sx, sz, aspect float64 }
	summits := []mountain{
		{-14, 118, 66, 1.14, 1.32, -.62}, {-4, 127, 53, .67, 1.52, .52}, {-32, 124, 50, .81, 1.13, -1.04},
		{-17, 107, 44, 1.36, 1.28, -.54}, {-7, 103, 39, 1.15, .84, -.4}, {6, 113, 37, 1.37, .94, .46},
		{-43, 136, 44, .62, 1.45, 1.84}, {-67, 127, 48, .98, .84, .64},
		{36, 157, 55, .78, 1.31, .93}, {52, 139, 48, .98, 1.31, -.31}, {67, 138, 59, .83, .87, 1.55},
		{49, 109, 38, .82, 1.3, 2.45}, {76, 166, 71, .71, 1.14, 1.16},
		{-70, 81, 52, 1.34, .85, -.72}, {-34, 58, 32, .86, .76, 1.1}, {-26, 45, 24, .9, 1.03, 1.15},
		{36, 67, 35, 1.28, .65, .39}, {28, 39, 24, .76, .94, -.15}, {16, 24, 25, .82, .53, 1.97},
		{-15, 28, 26, 1.2, 1.12, .85}, {4, 19, 21, .58, .91, .7},
	}
	for i := 0; i < 108; i++ {
		z := 177 + 501*rng(i*6+10)
		summits = append(summits, mountain{z * .85 * index(i*6+11), z, 34 + z*.099 + 18*index(i*6+12), .54 + .59*rng(i*6+13), .72 + .41*rng(i*6+14), tau * rng(i*6+15)})
	}
	type buttress struct{ x, z, h, sx, sz, s, c, wide float64 }
	var strata [144][]buttress
	for _, a := range summits {
		sn, cs := math.Sincos(a.aspect)
		b := buttress{a.x, a.z, a.h, a.sx, a.sz, sn, cs, a.h * 1.6}
		for i := range strata {
			if abs(float64(i)*5-a.z) < 1.54*a.h+5 {
				strata[i] = append(strata[i], b)
			}
		}
	}
	v.height = func(x, z, dx float64) (float64, float64) {
		base := 3. + 2.56*rough(x*.023, z*.025)
		X, Z := x+2.64*rough(x*.044, z*.035), z+2.38*rough(z*.036, x*.047+14)
		for _, p := range strata[int(z/5)] {
			if abs(p.x-X) > p.wide {
				continue
			}
			u, q := X-p.x, Z-p.z
			a, b := (u*p.c+q*p.s)*p.sx, (q*p.c-u*p.s)*p.sz
			face := max(.87*a+.22*b, -.91*a+.29*b, .48*a-.93*b, -.55*a-.84*b, 1.13*b)
			base = max(base, p.h-face)
		}
		r := crag(.158*X, .144*Z, 7, .54)
		strata := rough(x*.81, z*.27)
		return base + 1.58*r + .165*strata + .114*crag(x*1.27, z*.51, 5, .52), r
	}
	v.paint = func(p patch) V {
		// Snow remains on ledges and in shaded gullies, with exposed rock
		// along steep faces. Near-vertical grain varies with uplift.
		grit := rough(p.x*.81+.76*p.z, p.h*.46+.17*p.x)
		snow := s(.47, .88, p.n.y+.17*noise(p.x*.2, p.z*.28)+.09*grit-.14*p.mat+.0051*(p.h-26))
		sunlight := clamp(.034 + (.96*safe(-p.n.x*.98+.27*p.n.y+.08*p.n.z)+.09)*(.37+.63*p.shadow))
		rock := clamp(.13 + .71*p.occlusion + .17*grit + .18*p.curve)
		return V{sunlight, snow, rock}
	}
	v.customSky = func(f *film, u, v float64) V {
		t := f.t
		upper := rgb(0x101432).mix(rgb(0x365f90), s(.033, .99, t))
		lower := rgb(0x935770).mix(rgb(0xffb392), s(0., .67, t))
		q := v + .11*u
		hue := lower.mix(upper, s(.07+.13*t, .52+.07*t, q))
		c, b := f.clouds.read(.16*u-.19*t+.131, .77*v+.017*t)
		a := s(-.23, .68, c+.39*b) * s(.44, .18, v)
		cloud := rgb(0xb04869).mix(rgb(0xffb496), s(.11, .66, t))
		return hue.mix(cloud, .71*a).plus(V{106, 71, 40}, bell((u+.61)*2.42)*t)
	}
	rockDetail := bark()
	v.customAir = func(f *film, c V, u, v, d float64) V {
		t := f.t
		if d < 1e5 {
			X, Y, Z := f.eye.x+u*d, f.eye.y+v*d, f.eye.z+d
			sweep := 64. - 45*s(-.03, 1.14, t) + .117*X - .026*Z
			hit := s(sweep-1.12, sweep+1.73, Y)
			relief, breaks := rockDetail.sample(.056*(X+.53*Z), .046*(Y+.38*X-.22*Z), .061*d/f.focus)
			u0 := X + .67*Z + .07*Y
			v0 := Y - .19*X - .27*Z
			gouge := rough(3.8*u0+.95*relief, 3.7*v0+.73*breaks)
			crack := s(.25, .008, abs(gouge+.64*relief))
			salt := relief + .49*breaks + .7*gouge - .52*crack
			snow := s(.23, .86, c.y+.19*breaks+.113*salt)
			texture := c.z * max(.23, .92+.23*salt)
			ambient := rgb(0x131c34).mix(rgb(0x6881ae), snow)
			ambient = ambient.scale((.57 + .29*t) * (.55 + .64*texture))
			warm := rgb(0xff4862).mix(rgb(0xffb159), s(.057, .856, t))
			glint := rgb(0xff8986).mix(rgb(0xffefcc), s(.15, .91, t))
			direct := warm.mix(glint, snow).scale((.38 + .73*snow) * (.062 + 1.18*c.x) * (.37 + .75*texture))
			c = ambient.plus(direct, hit).scale(clamp(1.04+.23*gouge-.22*crack)+.21*safe(gouge)).plus(V{78, 32, 13}, hit*clamp(c.x*1.73))
			far := rgb(0x6e607b).mix(rgb(0xf6aa8c), s(.05, .93, t))
			c = c.mix(far, fogFactor(d*.00257)*.89)
		}
		// Fast-moving cloud decks at three heights and distances.
		for j := 0; j < 3; j++ {
			z := 56 + 56*float64(j) - f.eye.z
			y := f.eye.y + v*z
			if d < z || y > 38+float64(j)*4 {
				continue
			}
			a, b := f.clouds.read((u*z+f.eye.x)*.005-.275*t+.19*float64(j), y*.022+.14+.011*t)
			mid := 23 + float64(j)*4
			opacity := s(-.76, .57, a+.22*b+.47) * bell((y-mid+2.4*a)/6.35)
			mist := rgb(0x596789).mix(rgb(0xfda58b), s(.47, 1.33, t-.25*u+.23*a))
			c = c.mix(mist, .94*opacity)
		}
		return c
	}
	v.after = func(f *film) {
		for i := 0; i < 2700; i++ {
			x := float64(f.w)*rng(i*3+4) - f.t*.044*f.focus
			y := float64(f.h)*.49*rng(i*3+5) + f.t*.056*f.focus
			r := (.48 + .71*pow8(rng(i*3+6))) * f.focus / 760
			f.speck(x, y, 800, max(.85, r), max(.85, r), V{173, 196, 255}, .81*s(.54, .01, f.t)*s(.48, .09, y/float64(f.h))*rng(i*3+6))
		}
	}
}
