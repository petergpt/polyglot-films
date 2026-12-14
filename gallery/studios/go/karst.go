package main

import "math"

// 1. The river turns between ribs of limestone. A bank of fog travels
// through the gap beneath the largest pillar, then the swifts come through.
func karst(v *world) {
	v.skyTop = rgb(0x5589a3)
	v.skyLow = rgb(0xffb178)
	v.haze = rgb(0x5d9bad)
	v.cloud = rgb(0x8f8ea0)
	v.cloudLit = rgb(0xffdba8)
	v.sunlight = rgb(0xffba76)
	v.deep = rgb(0x103941)
	v.shallow = rgb(0x226557)
	v.sunRadius = .018
	v.bearing = V{.106, .214, 1}
	v.stratus = .505
	v.wind = .024
	v.wave = .64
	v.flow = .79
	v.vignette = .32
	v.bloom = .155
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{mix(-2.3, 4.1, t), mix(4.5, 10.1, t) + .44*sin(pi*t), mix(.2, 16.8, t)}, .056-.082*t, .613-.016*t, .735+.026*t)
		f.sun.y += .008 * t
	}
	type column struct{ x, z, r, h, a float64 }
	outcrops := []column{
		{-19, 14, 10, 28, 1.1}, {-14, 22, 6.5, 11, 1.28}, {20, 20, 11, 20, 1.2}, {24, 12, 9.5, 26, .9},
		{34, 35, 14, 27, .72}, {-26, 41, 13.5, 23, .89}, {-19, 46, 8.3, 14, .83},
		{-15, 71, 11, 31, 1.15}, {-20, 75, 10, 35, 1.12}, {-26, 71, 9, 25, .73}, {-17, 62, 8.3, 20, 1.05}, {-9, 67, 7.4, 8, 1},
		{25, 80, 11, 27, .88}, {34, 79, 17.3, 31, 1.14}, {38, 62, 12, 14, 1.6}, {17.4, 70, 6.5, 12.5, 1.3},
		{-1, 108, 11, 26, 1}, {-9, 123, 12, 28, .92}, {-32, 106, 17, 30, 1.34},
		{44, 127, 18, 35, 1.2}, {58, 118, 24, 45, .9}, {73, 109, 18, 33, 1},
		{-68, 119, 20, 52, 1.2}, {-45, 161, 25, 40, 1.15}, {-32, 143, 12, 29, 1},
		{4, 150, 12, 26, .83}, {24, 172, 12, 21, 1.15}, {-18, 183, 27, 45, 1.51},
	}
	for i := 0; i < 115; i++ {
		a := 530*rng(i*4+4) + 152
		outcrops = append(outcrops, column{a * index(i*4+3) * .79, a, 11 + 25*rng(i*4+5), 21 + 58*rng(i*4+6), 1 + .43*index(i+156)})
	}
	const bins = 96
	var nearby [bins][]column
	for i := range nearby {
		for _, c := range outcrops {
			if abs(c.z-(float64(i)+.5)*7) < c.r*c.a*1.7+6 {
				nearby[i] = append(nearby[i], c)
			}
		}
	}
	v.height = func(x, z, dx float64) (float64, float64) {
		X := x + 1.18*rough(x*.146, z*.124)
		Z := z + .85*rough(z*.179-21, x*.143)
		h := -4.8
		for _, c := range nearby[min(bins-1, int(z/7))] {
			if abs(X-c.x) > c.r*1.65 {
				continue
			}
			r2 := (sq(X-c.x) + sq((Z-c.z)/c.a)) / (c.r * c.r)
			if r2 > 2.1 {
				continue
			}
			a := max(0., 1-r2*.49)
			elevation := c.h*s(.035, .86, a)*(1-.39*r2) + 1.1*a - 3.1
			h = smoothmax(h, elevation, 2.1)
		}
		if h < -3.05 {
			return -4.7 + 1.4*noise(x*.071, z*.082), 0
		}
		uplift := crag(x*.38, z*.36, 6, .51)
		plant := rough(1.9*x, 2.13*z) + .15*rough(12.8*x, 12.2*z)
		h += 1.35*uplift + .21*plant + .17*noise(z*3, x*2.6)
		h += .09*abs(rough(x*6.2, z*5.95)) + .37*noise(.77*x+3, .87*z)
		return h, plant
	}
	v.paint = func(p patch) V {
		if p.h < -.5 {
			return rgb(0x154b51)
		}
		vein := rough(.83*p.x+.23*p.z, p.h*1.44+.34*p.z+.67*noise(.42*p.x, .59*p.z))
		zone := rough(.42*p.x+.98*p.z, p.h*.072)
		lichen := s(-.55, .91, p.n.y*.91+.33*p.mat+zone*.28+.13*vein-.28)
		stone := rgb(0x937f72).mix(rgb(0xeddfb7), clamp(.59+.37*vein+.21*zone))
		grove := rgb(0x214c3e).mix(rgb(0xb2ba52), clamp(.39+.24*p.mat+.18*vein+.13*zone))
		albedo := stone.mix(grove, lichen)
		ao := p.occlusion
		shade := V{.128, .227, .259}.scale(.58 + .51*ao + .22*p.n.y + .1*p.curve)
		rim := s(.24, .82, p.n.y) * s(-.3, .91, p.mat)
		direct := (.13 + .95*p.sun + .29*rim) * p.shadow
		return albedo.mul(shade.plus(V{1.24, .88, .43}, direct)).plus(V{9, 18, 21}, ao)
	}
	cliff, leaf := bark(), canopy()
	v.before = func(f *film) {
		for y := 0; y < f.h; y++ {
			v := (f.horizon - float64(y) - .5) / f.focus
			for x := 0; x < f.w; x++ {
				i := y*f.w + x
				d := float64(f.dep[i])
				if d > 224 {
					continue
				}
				u := (float64(x)+.5-.5*float64(f.w))/f.focus + f.pan
				X, Y, Z := f.eye.x+d*u, f.eye.y+d*v, f.eye.z+d
				if Y < -.1 {
					continue
				}
				tx, ty := .079*(X+.73*Z), .079*(.44*Z-Y)
				footprint := d / f.focus * .08
				a, b := cliff.sample(tx, ty, footprint)
				l, k := leaf.sample(tx*1.19+1.397, ty*1.41-.61, footprint*1.4)
				c := f.img[i]
				green := s(-.77, .42, b+.45*k+.36*noise(X*.83+Z*.47, Y*.35))
				rock := c.mul(V{1.05, .98, 1.07}).gain(8 + 1.9*b).scale(max(.21, 1+.34*a))
				tree := c.mul(V{.66, .87, .59}).scale(max(.16, .83+.52*l+.17*b+.16*k)).plus(V{37, 32, 11}, safe(l+.48*k)*.23)
				f.img[i] = rock.mix(tree, green)
			}
		}
		forest(f, leaf)
	}
	v.customAir = func(f *film, c V, u, v, d float64) V {
		radius := sq(u-f.sun.x) + sq(v-f.sun.y)
		glint := 1 / (1 + radius*11)
		if d < 1e5 {
			fog := f.haze.mix(f.skyLow, .086+.56*glint)
			c = c.mix(fog, fogFactor(d*.0071)).plus(f.sunlight, .145*glint*fogFactor(d*.021))
		}
		// Advected ribbons of low cloud, seen through multiple rows of karst.
		for j := 0; j < 3; j++ {
			z := 57. + float64(j)*43
			reach := z - f.eye.z
			if d < reach {
				break
			}
			X := u*reach + f.eye.x
			Y := f.eye.y + v*reach
			center := 4.8 + float64(j)*3.8
			thickness := 3.8 + float64(j)*1.7
			if abs(Y-center) > thickness*3 {
				continue
			}
			a, b := f.clouds.read(X*.009-f.t*.117+float64(j)*.21, Y*.022+.43-.016*f.t)
			cloud := clamp((.49 + a*.46 + b*.19)) * bell((Y-center+1.57*a+.93*b)/thickness)
			c = c.mix(rgb(0xd8e5d8).mix(rgb(0xffd19a), glint), .83*cloud)
		}
		// Sun between the peaks. Shaft boundaries shear slowly in the wind.
		if v < f.sun.y+.025 {
			a := (u - f.sun.x) / (.015 + f.sun.y - v)
			shafts := s(-.74, .86, noise(a*8.8+f.t*1.9, .51)+.48*noise(a*29+f.t*3, .19))
			fall := glint * .27 * shafts * fogFactor(.025*min(d, 150.)) * s(f.sun.y+.025, .016, v)
			c = c.plus(f.sunlight, fall)
		}
		return c
	}
	v.after = func(f *film) {
		for k := 0; k < 17; k++ {
			t := f.t
			D := 28 + 25*rng(k+381) + 11*t
			if k == 0 {
				D = 17 + 13*t
			}
			X := -23 + 44*t + 9*index(k+22)
			Y := 8.8 + 1.84*index(k+74) + 1.2*sin(kf(k)*3.26+t*5.7) + 2.5*t
			if k == 0 {
				X = -19 + 41*t
				Y = 8.1 + 2.1*math.Sin(t*6.9-1.5) + 2.1*t
			}
			f.seabird(V{X, Y, D + 3.3}, .38+.24*rng(k+543), t*50.4+4.8*kf(k), -.29-.3*sin(7*t+kf(k)*3.12), rgb(0x0b1718))
		}
	}
}
func kf(k int) float64 { return float64(k) }
