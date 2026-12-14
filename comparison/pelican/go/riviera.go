package main

import "math"

// Behind the road is a sequence of capes modelled in world coordinates.
// Their scale and distance change independently as the camera pans.
func terrain(i int, x float64) float64 {
	x += float64(i) * 26.2
	switch i {
	case 0:
		return (3+7.3*field(x*.053, 14.2)+3*field(x*.181, 13)+2.013*field(x*.413, 2))*gate(-2, -41, x) + 3.8*gate(26, 46, x)
	case 1:
		return (2.6 + 5.54*field(x*.132, 2) + 1.56*field(x*.42, 6)) * gate(34, 3, x)
	default:
		return (1.16 + 3.6*field(x*.164, 1) + .449*field(x*.713, 1)) * gate(47.4, 29, x)
	}
}
func islands() {
	for i, z := range []float64{-136, -85, -48} {
		top := [...]V{{230, 148, 139}, {168, 118, 137}, {95, 96, 127}}[i]
		low := [...]V{{249, 182, 145}, {226, 142, 128}, {158, 112, 123}}[i]
		for x := 0; x < W; x++ {
			dx := (float64(x) + .5 - centerX) / focal
			dz := forward.z + dx*right.z
			p := eye.x + travel + (z-eye.z)*(forward.x+dx*right.x)/dz
			h := terrain(i, p)
			if h <= .038 {
				continue
			}
			world := V{p - travel, 0, z}
			_, foot, _ := project(world)
			_, brow, _ := project(world.plus(Y, h))
			y0, y1 := max(0, int(brow+.5)), min(H, int(foot+.5))
			slope := clamp((h-terrain(i, p+.073))*11, 0, 1)
			root := top.to(V{255, 180, 128}, .224*slope)
			for y := y0; y < y1; y++ {
				u := (float64(y) - brow) / max(1, foot-brow)
				tint := root.to(low, smooth(u))
				if i == 2 {
					tint = tint.mul(.931 + .133*field(p*2+u*1.3, u*1.59))
				}
				put(3*(y*W+x), tint)
			}
		}
	}
	// A village on the farthest spit, with a handful of cypresses cutting
	// the roofline. Sun-facing planes carry a touch of the sea's gold.
	for i := 0; i < 64; i++ {
		x := -33 + float64(i)*.391
		if field(x*.37, 2.3) < .378 {
			continue
		}
		floor := terrain(2, x) - .134
		if floor <= .192 {
			continue
		}
		p := V{x - travel, floor, -48}
		h, w := .188+hash(601+i)*.355, .196+.326*hash(i*27+111)
		e := p.plus(Y, h)
		if i%6 == 0 {
			triangle(p.plus(X, -.122), p.plus(X, .126), p.plus(Y, h+.717), V{75, 89, 108})
		} else {
			poly(e.plus(X, -w), e.plus(X, w), p.plus(X, w), p.plus(X, -w), V{218, 161, 130})
			poly(e, e.plus(X, w), p.plus(X, w), p, V{253, 208, 157})
			triangle(e.plus(X, -w-.064), e.plus(X, w+.038), e.plus(Y, .19), V{176, 91, 82})
		}
	}
	stone := V{-6.832 - travel, .0, -48}
	poly(stone.plus(X, -1.621), stone.plus(X, 1.278), stone.add(V{.402, .347, 0}), stone.add(V{-.849, .308, 0}), V{128, 96, 106})
	lightHouse(stone.plus(Y, .267))
	sail(V{-11.7 - travel + .13*t, 0, -34.1}, 1.26, 0)
	sail(V{8.99 - travel - .18*t, 0, -29.3}, 1.779, 1)
	sail(V{32.87 - travel - .23*t, 0, -32.8}, 1.67, 2)
	sail(V{39.81 - travel + .31*t, 0, -41.1}, 1.271, 3)
}
func triangle(p, q, r, c V) {
	x1, y1, z1 := project(p)
	x2, y2, z2 := project(q)
	x3, y3, z3 := project(r)
	if min(z1, z2, z3) < .1 {
		return
	}
	if y1 > y2 {
		x1, x2, y1, y2 = x2, x1, y2, y1
	}
	if y2 > y3 {
		x2, x3, y2, y3 = x3, x2, y3, y2
	}
	if y1 > y2 {
		x1, x2, y1, y2 = x2, x1, y2, y1
	}
	for y := max(0, int(y1+.5)); y < min(H, int(y3+.5)); y++ {
		j := float64(y) + .5
		a := mix(x1, x3, (j-y1)/(y3-y1))
		b := mix(x1, x2, (j-y1)/(y2-y1))
		if j >= y2 {
			b = mix(x2, x3, (j-y2)/(y3-y2))
		}
		for x := max(0, int(min(a, b)+.5)); x < min(W, int(max(a, b)+.5)); x++ {
			put((y*W+x)*3, c)
		}
	}
}
func poly(a, b, c, d, col V) { triangle(a, b, c, col); triangle(a, c, d, col) }
func lightHouse(p V) {
	s := rgb(0x9c5452)
	for i := 0; i < 3; i++ {
		u, v := float64(i)/3, float64(i+1)/3
		c := rgb(0xffd39a)
		if i == 1 {
			c = s
		}
		a, b := p.plus(Y, u*2.591), p.plus(Y, v*2.591)
		w, h := mix(.401, .254, u), mix(.401, .254, v)
		poly(a.plus(X, -w), a.plus(X, w), b.plus(X, h), b.plus(X, -h), c)
		poly(a.plus(X, -w), a.plus(X, .066), b.plus(X, .041), b.plus(X, -h), c.to(V{83, 80, 118}, .41))
	}
	p = p.plus(Y, 2.59)
	poly(p.plus(X, -.343), p.plus(X, .343), p.add(V{.306, .115, 0}), p.add(V{-.306, .115, 0}), V{88, 64, 81})
	p = p.plus(Y, .106)
	poly(p.plus(X, -.214), p.plus(X, .214), p.add(V{.214, .377, 0}), p.add(V{-.214, .377, 0}), V{255, 243, 177})
	p = p.plus(Y, .377)
	triangle(p.plus(X, -.347), p.plus(Y, .337), p.plus(X, .347), s)
}
func sail(p V, r float64, id int) {
	p.y += .027 * sn(4*t+float64(id))
	f := func(x, y float64) V { return p.add(V{x * r, y * r, 0}.turn(.044 * sn(t*2.67+float64(id)))) }
	gold := rgb(0xffdfa6)
	if id == 1 {
		gold = rgb(0xe99561)
	}
	triangle(f(-.026, 1.04), f(-.028, .146), f(-.408, .154), gold)
	triangle(f(.008, .934), f(.021, .158), f(.316, .211), rgb(0xffedc5))
	poly(f(-.414, .099), f(.421, .095), f(.335, .015), f(-.344, 0), rgb(0x6c647a))
	poly(f(-.024, .08), f(.004, .08), f(.004, 1.062), f(-.016, 1.062), rgb(0x7c7284))
	triangle(f(-.336, 0), f(.267, 0), f(-1.491, .006), rgb(0xd1e0d5))
}

var blurred []byte

func focus() {
	// Depth of field on the horizon. A separable, double box convolution
	// retains the native samples of even the finest water highlights.
	if W < 128 || H < 96 {
		return
	}
	r := max(1, int(math.Round(float64(H)*.00162)))
	if len(blurred) != len(out) {
		blurred = make([]byte, len(out))
	}
	bottom := min(H, int(.882*float64(H)))
	for pass := 0; pass < 2; pass++ {
		for y := 0; y < bottom; y++ {
			size := r
			if float64(y) > .774*float64(H) {
				size = max(1, r/2)
			}
			if pass > 0 {
				size = max(1, size-1)
			}
			n := y * W * 3
			a, b, c := 0, 0, 0
			for i := -size; i <= size; i++ {
				j := n + 3*max(0, i)
				a += int(out[j])
				b += int(out[j+1])
				c += int(out[j+2])
			}
			d := size*2 + 1
			for x := 0; x < W; x++ {
				j := n + x*3
				blurred[j] = byte((a + size) / d)
				blurred[j+1] = byte((b + size) / d)
				blurred[j+2] = byte((c + size) / d)
				lo, hi := n+3*max(0, x-size), n+3*min(W-1, x+size+1)
				a += int(out[hi]) - int(out[lo])
				b += int(out[hi+1]) - int(out[lo+1])
				c += int(out[hi+2]) - int(out[lo+2])
			}
		}
		for y := 0; y < bottom; y++ {
			size := r
			if float64(y) > .774*float64(H) {
				size = max(1, r/2)
			}
			if pass > 0 {
				size = max(1, size-1)
			}
			inv := float32(1) / float32(size*2+1)
			lo, hi := max(0, y-size), min(bottom-1, y+size)
			if lo == 0 || hi == bottom-1 {
				continue
			}
			for i := 0; i < W*3; i++ {
				a := 0
				for j := lo*W*3 + i; j <= hi*W*3+i; j += W * 3 {
					a += int(blurred[j])
				}
				out[y*W*3+i] = byte(float32(a)*inv + .5)
			}
		}
	}
}
