package main

import "math"

type palace struct {
	*Img
	t float64
}

var (
	mortar    = hex(0xe9bf96)
	limestone = hex(0xffe9c2)
	brick     = hex(0xa85839)
	glaze     = hex(0x196478)
	umber     = hex(0x5a3632)
)

func (p palace) tree(base P, s float64, seed int, potted bool) {
	mappt := func(x, y float64) P { return base.add(V(x*s, y*s)) }
	if potted {
		p.oval(mappt(0, -63), 45*s, 13*s, hex(0x75412c))
		for i := 0; i < 32; i++ {
			v := float64(i) / 32
			u := v + 1./32
			y := func(v float64) P { return mappt((v-.5)*87, -64+11*sin(pi*v)) }
			bottom := func(v float64) P { return mappt((v-.5)*45, 1) }
			c := blend(hex(0xa34728), hex(0xe79752), .32+.43*sin(4.39*v))
			p.fill([]P{y(v), y(u), bottom(u), bottom(v)}, c)
		}
		p.oval(mappt(0, -64), 41*s, 9*s, hex(0x421c21))
		for j := 0; j < 3; j++ {
			a := float64(j) * 4
			p.line(mappt(-43, -63+a), mappt(43, -63+a), s*3, []C{limestone, brick, glaze}[j])
		}
	}
	root := mappt(0, -18)
	if potted {
		root = mappt(0, -64)
	}
	p.line(root, mappt(4, -231), 10*s, umber)
	p.line(root.add(V(-2*s, 0)), mappt(2, -231), 2.31*s, hex(0xb78354))
	if potted {
		p.line(mappt(-32, -24), mappt(31, -24), 4*s, glaze)
		for i := 0; i < 7; i++ {
			u := float64(i) / 6
			q := mappt(-31+62*u, -39)
			p.oval(q, 4.7*s, 5*s, glaze)
			p.oval(q, 2.4*s, 2.8*s, limestone)
		}
	}
	for i := 0; i < 12; i++ {
		a := 2.3 * float64(i)
		n := i*26 + seed
		end := mappt(66*cos(a), -205-71*hash(n+7)+31*sin(a))
		p.bez(Curve{mappt(3, -135), mappt(0, -186), end.add(V(-17*s, -8*s)), end}, 4*s, umber, 1)
		p.oval(end, 39*s, 32*s, hex(0x2b4c3d))
	}
	for i := 0; i < 2355; i++ {
		k := i*3128 + seed
		x := rand(k + 5)
		y := rand(k + 37)
		if x*x+y*y > 1.01+.239*noise(x*12+y*13) {
			continue
		}
		q := mappt(108*x, -232+89*y)
		angle := tau*hash(k+14) + .05*sin(p.t*2.1+6*x)
		v := polar(angle, s*(4+hash(k+6)*10))
		c := blend(hex(0x0f4038), hex(0x9aad42), clamp(.34-.29*x-.25*y+.35*rand(k+99)))
		if i%7 == 0 {
			c = blend(c, hex(0xecea67), .331)
		}
		bl := q.add(v.mul(.5))
		r := v.perp().mul(.24)
		p.fill([]P{q, bl.add(r), q.add(v), bl.sub(r)}, c)
		p.line(q, bl, .69*s, c.mul(1.19))
		if i%39 == 0 {
			p.oval(q, 7*s, 7*s, hex(0xd76118))
			p.oval(q.add(V(-2*s, -2*s)), 4.1*s, 4*s, hex(0xffbf33))
		}
	}
}
func (p palace) capitol(x, y, s float64, lit bool) {
	k := 1.
	if !lit {
		k = .73
	}
	// Variegated marble, base mouldings, carved capitals.
	band := func(width, h, v float64, c C) {
		for i := 0; i < 29; i++ {
			f := float64(i) / 29
			v0 := .81 + .21*math.Max(0, sin(f*4.2+.51)) - .37*smooth(.59, 1, f)
			p.rect(x+(f-.5)*width*s, y+(v-h)*s, width*s/29+1, h*s+.43, c.mul(v0*k), 1)
		}
		p.line(V(x-width*s*.5, y+(v-h)*s), V(x+width*s*.5, y+(v-h)*s), 1.5*s, c.mul(1.23*k))
	}
	band(109, 15, 0, hex(0x875845))
	band(94, 24, -13, mortar)
	band(84, 7, -37, glaze)
	band(72, 14, -44, mortar)
	band(56, 269, -57, limestone)
	for j := 0; j < 11; j++ {
		f := float64(j) / 11
		x0 := x + (f-.5)*53*s
		p.line(V(x0, y-318*s), V(x0, y-67*s), 1.31*s, blend(mortar, limestone, .64).mul((.95-.27*f)*k))
	}
	band(69, 8, -61, limestone)
	band(62, 5, -74, brick)
	band(61, 4, -81, oldGold)
	band(61, 5, -306, glaze)
	band(66, 9, -312, mortar)
	band(69, 5, -319, brick)
	band(77, 14, -324, limestone)
	band(93, 19, -338, mortar)
	band(104, 8, -356, glaze)
	band(114, 9, -364, limestone)
	for j := 0; j < 7; j++ {
		v := float64(j) / 6
		x0 := x + (v-.5)*68*s
		q := V(x0, y-347*s)
		p.oval(q, 4.5*s, 7*s, hex(0x965334).mul(k))
		p.oval(q.add(V(-1.34*s, -1.87*s)), 3.2*s, 4*s, oldGold.mul(k))
	}
}

// A bay in the arcade. Each arch is drawn in its own plane. Unequal camera
// scale at its ends produces the receding side aisles.
func (p palace) bay(a, b P, sa, sb float64, side bool, light float64) {
	radius := .5 * abs(b.x-a.x)
	angle := func(t, r float64) P {
		u := .5 + .5*cos(t)*r
		f := lerp(sa, sb, u)
		h := 363 + 418*r*sin(t)
		return V(lerp(a.x, b.x, u), lerp(a.y, b.y, u)-h*f)
	}
	slab := func(i, j, r, z float64, c C) {
		p.fill([]P{angle(i, r), angle(j, r), angle(j, z), angle(i, z)}, c)
	}
	for j := 0; j < 96; j++ {
		t := pi * float64(j) / 96
		u := pi * float64(j+1) / 96
		l, r := angle(t, 1), angle(u, 1)
		c := blend(mortar, limestone, .34+.25*cos(t)).mul(light)
		p.fill([]P{l, r, V(r.x, -2), V(l.x, -2)}, c)
	}
	// The soffit is a dark, narrower concentric arcade offset into the opening.
	depth := V(-12, 6)
	if side {
		depth = V(-math.Copysign(.069*radius, a.x-800), 14)
	}
	for i := 0; i < 52; i++ {
		f := pi * float64(i) / 52
		g := pi * float64(i+1) / 52
		c := blend(umber, mortar, .193+.182*sq(cos(f)))
		if i%4 <= 1 {
			c = c.mul(1.27)
		}
		p.fill([]P{angle(f, .893), angle(g, .893), angle(g, .842).add(depth), angle(f, .842).add(depth)}, c.mul(light))
	}
	for i := 0; i < 31; i++ {
		f := pi * float64(i) / 31
		g := pi * float64(i+1) / 31
		c := limestone
		if i%2 == 1 {
			c = brick
		}
		c = c.mul(light * (.93 + .047*rand(i+37) + .059*math.Max(0, -cos(f))))
		for k := 0; k < 3; k++ {
			t := lerp(f, g, float64(k)/3)
			u := lerp(f, g, float64(k+1)/3)
			slab(t, u, .892, 1.064, c)
			slab(t, u, .87, .894, umber.mul(.91*light))
			slab(t, u, 1.053, 1.068, hex(0x925036).mul(light))
			slab(t, u, 1.068, 1.081, limestone.mul(light))
			slab(t, u, 1.081, 1.103, glaze.mul(light))
			slab(t, u, 1.103, 1.127, oldGold.mul(light))
			slab(t, u, 1.127, 1.148, mortar.mul(light))
		}
		p.line(angle(f, .904), angle(f, 1.044), .92, umber.mul(1.2*light))
		q := angle((f+g)*.5, 1.092)
		p.oval(q, 2.24*sa, 2.24*sa, limestone.mul(light))
	}
}
func (p palace) lamp(x, y, s float64) {
	p.line(V(x, 0), V(x, y-34*s), 1.72*s, umber)
	for i := 0; i < 8; i++ {
		f := float64(i) / 8
		a := V(x+19*s*cos(f*tau), y-13*s)
		b := V(x+19*s*cos((f+.125)*tau), y-13*s)
		p.fill([]P{a, b, b.add(V(0, 44*s)), a.add(V(0, 44*s))}, blend(glaze, oldGold, .74*hash(i+3)))
		p.line(a, a.add(V(0, 44*s)), 3.21*s, umber)
	}
	p.fill([]P{V(x-23*s, y-13*s), V(x+23*s, y-13*s), V(x, y-38*s)}, umber)
	p.fill([]P{V(x-23*s, y+31*s), V(x+23*s, y+31*s), V(x, y+49*s)}, umber)
	p.oval(V(x, y+56*s), 4*s, 7*s, oldGold)
	p.glow(V(x, y+14*s), 27*s, 57*s, R(.44, .309, .092))
}
func (p palace) distant() {
	for j := 0; j < p.h; j++ {
		y := float64(j) / p.s
		c := blend(hex(0x51b4cf), hex(0xfff0bd), smooth(-33, 348, y))
		for i := 0; i < p.w; i++ {
			p.p[j*p.w+i] = c.pix()
		}
	}
	p.glow(V(650, 82), 729, 543, R(.382, .264, .166))
	// Beyond the courtyard, an orchard and a much smaller cloister.
	for i := 0; i < 33; i++ {
		k := i*179 + 23
		x := float64(i) * 51
		y := 219 + rand(k)*54
		c := blend(hex(0x678974), hex(0x457776), hash(k+8))
		p.line(V(x, 345), V(x, y), 9, c.mul(.71))
		p.oval(V(x, y), 19+hash(k+41)*21, 83+hash(k+22)*55, c)
		p.oval(V(x+17, y+5), 24, 69, c.mul(.913))
	}
	p.rect(0, 294, 1600, 198, hex(0xffe9b3), 1)
	for i := 0; i < 15; i++ {
		x := float64(i)*115 - 15
		p.bay(V(x, 326), V(x+115, 326), .207, .207, false, .73)
	}
	// Restore the open sky above the small, level distant cloister.
	for j := 0; j < int(153*p.s); j++ {
		y := float64(j) / p.s
		c := blend(hex(0x7ec9db), hex(0xffeeb7), smooth(-24, 228, y))
		for i := 0; i < p.w; i++ {
			p.p[j*p.w+i] = c.pix()
		}
	}
	p.rect(0, 151, 1600, 9, mortar, 1)
	for i := 0; i < 15; i++ {
		p.capitol(float64(i)*115-15, 326, .207, true)
	}
	p.rect(0, 322, 1600, 8, glaze, 1)
	p.rect(0, 317, 1600, 137, hex(0xffddac), 1)
	for i := 0; i < 7; i++ {
		p.tree(V(114+float64(i)*241, 373), .432, i*27+3, false)
	}
	// Paired cypresses outside the central arch.
	for _, x := range []float64{659, 941} {
		p.line(V(x, 369), V(x, 319), 14, umber)
		p.oval(V(x, 221), 29, 126, hex(0x416646))
		for i := 0; i < 853; i++ {
			y := rand(i + 8)
			q := V(x+rand(i*396)*29*math.Sqrt(1-y*y), 221+126*y)
			p.oval(q, 3, 4, blend(hex(0x184f49), hex(0x91a344), hash(i+7)))
		}
	}
	// A low flowering parterre and stairs tie the distant trees to the ground.
	for i := 0; i < 631; i++ {
		k := i*9771 + 31
		x := 482 + hash(k+2)*698
		y := 356 + rand(k+9)*16
		c := blend(hex(0x426445), hex(0xacaf46), hash(k+73))
		if i%11 == 0 {
			c = hex(0xc42347)
		}
		p.oval(V(x, y), 5+hash(k+81)*7, 6+hash(k+44)*6, c)
	}
	for i := 0; i < 4; i++ {
		y := 373 + float64(i)*18
		p.rect(0, y, 1600, 17, limestone, 1)
		p.rect(0, y+9, 1600, 9, mortar.mul(.87), 1)
		p.rect(0, y+16, 1600, 2, glaze.mul(.73), 1)
	}
	p.shade(V(795, 245), 991, 513, hex(0xffefcb), .521)
}
func (p palace) garden() {
	p.distant()
	// Rear arcade. The lit centre frames the turning figure.
	for i := -1; i < 4; i++ {
		x := 545 + float64(i-1)*510
		p.bay(V(x, 448), V(x+510, 448), .544, .544, false, 1.01)
	}
	for i := 0; i < 4; i++ {
		p.capitol(35+float64(i)*510, 448, .544, true)
	}
	for _, side := range []float64{-1, 1} {
		// Receding arcades on either side, with shadowed passages beyond.
		x := func(q float64) float64 { return 800 + q*side }
		// Deep latticework and a glazed mosaic dado beneath the side aisles.
		wall := func(u, v float64) P {
			dx := 257 + 638*u
			return V(x(dx), 446+265*u-v*(468+458*u))
		}
		panel := func(a, b, c, d float64, h C) { p.fill([]P{wall(a, b), wall(c, b), wall(c, d), wall(a, d)}, h) }
		panel(0, 0, 1, 1, hex(0x623e32))
		for i := 0; i < 12; i++ {
			u := float64(i) / 12
			base := blend(hex(0x352730), hex(0x22404a), .61+.21*rand(i))
			panel(u, .159, u+.081, .944, base)
			panel(u, .214, u+.009, .944, umber)
			panel(u+.073, .214, u+.079, .944, hex(0x975837))
			panel(u+.01, .221, u+.071, .831, hex(0x162e37))
			for j := 0; j < 14; j++ {
				s := (.617/14)*float64(j) + .222
				p.line(wall(u+.012, s), wall(u+.071, s+.044), 1.41, hex(0x785441))
				p.line(wall(u+.012, s+.044), wall(u+.071, s), 1.21, hex(0x825c45))
				p.line(wall(u+.044, s), wall(u+.044, s+.044), 1, hex(0x604b3b))
			}
		}
		panel(0, .041, 1, .263, hex(0x0c525e))
		panel(0, .251, 1, .265, oldGold.mul(.87))
		panel(0, .035, 1, .047, oldGold.mul(.87))
		panel(0, .247, 1, .253, limestone.mul(.86))
		panel(0, .053, 1, .058, limestone.mul(.86))
		for i := 0; i < 24; i++ {
			u := (float64(i) + .5) / 24
			for j := 0; j < 4; j++ {
				v := .077 + float64(j)*.047
				p.fill([]P{wall(u-.018, v), wall(u, v-.019), wall(u+.018, v), wall(u, v+.019)}, blend(hex(0x417a79), hex(0x63b6aa), hash(i+j)))
				p.oval(wall(u, v), 1.41+u*1.82, 1.57+u*2.14, limestone.mul(.81))
			}
		}
		panel(0, 0, 1, .037, hex(0xb17653))
		panel(0, .031, 1, .04, limestone)
		p.glow(V(x(327), 291), 174, 251, R(.137, .093, .068))
		points := []P{V(x(254), 448), V(x(456), 531), V(x(715), 646), V(x(1041), 787)}
		ss := []float64{.544, .686, .88, 1.129}
		for i := 0; i < 3; i++ {
			f := .894
			if side < 0 {
				f = 1.03
			}
			p.bay(points[i], points[i+1], ss[i], ss[i+1], true, f)
			a, b := points[i], points[i+1]
			u := lrp(a, b, .52)
			s := lerp(ss[i], ss[i+1], .52)
			p.lamp(u.x, u.y-545*s, s*.951)
		}
		for i := 0; i < 3; i++ {
			q := points[i]
			p.capitol(q.x, q.y, ss[i], side < 0)
		}
		p.tree(V(x(335), 477), .562, int(side*41+23), true)
		p.tree(V(x(581), 582), .886, int(side*21+13), true)
		// Trailing bougainvillea from the high walls.
		for j := 0; j < 17; j++ {
			k := j*347 + int(side)*953
			root := V(x(740+rand(k+3)*69), -42)
			q := V(x(336+hash(k+2)*482), 25+hash(k+69)*169)
			stem := Curve{root, V(x(619), 61), V(q.x, q.y-63), q}
			p.bez(stem, 4, hex(0x442b25), 1)
			for a := 0; a < 233; a++ {
				h := a*2797 + k
				u := hash(h + 90)
				center := stem.at(u).add(V(28*rand(h+9), 22*rand(h+27)))
				dir := polar(hash(h+16)*tau, 7+hash(h+3)*14)
				c := blend(hex(0x183e27), hex(0x87a03a), hash(h+4))
				if hash(h+18) > .709 {
					c = blend(hex(0xa22445), hex(0xff7281), hash(h+7))
					p.oval(center, 5.7, 4.5, c)
					p.oval(center.add(V(-4, 3)), 4.2, 4.6, c.mul(.81))
					p.oval(center.add(V(1, -3)), 4.1, 4.4, c.mul(1.09))
					p.oval(center, 1.53, 1.43, oldGold.mul(.691))
				} else {
					mid := center.add(dir.mul(.5))
					wing := dir.perp().mul(.272)
					p.fill([]P{center, mid.add(wing), center.add(dir), mid.sub(wing)}, c)
					p.line(center, mid, .83, c.mul(1.27))
				}
			}
		}
	}
	p.glow(V(587, 104), 387, 508, R(.153, .114, .067))
	// Amber light passing between the near piers.
	for _, x := range []float64{164, 476, 1152} {
		p.poly([]P{V(x, 12), V(x+151, 0), V(x+375, 563), V(x+107, 521)}, R(.073, .051, .018), .047)
	}
	p.depth()
}

// Soft focus increases into the garden. Marble edges on the near
// columns stay comparatively sharp.
func (p palace) depth() {
	h := min(p.h, int(712*p.s))
	temp := make([]Pix, h*p.w)
	for pass := 0; pass < 2; pass++ {
		for x := 0; x < p.w; x++ {
			u := float64(x)/p.s - 800
			radius := p.s * (.93 + 2.21*bell(u/261))
			n := int(radius) + 1
			for y := 0; y < h; y++ {
				a := 0.
				sum := C{}
				for k := -n; k <= n; k++ {
					f := clamp(1 - abs(float64(k))/(1+radius))
					j := y*p.w + min(p.w-1, max(0, x+k))
					if pass == 1 {
						j = x + min(h-1, max(0, y+k))*p.w
					}
					sum = sum.add(p.p[j].col().mul(f))
					a += f
				}
				temp[y*p.w+x] = sum.mul(1 / a).pix()
			}
		}
		copy(p.p, temp)
	}
}
