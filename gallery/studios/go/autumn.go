package main

import "sort"

// 10. One leaf separates from a low branch and touches a sheltered tarn.
// Separate passes put the canopy, the boat and the leaf into the water.
func autumn(v *world) {
	v.bearing = V{.21, .103, 1}
	v.skyLow = rgb(0xffecba)
	v.skyTop = rgb(0x658d9c)
	v.haze = rgb(0xf6c678)
	v.sunlight = rgb(0xffda73)
	v.far = 231
	v.offset = 13
	v.radius = .914
	v.stratus = .39
	v.sunRadius = .022
	v.wave = .41
	v.mirror = 1.1
	v.deep = rgb(0x22252a)
	v.shallow = rgb(0x685233)
	v.exposure = .926
	v.bloom = .145
	v.contrast = 1.052
	v.vignette = .23
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{-.61 + .85*t, 1.68 - .53*t, .21 + .89*t}, .066-.057*t, .531-.102*s(.42, .84, t), .704+.069*t)
	}
	v.height = func(x, z, dx float64) (float64, float64) {
		shore := 27. + 5.23*sin(x*.36) + 2.18*noise(.34*x, .14*z) + 6.5*bell((x-5.)/5)
		edge := z - shore
		hill := s(.14, 48, edge) * (8.4 + 2.41*rough(x*.069, z*.052))
		trees := s(1.81, 14.82, edge) * (.51 + .43*rough(x*.34, z*.26))
		ground := -2. + 2.3*s(-3.3, 1.1, edge) + s(-8., .7, edge)*.36*noise(x*.79, z*.66)
		if z > 73 {
			return 12.5 + 4.1*noise(x*.048, z*.04) + 1.75*rough(x*.17, z*.16), 0
		}
		return ground + trees + hill, edge
	}
	leaf := canopy()
	fallPalette := func(x, z, h float64) V {
		shade := rough(x*.26+1.21, z*.24) + .54*noise(x*.64+h*.44, z*.76)
		c := rgb(0x372121).mix(rgb(0x971f11), s(-1.02, .08, shade))
		c = c.mix(rgb(0xf5670d), s(-.1, .61, shade))
		c = c.mix(rgb(0xffca38), s(.58, 1.37, shade))
		c = c.mix(rgb(0x1d3727), s(.54, .91, noise(x*.134, z*.257)))
		return c
	}
	v.paint = func(p patch) V {
		if p.h <= .21 {
			return rgb(0x4e352a)
		}
		c := fallPalette(p.x, p.z, p.h)
		return c.scale(.69+.24*p.occlusion+.6*p.sun+.16*p.curve).plus(V{22, 11, 5}, p.n.y)
	}
	v.customAir = func(f *film, c V, u, v, d float64) V {
		glow := 1 / (1 + sq((u-.19)*2.75) + sq((v-.12)*3.41))
		if d > 20.4 && d < 192 {
			x, y, z := f.eye.x+u*d, f.eye.y+v*d, f.eye.z+d
			if f.reflected {
				y -= 2 * f.eye.y
			}
			a, b := leaf.sample(.137*(x+.41*z), .126*(y+.19*z), .148*d/f.focus)
			c = c.scale(max(.53, 1.02+.17*a+.095*b))
			haze := fogFactor(.0047*d + .024*safe(d-38))
			c = c.mix(rgb(0xffdd9e), haze*glow+.54*haze*(1-glow))
			bank := bell(y*.77) * (.51 + .13*noise(x*.41-1.8*f.t, y*.91))
			c = c.mix(rgb(0xf7d48d), bank*.75)
		}
		return c.plus(V{159, 106, 42}, glow*glow*.42*s(4., 37., d))
	}
	arc := func(t float64) V {
		u := s(.13, .812, t)
		return V{-1.24 + 1.49*u + .61*sin(u*tau*1.53)*sin(pi*u) + .29*safe(t-.812), 2.44*(1-u) + .047 + .39*sin(5*pi*u)*sin(pi*u)*.43, 6.29 - .86*u + .31*sin(8*u)}
	}
	v.customWater = func(f *film, c, tint V, X, Z, D, depth float64) V {
		age := (f.t - .783) * 6
		if age > 0 {
			impact := arc(.783)
			r := hypot(X-impact.x, Z-impact.z)
			phase := r - age*.964
			m := s(.089, -.018, phase) * s(-.74, -.28, phase) * s(1.61, .35, age)
			a := sin(phase * 49)
			c = c.scale(1+.26*m*a).plus(V{159, 118, 52}, m*pow8(safe(a)))
		}
		return c
	}
	objects := func(f *film) {
		t := f.t
		f.autumnGrove(leaf, fallPalette)
		f.rowboat(V{4.78 - .76*t, .124 + .039*sin(t*7), 15.54 + .23*sin(5.3*t)}, .651+.19*sin(t*3.7))
		// A branching limb enters from the near bank.
		path := func(t float64) V { return V{-5.38 + 4.91*t, 2.36 + .81*sin(t*2.8) + .17*sin(7.1*t), 5.4 + .72*t} }
		for i := 0; i < 25; i++ {
			u := float64(i) / 25
			f.stem(path(u), path(u+.04), .165*sq(1-u)+.01, .165*sq(.96-u)+.008, rgb(0x31191a))
		}
		for i := 0; i < 32; i++ {
			n := i*13 + 145
			u := .12 + .876*rng(n)
			base := path(u)
			end := base.add(V{index(n+1) * .91, .58 * index(n+2), 1.34 * index(n+3)})
			f.stem(base, end, .031, .008, rgb(0x291519))
			for j := 0; j < 12; j++ {
				k := n*127 + j*19
				p := end.add(V{.39 * index(k+1), .326 * index(k+2), .44 * index(k+3)})
				wave := .11 * sin(11*t+p.x*4.41+1.91*p.z)
				p.x += wave * .49
				f.stem(end, p, .009, .003, rgb(0x4d2614))
				col := rgb(0xb32d0c).mix(rgb(0xffbe22), rng(k+7))
				f.maple(p, .113+.189*rng(k+9), index(k)*1.94+wave, -.63+1.72*index(k+11)+wave, .3*index(k+12), col, false)
			}
		}
		end := path(1.)
		for i := 0; i < 11; i++ {
			p := end.add(V{.19 * index(i*3+4), .19 * index(i*3+5), .31 * index(i*3+6)})
			f.stem(end, p, .008, .003, rgb(0x32111a))
			f.maple(p, .078+.125*rng(i*3+7), index(i+3)*1.91+.17*sin(13*t), .64, 0, rgb(0xdb6311), false)
		}
		stem := arc(.0)
		f.stem(path(.84), stem, .014, .0035, rgb(0x4d1c0a))
		for k := 0; k < 42; k++ {
			seed := k*5 + 39
			x := 11.5*index(seed) + 1.14*t + .71*sin(11*t+float64(k))
			z := 7.14 + 14.41*rng(seed+2)
			y := max(.027, 7*rng(seed+1)-t*(3.47+2.16*rng(seed+4)))
			turn := -pi * .5
			if y > .03 {
				turn = sin(11.3*t + float64(k)*2.71)
			}
			f.maple(V{x, y, z}, .058+.14*rng(seed+3), float64(k)+2.61*t, turn, .16, V{241, 86, 11}, false)
		}
		u := s(.13, .804, t)
		angle := .24 + u*4.37 + .32*sin(u*11)
		turn := mix(.33+.61*sin(9.71*u), -pi*.5, s(.84, 1, u))
		f.maple(arc(t), .562, angle, turn, .44*sin(10*u)*sin(u*pi), V{255, 43, 5}, true)
	}
	v.before = objects
	v.mirrorObjects = objects
}

// Serrated palmate lobes, folded along the veins.
func (f *film) maple(p V, R, spin, roll, skew float64, pigment V, hero bool) {
	u := V{cos(spin), sin(spin) * cos(roll), sin(spin) * sin(roll)}
	v := V{sin(spin), -cos(spin) * cos(roll), -cos(spin) * sin(roll)}
	normal := u.cross(v)
	point := func(x, y, h float64) V { return p.plus(u, R*x).plus(v, R*y).plus(normal, R*(h+skew*x)) }
	hub := point(0, .15, 0)
	if hero {
		f.stem(p, hub, .008, .006, rgb(0x971707))
	}
	for j := -2; j <= 2; j++ {
		q := float64(j) * .694
		size := .87 - .18*abs(float64(j))
		sx, sy := sin(q), cos(q)
		at := func(t, l float64) V { return point(size*t*sx+l*sy, .15+size*t*sy-l*sx, .13*t*t+.23*abs(l)) }
		n := 3
		if hero {
			n = 13
		}
		for i := 0; i < n; i++ {
			t, r := float64(i)/float64(n), float64(i+1)/float64(n)
			for _, side := range []float64{-1, 1} {
				width := func(k int, t float64) float64 {
					w := .263 * (.93 + .07*sin(t*14)) * sin(pi*mathRoot(t))
					if k%2 == 1 {
						w *= .66
					}
					return side * w * (size + .28)
				}
				a, b, c, d := at(t, 0), at(r, 0), at(r, width(i+1, r)), at(t, width(i, t))
				shade := pigment.scale((.82 + .16*side + .16*sy) * (.71 + .34*t))
				gold := shade.plus(V{36, 42, 6}, r)
				if hero {
					f.triGrad(a, b, c, shade, shade, gold)
					f.triGrad(a, c, d, shade, gold, gold)
					f.stem(a.add(V{0, 0, -.004}), b.add(V{0, 0, -.004}), .0031, .0027, V{245, 115, 21})
				} else {
					f.quad(a, b, c, d, shade)
				}
			}
		}
	}
}
func mathRoot(x float64) float64 { return sqrt(max(0, x)) }
func (f *film) rowboat(p V, angle float64) {
	point := func(x, z, y float64) V { return p.add(V{x*cos(angle) + z*sin(angle), y, z*cos(angle) - x*sin(angle)}) }
	hull := func(x, side, height float64) V {
		t := x / 2.31
		return point(x, side*(.53+.28*height)*(1-t*t), -.34+.59*height+.28*t*t)
	}
	for i := 0; i < 28; i++ {
		a, b := 4.62*float64(i)/28-2.31, 4.62*float64(i+1)/28-2.31
		for _, side := range []float64{-1, 1} {
			for j := 0; j < 4; j++ {
				u := float64(j) / 4
				c := rgb(0x591c0a).gain(14. * float64(j)).scale(.83 + .22*sin(a*1.31))
				f.quad(hull(a, side, u), hull(b, side, u), hull(b, side, u+.25), hull(a, side, u+.25), c)
			}
			f.stem(hull(a, side, 1), hull(b, side, 1), .035, .035, rgb(0xd19956))
			for j := 1; j < 4; j++ {
				u := float64(j) / 4
				f.stem(hull(a, side, u).add(V{0, 0, -.016}), hull(b, side, u).add(V{0, 0, -.016}), .008, .008, rgb(0x3b1d14))
			}
		}
		if i == 7 || i == 14 || i == 20 {
			f.quad(hull(a, -1, .86), hull(a, 1, .86), hull(b+.12, 1, .86), hull(b+.12, -1, .86), rgb(0x7b3b17))
		}
	}
	f.stem(point(-1.44, -.73, .29), point(1.23, 1.19, .53), .036, .054, rgb(0xd8a061))
	f.stem(point(-1.42, -.69, .32), point(-2.1, -1.23, .21), .055, .107, rgb(0x59201b))

}

type groveTree struct {
	p, c                   V
	height, breadth, phase float64
}

func (f *film) autumnGrove(leaf pyramid, palette func(float64, float64, float64) V) {
	var stand []groveTree
	if f.state == nil {
		for j := 0; j < 1290; j++ {
			n := j * 7
			x := index(n+78) * 33
			z := 23.2 + 42*rng(n+79)
			y := f.land.point(x, z)
			if y < .038 {
				continue
			}
			height := 1.23 + 4.26*rng(n+80)
			b := .22 + .25*rng(n+81)
			hue := palette(x, z, y+height).scale(.83 + .47*rng(n+82))
			stand = append(stand, groveTree{V{x, y - .14, z}, hue, height, height * b, rng(n + 83)})
		}
		sort.SliceStable(stand, func(i, j int) bool { return stand[i].p.z < stand[j].p.z })
		f.state = stand
	} else {
		stand = f.state.([]groveTree)
	}
	for k, tree := range stand {
		if tree.p.z > 43 && k%2 == 1 {
			continue
		}
		p := tree.p
		h := tree.height
		root := f.project(p)
		if root.x < -100 || root.x > float64(f.w)+100 {
			continue
		}
		top := p.add(V{.27 * h * (tree.phase - .5), .94 * h, .31})
		stem := rgb(0x2b1816)
		f.stem(p, top, .035*h, .008*h, stem)
		for j := 0; j < 5; j++ {
			n := k*91 + j*13
			q := .51 + .37*float64(j)/4
			width := tree.breadth * (.91 - .47*float64(j)/4)
			crown := p.mix(top, q).add(V{width * .83 * index(n+2), .107 * h * index(n+1), tree.breadth * index(n+4) * .71})
			f.stem(p.mix(top, .25), crown, .017*h, .006*h, stem)
			projected := f.project(crown)
			projected.x += f.focus * .089 * sin(tree.phase*13+f.t*8.75+tree.p.x) / projected.z
			radius := width * f.focus / projected.z
			if projected.x < -radius || projected.x > float64(f.w)+radius {
				continue
			}
			r := radius * .92
			if projected.y+r < 0 || projected.y-r >= float64(f.h) {
				continue
			}
			centerX, centerY := projected.x, projected.y
			phase := tree.phase + .17*float64(j)
			color := tree.c.scale(.61 + .45*float64(j)/4 + .17*index(n+5))
			for y := max(0, int(centerY-r)); y <= min(f.h-1, int(centerY+r)); y++ {
				v := (float64(y) + .5 - centerY) / r
				if f.reflected {
					v = -v
				}
				for x := max(0, int(centerX-radius)); x <= min(f.w-1, int(centerX+radius)); x++ {
					u := (float64(x) + .5 - centerX) / radius
					ink := 1 - u*u - v*v
					if ink < 0 {
						continue
					}
					i := y*f.w + x
					depth := float32(projected.z - .7*width*sqrt(ink))
					if f.dep[i] < depth {
						continue
					}
					a, b := leaf[0].read(phase+u*.047, phase*.61+v*.061)
					if ink < .35+.19*a-.28*b {
						continue
					}
					f.img[i] = color.scale(max(.13, .91+.27*u-.35*v+.37*a+.13*b)).plus(V{62, 35, 0}, safe(-v+.44*a)*.44)
					f.dep[i] = depth
				}
			}
		}
	}
}
