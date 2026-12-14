package main

func (f *film) quad(a, b, c, d, pigment V) {
	f.triGrad(a, b, c, pigment, pigment, pigment)
	f.triGrad(a, c, d, pigment, pigment, pigment)
}
func (f *film) box(p V, w, h, d float64, color V) {
	// Centered in x at the front bottom edge.
	a, b := p.plus(V{1, 0, 0}, -w*.5), p.plus(V{1, 0, 0}, w*.5)
	c, e := b.add(V{0, 0, d}), a.add(V{0, 0, d})
	u := V{0, h, 0}
	f.quad(a, b, b.add(u), a.add(u), color)
	f.quad(a, e, e.add(u), a.add(u), color.mul(V{1.42, 1.16, .85}))
	f.quad(b, c, c.add(u), b.add(u), color.mul(V{.57, .54, .65}))
	f.quad(c, e, e.add(u), c.add(u), color.scale(.69))
	f.quad(a.add(u), b.add(u), c.add(u), e.add(u), color.scale(1.2))
	f.quad(a, b, c, e, color.scale(.46))
}
func (f *film) taper(p V, r0, r1, h float64, n int, color V) {
	point := func(k int, r, h float64) V {
		a := tau * float64(k) / float64(n)
		return V{p.x + r*cos(a), p.y + h, p.z + r*sin(a)}
	}
	for i := 0; i < n; i++ {
		x := (float64(i) + .5) * tau / float64(n)
		c := color.scale(.57 + .48*safe(-cos(x)-.16*sin(x)))
		a, b := point(i, r0, 0), point(i+1, r0, 0)
		d, e := point(i, r1, h), point(i+1, r1, h)
		f.quad(a, b, e, d, c)
		f.tri(d, e, p.add(V{0, h, 0}), color)
	}
}

// Wide, slightly rising eaves with tile caps and inset rafters.
func (f *film) temple(p V, W, D float64, N int) {
	dark := rgb(0x301721)
	red := rgb(0x722115)
	gold := rgb(0xce8734)
	white := rgb(0xc0987e)
	lift := 2.06
	f.box(p.add(V{0, -2, 0}), W, 2, D, rgb(0x726051))
	for k := 0; k < N; k++ {
		y := p.y + float64(k)*lift
		hue := white
		if k == N-1 {
			hue = rgb(0x822216)
		}
		origin := V{p.x, y, p.z}
		f.box(origin, W, lift, D, hue)
		f.box(origin.add(V{0, lift - .36, -.07}), W+.17, .37, D+.12, dark)
		f.box(origin.add(V{0, lift - .28, -.13}), W+.24, .105, D+.19, gold)
		f.box(origin.add(V{0, lift - .14, -.33}), W+.76, .17, D+.5, red)
		bays := int(W / 1.37)
		for i := 0; i < bays; i++ {
			u := p.x + W*((float64(i)+.5)/float64(bays)-.5)
			t := V{u, y + .43, p.z - .048}
			f.box(t, .84, 1.29, .12, dark)
			f.box(t.add(V{0, -.13, -.061}), 1.04, .137, .16, red)
			f.box(t.add(V{0, .93, -.061}), 1.09, .162, .16, red)
			bright := rgb(0x4a2725)
			if rng(i*87+k*27+int(W*6)) > .49 {
				bright = V{341, 172, 45}.scale(.91 + .11*sin(21*f.t+float64(i*31+k)))
			}
			f.box(t.add(V{0, .13, -.017}), .63, .7, .02, bright)
			for _, x := range []float64{-.114, .114} {
				f.box(t.add(V{x, .11, -.029}), .046, .73, .032, dark)
			}
			f.box(t.add(V{0, .61, -.036}), .73, .06, .04, dark)
			f.box(t.add(V{.58, -.19, -.122}), .126, 1.63, .14, red)
			f.box(t.add(V{.58, 1.12, -.166}), .32, .11, .165, gold)
		}
		// Timber balconies with raised handrails.
		if k > 0 {
			f.box(origin.add(V{0, -.03, -.81}), W+.71, .18, .89, dark)
			f.box(origin.add(V{0, .6, -.83}), W+.67, .106, .12, red)
			for j := 0; j <= bays*4; j++ {
				f.box(origin.add(V{(W + .54) * (float64(j)/float64(bays*4) - .5), .12, -.8}), .067, .57, .083, dark)
			}
		}
		for z := .71; z < D-.39; z += 1.36 {
			f.box(origin.add(V{-W * .5, .41, z}), .12, 1.27, .84, dark)
			f.box(origin.add(V{-W*.5 - .06, .57, z + .08}), .1, .83, .64, rgb(0xb76129))
		}
	}
	eaves := p.add(V{0, lift * float64(N), 0})
	f.box(eaves.add(V{0, 0, -.6}), W+1.46, .25, D+1.13, dark)
	middle := eaves.add(V{0, .21, D * .5})
	under := rgb(0x1f1c25)
	tile := rgb(0x5f4234)
	roof := func(cx V, base, depth, height float64) {
		for k := 0; k < 4; k++ {
			x1, z1 := 1., 1.
			x2, z2 := -1., 1.
			if k == 1 {
				x1, z1, x2, z2 = -1, 1, -1, -1
			}
			if k == 2 {
				x1, z1, x2, z2 = -1, -1, 1, -1
			}
			if k == 3 {
				x1, z1, x2, z2 = 1, -1, 1, 1
			}
			edge := func(u, v float64) V {
				x, z := mix(x1, x2, u), mix(z1, z2, u)
				return cx.add(V{x * mix(base, base*.33, v), height*(.74*v*v+.26*v) + .39*pow4(u*2-1)*(1-v), z * mix(depth, .09, v)})
			}
			n := int(base * 13)
			for j := 0; j < n; j++ {
				u0, u1 := float64(j)/float64(n), float64(j+1)/float64(n)
				c := tile.scale(.73 + .27*rng(j*9+121))
				if k == 1 {
					c = gold.scale(.89 + .18*rng(j*7+101))
				}
				for q := 0; q < 4; q++ {
					v0, v1 := float64(q)/4, float64(q+1)/4
					f.quad(edge(u0, v0), edge(u1, v0), edge(u1, v1), edge(u0, v1), c.scale(1+v0*.44))
				}
				foot := edge(u0, 0)
				next := edge(u1, 0)
				f.quad(foot, next, next.add(V{0, -.19, 0}), foot.add(V{0, -.19, 0}), under)
				f.stem(foot, next, .035, .035, gold)
				if j%3 == 0 {
					f.stem(foot.add(V{0, -.11, 0}), foot.add(V{0, -.32, 0}), .057, .037, red)
				}
			}
			f.stem(edge(0, 0), edge(0, 1), .098, .063, gold)
		}
		f.box(cx.add(V{0, height, -.12}), base*.79, .11, .24, gold)
		for _, side := range []float64{-1, 1} {
			root := cx.add(V{base * .36 * side, height, 0})
			f.taper(root, .1, .013, .48, 7, gold)
		}
	}
	roof(middle, W*.5+1., D*.5+1.12, .27*W)
	crown := middle.add(V{0, W * .27, 0})
	f.taper(crown, .25, .17, .38, 10, red)
	f.taper(crown.add(V{0, .38, 0}), .26, .045, .91, 9, gold)
}
