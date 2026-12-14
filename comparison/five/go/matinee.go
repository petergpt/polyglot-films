// The three visual planes in this film are the old buildings, a moving
// perspective model of an auto, and a disturbed mirror at the road surface.
package main

import "math"

func init() { films[2] = matinee }

type lane struct {
	*Img
	t float64
}

var lampGold = R(1, .461, .142)
var lampWhite = R(1, .816, .494)
var reef = R(.147, .83, .844)
var streetInk = hex(0x061321)

func (l lane) haze(x, y, r float64, c C) {
	l.glow(V(x, y), r, r, c.mul(.23))
	l.glow(V(x, y), r*.38, r*.38, c.mul(.32))
	l.glow(V(x, y), r*.12, r*.12, c.mul(.61))
}
func (l lane) light(p P, r float64, c C) {
	l.glow(p, 9*r, 9*r, c.mul(.28))
	l.glow(p, 3*r, 3*r, c.mul(.5))
	l.ellipse(p, r, r, blend(c, gray(1), .34).mul(1.25), 0, 0)
}
func (l lane) bg() {
	// Cloud-filtered, wind-streaked blue hour.
	for j := 0; j < l.h; j++ {
		y := (float64(j) + .5) / l.s
		if y > 654 {
			break
		}
		a := blend(hex(0x18395a), hex(0x91c4da), smooth(-175, 520, y))
		for i := 0; i < l.w; i++ {
			x := (float64(i) + .5) / l.s
			v := 1 + .142*noise2(x*.003, y*.012) + .039*noise2(x*.012, y*.044) - .45*sq((x-528)/853)
			l.p[j*l.w+i] = a.mul(v).pix()
		}
	}
	// Distant high rises disappearing into rain.
	for n := 0; n < 23; n++ {
		k := 359 * n
		x := float64(n*31 + 225)
		y := 217 + rand(k+9)*82
		w := 34 + 65*hash(k+3)
		base := blend(hex(0x305268), hex(0x729cb0), .43+rand(k+33)*.28)
		l.rect(x, y, w, 550-y, base, 1)
		l.rect(x+w*.66, y, w*.34, 550-y, base.mul(.9), 1)
		l.rect(x+w*.3, y-15, w*.53, 15, base, 1)
		for j := 0; j < 13; j++ {
			h := float64(j*21) + y + 13
			if h > 530 {
				continue
			}
			l.rect(x, h-3, w, 2, base.mul(.83), 1)
			for i := 0; i < 5; i++ {
				p := x + 6 + float64(i)*w/5
				v := hash(k + i*173 + j*803)
				c := base.mul(.7 + .1*v)
				if v > .89 {
					c = blend(lampGold, base, .52)
				}
				l.rect(p, h, w*.095, 11, c, 1)
			}
		}
		if n%5 == 1 {
			l.line(V(x+w*.5, y), V(x+w*.5, y-45), 1.5, base)
		}
	}
	// Silhouettes of two coconut palms.
	for i, x := range []float64{551, 740, 507} {
		y := []float64{312, 168, 261}[i]
		c := []C{hex(0x345264), hex(0x234658), hex(0x284658)}[i]
		l.bez(Curve{V(x+18, 545), V(x-13, 400), V(x-10, y+76), V(x, y)}, 7, c, 1)
		for j := 0; j < 10; j++ {
			k := i*931 + j*351
			u := -2.98 + float64(j)*.34
			end := V(x, y).add(polar(u, 91+hash(k)*64)).add(V(0, 64+rand(k+5)*23))
			branch := Curve{V(x, y), V(x, y).add(polar(u-.15, 52)), end.add(V(-22*cos(u), -62)), end}
			l.bez(branch, 2, c, 1)
			for m := 0; m < 41; m++ {
				s := float64(m) / 41
				p := branch.at(s)
				v := rand(k + m*193)
				dir := branch.dir(s)
				l.line(p, p.add(dir.mul(11)).add(V(12*v, (1.1-s)*37+11*v)), 1.6+hash(k+18*m)*1.8, c)
			}
		}
	}
	for k := 0; k < 72; k++ {
		x := 352 + hash(k+3)*553
		y := 437 + hash(k*314)*97
		l.ellipse(V(x, y), 18+hash(k+7)*33, 15+hash(k+33)*28, hex(0x153646).mul(.85), .85, 0)
	}
	l.shade(V(633, 427), 481, 285, hex(0x72b7d5), .67)
	for k := 0; k < 43; k++ {
		x := 326 + hash(k+253)*538
		y := 444 + hash(k*35)*95
		c := lampGold
		if k%4 == 2 {
			c = reef
		}
		l.haze(x, y, 24, c.mul(.41))
		l.ellipse(V(x, y), 3+hash(k)*5, 3+hash(k)*5, c.mul(.44), 0, 0)
	}
}
func roadLine(x float64) float64 { return 534 + max(0, x-661)*.088 + max(0, 563-x)*.133 }
func (l lane) flats() {
	// A row of chawls. Every facade has its own balcony, washing and closed shutters.
	for n := 5; n >= 0; n-- {
		x := []float64{-77, 139, 282, 382, 458, 509}[n]
		w := []float64{219, 147, 106, 79, 58, 41}[n]
		h := []float64{617, 475, 444, 332, 277, 221}[n]
		roof := roadLine(x) - h
		fog := .025 + .057*float64(n)
		base := blend([]C{hex(0x112a3b), hex(0x2b414b), hex(0x152331), hex(0x233a44), hex(0x133546), hex(0x163843)}[n], hex(0x77b2c5), fog)
		mapWall := func(u, v float64) P { return V(x+w*u, roof+v*h+u*w*(.34-.47*v)) }
		panel := func(u, v, b, d float64, c C) {
			l.fill([]P{mapWall(u, v), mapWall(b, v), mapWall(b, d), mapWall(u, d)}, c)
		}
		panel(0, 0, 1, 1, base)
		panel(.86, 0, 1, 1, base.mul(1.17))
		panel(.03, -.068, .84, 0, base.mul(.86))
		panel(-.08, -.03, 1.04, .014, base.mul(.69))
		panel(-.08, -.045, 1.04, -.03, base.mul(1.27))
		for j := 0; j < 3; j++ {
			v := .06 + float64(j)*.214
			for m := 0; m < 4; m++ {
				u := .06 + float64(m)*.223
				panel(u, v, u+.149, v+.145, base.mul(.4))
				if (n+2*j+3*m)%6 == 1 {
					panel(u+.015, v+.006, u+.135, v+.139, lampGold.mul(.68))
					panel(u+.02, v+.008, u+.128, v+.031, lampWhite)
					p := mapWall(u+.06, v+.07)
					l.haze(p.x, p.y, .31*w, lampGold.mul(.41))
				}
				panel(u+.067, v, u+.077, v+.145, base.mul(.82))
				for row := 0; row < 5; row++ {
					a := v + .007 + float64(row)*.011
					panel(u, a, u+.15, a+.003, base.mul(.9))
				}
			}
			panel(-.04, v+.163, .95, v+.194, base.mul(.45))
			panel(-.07, v+.151, .96, v+.162, base.mul(1.47))
			for a := 0; a < 22; a++ {
				q := float64(a)*.045 - .013
				l.line(mapWall(q, v+.084), mapWall(q, v+.151), 1.2, base.mul(.48))
			}
			l.line(mapWall(-.03, v+.084), mapWall(.96, v+.084), 2, base.mul(.33))
			l.line(mapWall(-.03, v+.132), mapWall(.96, v+.132), 1.6, base.mul(.38))
			for i := 0; i < 3; i++ {
				k := i*734 + j*215 + n*245
				p := mapWall(.15+.58*hash(k+4), v+.14)
				l.rect(p.x-9, p.y-10, 18, 10, base.mul(.51), 1)
				for f := 0; f < 19; f++ {
					l.line(V(p.x, p.y-3), V(p.x+rand(k+51*f)*14, p.y-14-hash(k+53*f)*14), 3, hex(0x0b2631))
				}
			}
		}
		l.line(mapWall(.95, 0), mapWall(.95, 1), 2, hex(0x122834))
		for i := 0; i < 4; i++ {
			h := float64(i) * .23
			panel(h, .715, h+.22, 1, streetInk)
			panel(h, .73, h+.18, .78, base.mul(.48))
		}
	}
	// Power lines, insulators and one old sodium lantern.
	for j := 0; j < 2; j++ {
		x := 312 + float64(j)*143
		top := 106 + float64(j)*105
		c := hex(0x0f2330)
		l.line(V(x-14, roadLine(x)), V(x, top), 7-float64(j)*2, c)
		l.line(V(x-29, top+24), V(x+27, top+24), 5, c)
		for k := 0; k < 4; k++ {
			p := V(x-20+float64(k)*14, top+15)
			l.line(p, p.add(V(0, 16)), 4, c)
			l.bez(Curve{p, p.add(V(100, 128+rand(k+2)*62)), V(601, 245+float64(k)*47), V(886, 97+float64(k)*53)}, 1.5, c, 1)
			l.bez(Curve{p, p.add(V(-80, 69)), V(81, 83+float64(k)*21), V(-30, 28+float64(k)*39)}, 1.45, c, 1)
		}
		p := V(x-4, top+135)
		q := p.add(V(84, -20))
		l.bez(Curve{p, p.add(V(36, -49)), q.add(V(-16, -37)), q}, 4, c, 1)
		l.oval(q, 16, 6, c)
		l.light(q.add(V(0, 5)), 6, lampGold)
		l.haze(q.x, q.y+6, 91, lampGold.mul(.72))
	}
}
func (l lane) bazaar() {
	for b := 4; b >= 0; b-- {
		x := []float64{-31, 193, 345, 445, 504}[b]
		w := []float64{248, 168, 121, 75, 58}[b]
		sc := w / 248.
		y := roadLine(x) - 233*sc - 50
		fold := func(f float64) P { return V(x+w*f, y+w*.34*f+13*sc*sin(pi*f)) }
		for j := 0; j < 3; j++ {
			p := fold(.04 + .44*float64(j))
			l.line(p, V(p.x-5, roadLine(p.x)), 4*sc+1, streetInk)
			l.line(p, V(p.x+28*sc, p.y+69*sc), 2, hex(0x30505a))
		}
		base := []C{hex(0xa82928), hex(0x126676), hex(0x8b2d25), hex(0x216372), hex(0xaf713b)}[b]
		for s := 0; s < 12; s++ {
			u, v := float64(s)/12, float64(s+1)/12
			p, q := fold(u), fold(v)
			apex := func(k float64) P { return V(x-55*sc+w*k, y-94*sc+w*k*.35) }
			c := base
			if s%3 == 1 {
				c = blend(base, hex(0xffba78), .57)
			}
			c = c.mul(.76 + rand(b*312+s*69)*.21)
			l.fill([]P{apex(u), apex(v), q, p}, c)
			l.line(apex(u), p, 1.3, hex(0x254056))
			l.fill([]P{p, q, q.add(V(0, 13*sc)), p.add(V(0, 18*sc))}, c.mul(.57))
			l.oval(lrp(p, q, .5).add(V(0, 15*sc)), w/24, 8*sc, c.mul(.57))
			l.line(p, q, 2.1, hex(0xf5aa5c).mul(.67))
			if s%3 == 0 {
				r := p.add(V(0, 28*sc))
				l.line(p, r, 1, streetInk)
				l.light(r, 3*sc+1, lampGold)
				l.haze(r.x, r.y, 61*sc, lampGold.mul(.6))
			}
			if s%4 == 1 {
				for j := 0; j < 19; j++ {
					a := mod(hash(s*245+j*15)*245+540*l.t, 240) * sc
					l.emit(p.add(V(1, 19*sc+a)), p.add(V(-1, 29*sc+a)), .88, R(.095, .14, .16))
				}
			}
		}
		ybase := roadLine(x)
		for m := 0; m < 3; m++ {
			edge := V(x+w*.288*float64(m), ybase-67*sc-float64(m)*9*sc)
			l.rect(edge.x, edge.y, w*.28, 67*sc, hex(0x412729), 1)
			for i := 0; i < 4; i++ {
				l.rect(edge.x, edge.y+float64(i)*15*sc, w*.27, 5*sc, hex(0x815135), 1)
			}
			for j := 0; j < 87; j++ {
				k := j*741 + m*398 + b*177
				u := hash(k)
				p := edge.add(V(u*w*.263, -hash(k+7)*sc*(18+27*sin(u*pi))))
				v := []C{hex(0xfa8b21), hex(0xbb3320), hex(0xb6a73e)}[m].mul(.46 + hash(k+81)*.57)
				l.oval(p, 6.5*sc, 6.2*sc, v)
				l.glow(p.add(V(-2*sc, -2*sc)), 5*sc, 4*sc, lampWhite.mul(.45))
			}
			l.line(edge, edge.add(V(w*.28, 0)), 6*sc, hex(0xa36843))
		}
	}
}
func (l lane) umbrella(x, y, s, turn float64, c C) {
	p := func(u, v float64) P { return V(x+(u+5*sin(2.31*l.t+x)*smooth(-58, -162, v))*s, y+v*s) }
	if x > 1000 && x < 1100 || x > 1310 || x < 415 {
		coat := blend(c, streetInk, .561)
		l.fill([]P{p(-19, -111), p(2, -114), p(17, -11), p(-31, -11)}, coat)
		l.line(p(-28, -16), p(16, -15), 2.3*s, lampGold.mul(.64))
		l.line(p(-21, -102), p(-26, -22), 3*s, coat.mul(1.46))
	}
	l.line(p(0, -186), p(5, -59), 2*s, streetInk)
	for i := 0; i < 7; i++ {
		a := float64(i) / 7
		b := a + 1./7
		edge := func(u float64) P { return p((u-.5)*165, -155-7*sin(u*pi)+turn*(u-.5)) }
		u, v := edge(a), edge(b)
		apex := p(0, -200)
		var path []P
		for j := 0; j <= 8; j++ {
			q := float64(j) / 8
			path = append(path, cubic(apex, lrp(apex, u, .59).add(V(0, -20*s)), lrp(apex, u, .91).add(V(0, -10*s)), u, q))
		}
		for j := 0; j <= 6; j++ {
			q := float64(j) / 6
			path = append(path, lrp(u, v, q).add(V(0, -3*s*sin(pi*q))))
		}
		for j := 8; j >= 0; j-- {
			q := float64(j) / 8
			path = append(path, cubic(apex, lrp(apex, v, .59).add(V(0, -20*s)), lrp(apex, v, .91).add(V(0, -10*s)), v, q))
		}
		l.fill(path, c.mul(.51+.36*sin(a*pi)+.12*rand(i)))
		l.bez(Curve{apex, lrp(apex, u, .59).add(V(0, -20*s)), lrp(apex, u, .91).add(V(0, -10*s)), u}, s, blend(c, gray(.86), .24), 1)
	}
	l.oval(p(-9, -140), 14*s, 18*s, streetInk)
	l.fill([]P{p(-19, -125), p(6, -125), p(16, -54), p(-29, -50)}, streetInk)
	if x > 1000 && x < 1100 || x > 1310 || x < 415 {
		l.line(p(-17, -6), p(-23, 0), 9*s, streetInk)
		l.line(p(1, -7), p(8, 0), 9*s, streetInk)
		l.line(p(-19, -116), p(5, -58), 6*s, blend(c, streetInk, .47))
		l.oval(p(-26, -64), 11*s, 17*s, hex(0x372e2d))
	} else {
		l.line(p(-17, -81), p(-23, 0), 12*s, streetInk)
		l.line(p(1, -81), p(8, 0), 11*s, streetInk)
		l.line(p(-19, -6), p(-26, -2), 7*s, streetInk)
		l.line(p(3, -6), p(16, -2), 8*s, streetInk)
		l.line(p(-8, -116), p(7, -69), 4*s, blend(c, lampGold, .31))
	}
	l.oval(p(-11, -140), 11*s, 13*s, hex(0x231922))
	l.line(p(-1, -142), p(1, -133), 2.1*s, lampGold.mul(.62))
	l.line(p(3, -114), p(17, -81), 8*s, streetInk)
	l.line(p(17, -81), p(1, -95), 7*s, streetInk)
	l.line(p(-19, -118), p(-26, -68), 3*s, c.mul(.47))
}
func (l lane) cinema() {
	// A shell-shaped, fluted Deco palace, with the facade in deep perspective.
	wall := func(u, v float64) P {
		x := 753 + u*865
		return V(x, 542+76*u-v*(469+345*u))
	}
	panel := func(a, b, f, h float64, c C) { l.fill([]P{wall(a, b), wall(f, b), wall(f, h), wall(a, h)}, c) }
	ink := hex(0x161228)
	bronze := hex(0xb36944)
	sandstone := hex(0xa6634b)
	gold := hex(0xffb24c)
	panel(-.035, 0, 1.1, 1.03, hex(0x543c42))
	for i := 0; i < 5; i++ {
		u := float64(i) * .213
		panel(u, .263, u+.184, 1, sandstone.mul(.54+hash(i+6)*.27))
		panel(u+.014, .39, u+.17, .938, ink)
		for j := 0; j < 6; j++ {
			q := u + .02 + float64(j)*.024
			panel(q, .398, q+.019, .914, bronze.mul(.74))
			panel(q, .417, q+.018, .91, lampGold.mul(.72+hash(762*i+93*j)*.21))
			panel(q, .497, q+.007, .913, lampWhite.mul(.81))
			for m := 0; m < 7; m++ {
				v := .437 + .068*float64(m)
				panel(q, v, q+.019, v+.005, ink)
			}
		}
		for j := 0; j < 5; j++ {
			q := u + .17 + .011*float64(j)
			panel(q, .32, q+.011, 1.087-float64(j)*.01, bronze.mul(1-.138*float64(j)))
			panel(q, .32, q+.003, 1.087-float64(j)*.01, lampWhite.mul(.75))
		}
		for j := 0; j < 3; j++ {
			q := u + .019 + .024*float64(2*j)
			panel(q, .32, q+.013, .678, bronze.mul(.77))
			panel(q, .32, q+.004, .674, lampWhite)
		}
		p := wall(u+.091, .64)
		l.haze(p.x, p.y, 226, lampGold.mul(.45))
	}
	for k := 0; k < 4; k++ {
		v := .964 + .031*float64(k)
		panel(-.04, v, 1.1, v+.024, sandstone.mul(.76))
		panel(-.04, v+.02, 1.1, v+.024, gold)
	}
	// Fin over the corner and a faceted fan motif, no letters.
	l.fill([]P{V(723, 372), V(723, 73), V(748, 39), V(811, 48), V(847, 78), V(847, 410)}, hex(0x643737))
	for i := 0; i < 7; i++ {
		u := float64(i)
		x := 726 + u*18
		y := 36 - 71*sin(u*pi/6)
		l.rect(x, y, 15, 358-y, bronze.mul(.91), 1)
		l.rect(x+7, y, 9, 358-y, ink.mul(2), 1)
		l.line(V(x+3, y), V(x+3, 347), 3.5, lampWhite.mul(1.24))
		l.emit(V(x+3, y), V(x+3, 347), 9, lampGold.mul(.3))
	}
	// Recesses, illuminated display cases, ticket doors and steps.
	panel(-.043, .005, 1.025, .334, hex(0x171429))
	for k := 0; k < 13; k++ {
		u := float64(k)*.082 - .034
		panel(u, .025, u+.076, .291, hex(0x43222a))
		panel(u+.006, .037, u+.07, .273, hex(0x8e3820))
		panel(u+.009, .043, u+.067, .252, hex(0xff9732).mul(.9))
		panel(u+.01, .054, u+.064, .242, hex(0x341c2a))
		if k%4 == 0 {
			panel(u+.015, .071, u+.06, .222, hex(0x0a8397))
			for j := 0; j < 11; j++ {
				q := u + .016 + .004*float64(j)
				p := wall(q, .079)
				a := wall(u+.037, .166)
				l.line(p, a, 2.1, bronze)
			}
			p := wall(u+.038, .175)
			l.oval(p, 15, 19, lampGold)
			l.oval(p.add(V(7, 4)), 10, 13, ink)
		} else {
			panel(u+.013, .113, u+.062, .23, hex(0xffbb61).mul(.84))
			panel(u+.015, .12, u+.058, .208, hex(0xbc4c1e))
			panel(u+.033, .043, u+.038, .242, ink)
			panel(u+.019, .083, u+.024, .135, gold)
			panel(u+.049, .083, u+.054, .135, gold)
		}
		panel(u+.07, .019, u+.081, .31, hex(0x8c4640))
		panel(u+.071, .019, u+.074, .31, gold)
	}
	for i := 0; i < 4; i++ {
		v := float64(i) * .008
		panel(-.053, v, 1, v+.008, hex(0x34242d))
		panel(-.053, v+.006, 1, v+.008, bronze)
	}
	// Piers separate the bays. Tropical planters occupy two of the alcoves.
	for i := 0; i < 5; i++ {
		u := -.042 + .247*float64(i)
		panel(u, .023, u+.019, .311, hex(0x412329))
		panel(u+.003, .024, u+.006, .308, bronze)
		panel(u+.012, .024, u+.014, .308, bronze)
		p := wall(u+.01, .19)
		l.rect(p.x-3, p.y-21, 6, 42, lampWhite, 1)
		l.haze(p.x, p.y, 49, lampGold.mul(.81))
		if i%2 == 0 {
			x := p.x + 27
			y := roadLine(x) - 10
			l.fill([]P{V(x-17, y), V(x+12, y), V(x+17, y-33), V(x-22, y-33)}, hex(0x403031))
			l.line(V(x-24, y-34), V(x+18, y-34), 5, bronze)
			for j := 0; j < 44; j++ {
				k := i*183 + j*17
				f := rand(k)
				v := hash(k + 11)
				end := V(x+53*f, y-32-47*v+11*abs(f))
				l.bez(Curve{V(x, y-33), V(x+3*f, y-71), end.add(V(-3, -18)), end}, 3+2*hash(k+7), blend(hex(0x092530), hex(0x43704c), v*.68), 1)
			}
		}
	}
	// A curved projecting marquee, with dark enamel, brass and a glass soffit.
	top := func(u float64) P { return V(675+973*u, 267-146*u+39*sq(1-u)) }
	bottom := func(u float64) P { return top(u).add(V(0, 103+128*u)) }
	l.fill([]P{bottom(0), bottom(1), wall(1, .273), wall(-.04, .273)}, hex(0x793729))
	for i := 0; i < 8; i++ {
		v := float64(i) / 8
		a := lerp(.27, .33, v)
		p0 := lrp(bottom(0), wall(-.04, a), v)
		p1 := lrp(bottom(1), wall(1, a), v)
		l.line(p0, p1, 2.5, ink)
		for j := 0; j < 38; j++ {
			f := float64(j) / 37
			p := lrp(p0, p1, f)
			l.light(p, 1.04+1.32*f, lampWhite.mul(.79))
		}
	}
	edge := func(f, v float64) P { return lrp(top(f), bottom(f), v) }
	strip := func(a, b float64, c C) {
		path := make([]P, 0, 50)
		for j := 0; j <= 24; j++ {
			path = append(path, edge(float64(j)/24, a))
		}
		for j := 24; j >= 0; j-- {
			path = append(path, edge(float64(j)/24, b))
		}
		l.fill(path, c)
	}
	strip(-.095, 1.026, ink)
	strip(-.075, 1, hex(0x771623))
	strip(.14, .837, hex(0x053e54))
	strip(.222, .764, hex(0x0f2137))
	for _, f := range []float64{-.085, .115, .823, .98} {
		strip(f, f+.018, gold)
	}
	for _, f := range []float64{.158, .79} {
		strip(f, f+.021, reef.mul(1.43))
	}
	// Repeated gilded sunburst panels on the unlettered marquee.
	for j := 0; j < 6; j++ {
		u := .086 + float64(j)*.169
		p := edge(u, .75)
		a := .076
		for k := 0; k <= 32; k++ {
			z := pi * float64(k) / 32
			v := u + a*cos(z)
			q := edge(v, .75-.49*sin(z))
			c := gold.mul(.51 + float64(k%3)*.19)
			if k%4 == 0 {
				l.line(p, q, 1.53+2*u, c)
			} else {
				l.line(lrp(p, q, .25), q, .99, c)
			}
			l.line(q, edge(u+a*cos(z+.095), .75-.49*sin(z+.095)), 2.3, gold)
		}
		l.oval(p, 34, 19+17*u, ink)
		l.oval(p, 25, 12+12*u, gold)
		l.oval(p, 17, 9+7*u, lampWhite)
	}
	for _, v := range []float64{.023, .915} {
		for k := 0; k < 61; k++ {
			u := float64(k) / 60
			p := edge(u, v)
			f := float64(k)*.795 - 9*l.t
			if v > .5 {
				f = float64(k)*.795 + 9*l.t
			}
			a := .124 + 1.56*sq(sq(.5+.5*cos(f)))
			l.oval(p, 6+3*u, 6+3*u, ink)
			l.light(p, 3.1+2.6*u, lampWhite.mul(a))
			l.glow(p, 24, 18, lampGold.mul(a*.32))
		}
	}
	// Rounded corner, running neon and the crown ornament.
	p := V(671, 357)
	l.oval(p, 43, 61, ink)
	l.oval(p, 39, 56, bronze)
	l.oval(p, 34, 51, ink)
	for k := 0; k < 15; k++ {
		a := float64(k) * tau / 15
		l.light(p.add(V(39*cos(a), 56*sin(a))), 3.3, lampGold.mul(.9+.62*sin(9*l.t-2*a)))
	}
	for j := 0; j < 6; j++ {
		a := tau * float64(j) / 6
		q := p.add(V(23*cos(a), 31*sin(a)))
		l.line(p, q, 7, gold)
	}
	l.oval(p, 9, 11, ink)
	l.light(p, 5, reef)
	for k := 0; k < 5; k++ {
		x := 780 + float64(k)*187
		y := roadLine(x)
		l.haze(x, y-88, 151, lampGold.mul(.42))
	}
	l.shade(V(706, 495), 171, 118, hex(0x7098a3), .32)
}
func (l lane) road() {
	// Coat the reflected buildings with a second, inverted pass of the auto.
	// Its contact plane is fixed in metres, so the lamp has a genuine parallax.
	source := makeImg(l.w, l.h)
	for i := 0; i < l.w; i++ {
		x := (float64(i) + .5) / l.s
		base := roadLine(x)
		for j := max(0, int((base-92)*l.s)); j < l.h; j++ {
			y := (float64(j) + .5) / l.s
			v := base - abs(y-base)*1.32
			source.p[j*l.w+i] = l.sample(float64(i), v*l.s).pix()
		}
	}
	car(lane{source, l.t}, true).draw()
	a := car(l, false)
	contact := a.proj(0, 0, 0)
	lamp := a.proj(0, .813, 0)
	pool := car(lane{l.Img, 4}, false).proj(0, 0, 0)
	for j := int(529 * l.s); j < l.h; j++ {
		y := (float64(j) + .5) / l.s
		z := (y - 533) / 374
		for i := 0; i < l.w; i++ {
			x := (float64(i) + .5) / l.s
			h := y - roadLine(x)
			if h < 0 {
				continue
			}
			v := noise2(x*.015+l.t*.62, y*.147-l.t*1.24) + .59*noise2(x*.035-l.t*1.16, y*.378+l.t*1.54)
			micro := noise2(x*.086+l.t*3.2, y*.581-l.t*5.1)
			a := noise2(x*.008+l.t*.31, y*.067-l.t*.864)
			u := .27*a + .35*v + .12*micro
			dx, dy := x-pool.x, y-pool.y
			r := math.Sqrt(dx*dx + dy*dy*13)
			ripple := 0.
			if l.t >= 4 {
				d := l.t - 4
				ripple = sin(r*.118-21*d) * bell((r-442*d)/97) * smooth(2.8, .3, d)
			}
			dark := .501 + .222*smooth(534, 768, y)
			col := source.sample((x+(5+11*z)*v)*l.s, (y+(11+123*z)*u+39*ripple)*l.s)
			k := .42 + .24*z
			c := blend(hex(0x13354b), col.mul(.74+.223*v+.135*micro+.38*ripple), dark)
			c = c.add(hex(0x23526b).mul(.12 + .32*u + .33*micro))
			trail := bell((x - lamp.x + (14+z*22)*a) / (11 + 43*z + 11*sq(v)))
			intensity := smooth(contact.y-6, contact.y+48, y) * trail * smooth(5.29, 4.84, l.t)
			c = c.add(lampGold.mul(intensity * (.26 + k + .39*v + .4*micro))).add(lampWhite.mul(sq(intensity) * (.26 + .73*u)))
			if micro > .46 && v > -.04 {
				c = c.add(hex(0x537386).mul((micro - .46) * .63))
			}
			l.p[j*l.w+i] = c.pix()
		}
	}
}
func (l lane) rings() {
	for j := 0; j < 2381; j++ {
		k := j*387 + 86
		u := hash(k + 3)
		x := hash(k+1) * 1610
		y := roadLine(x) + u*(914-roadLine(x))
		v := mod(l.t*(1.7+hash(k+8))+.5*rand(k+37), 1)
		if v > .89 {
			continue
		}
		r := (3 + 20*v) * (.27 + .83*u)
		a := .076*(1-v) + .102*bell(v/.18)
		c := blend(hex(0x70b1db), lampWhite, smooth(770, 1209, x)).mul(a)
		for n := 0; n < 2; n++ {
			z := -1 + 2*float64(n)
			l.emit(V(x-r, y), V(x-.25*r, y+z*r*.205), .73+.93*u, c)
			l.emit(V(x-.25*r, y+z*r*.205), V(x+.52*r, y+z*r*.188), .92+.94*u, c)
			l.emit(V(x+.52*r, y+z*r*.188), V(x+r, y), .73+.91*u, c)
		}
		if v < .24 {
			l.emit(V(x, y), V(x+rand(k+13)*3, y-(.24-v)*46*u), 1.09, c.mul(2.13))
		}
	}
}
func (l lane) downpour(near bool) {
	count := 8429
	if near {
		count = 1031
	}
	for i := 0; i < count; i++ {
		k := i*9213 + 27
		if near {
			k += 24599
		}
		f := hash(k + 7)
		length := 8 + sq(f)*21
		if near {
			length = 26 + sq(f)*56
		}
		x0 := hash(k+11) * 1920
		v := (.7 + f*.71)
		if near {
			v *= 1.48
		}
		y := mod(981*hash(k)+l.t*1090*v, 1060) - 112
		x := mod(x0-.162*y-13*l.t, 1820) - 82
		if !near && y > roadLine(x)+hash(k+47)*112 {
			continue
		}
		color := R(.53, .75, .96)
		a := .046 + .083*hash(k+66)
		w := .41 + 1.1*sq(f)
		if near {
			a = .027 + .125*hash(k+53)
			w = .69 + 1.61*sq(f)
		}
		if x > 723 && y > 224 {
			color = blend(color, lampWhite, .56)
		}
		l.emit(V(x, y), V(x-length*.184, y+length), w, color.mul(a))
	}
}
func (l lane) splash() {
	a := car(l, false)
	tyre := a.proj(0, 0, 0)
	w := a.width(0, 0)
	// Small steady bow waves precede the deep water.
	if l.t < 4.87 {
		for j := 0; j < 435; j++ {
			k := j*317 + 992
			t := mod(l.t*4+hash(k), 1)
			dir := rand(k + 3)
			x := (.1 + hash(k+4)*.43*t) * math.Copysign(1, dir)
			y := -.35 * hash(k+23) * t * (1 - t)
			p := tyre.add(V(x*w, y*w))
			l.emit(p, p.add(V(dir*w*.034, (-.5+t)*w*.027)), w*.0041, blend(lampWhite, hex(0x69a5bf), hash(k+19)).mul(.25*(1-t)))
		}
	}
	if l.t < 3.983 {
		return
	}
	d := l.t - 3.983
	center := car(lane{l.Img, 4}, false).proj(0, 0, 0)
	tint := func(x float64) C { return blend(hex(0x77bdda), lampWhite, .82*bell((x-center.x+117)/289)) }
	// Nested expanding rings are foreshortened against the camera.
	for i := 0; i < 8; i++ {
		r := d*(401+float64(i)*32) - float64(i)*28
		if r < 0 {
			continue
		}
		for j := 0; j < 116; j++ {
			u := float64(j) * tau / 116
			point := func(u float64) P { return center.add(V(r*cos(u), .193*r*sin(u)+2*sin(35*u-3*d))) }
			p := point(u)
			q := point(u + .056)
			l.emit(p, q, 1+2.4*abs(sin(u)), tint(p.x).mul(.33*smooth(2.5, .3, d)*(.68+.32*sin(18*u))))
		}
	}
	// The sides of the translucent sheet are ruled by paths of water
	// launched at different angles, with holes opening as the sheet thins.
	for _, side := range []float64{-1, 1} {
		for layer := 0; layer < 3; layer++ {
			lag := float64(layer) * .042
			age := d - lag
			if age <= 0 || age > 1.02 {
				continue
			}
			height := 1 - float64(layer)*.19
			fn := func(u float64) P {
				k := u*36 + float64(layer*73) + side*73
				speed := 174 + 1241*u
				y0 := 1443 * (.31 + .83*sq(sin(u*pi*.84)) + .158*noise(k) + .094*noise(k*2.83)) * height
				x := side*(29+speed*age+12*noise(k*1.23)) - 196*age
				y := -y0*age + 1586*age*age + 25*sq(u)
				return center.add(V(x, min(15, y)))
			}
			for j := 0; j < 518; j++ {
				u := float64(j) / 518
				k := j*379 + layer*713 + int(side)*561
				p := fn(u)
				if p.y > center.y+2 {
					continue
				}
				base := V(center.x+side*(31+age*(78+622*u)+rand(k+71)*26)-236*age, center.y+19*rand(k+57))
				v := .37 + .39*noise(u*61+side*95+float64(layer)*24)
				a := smooth(.94, .13, age)
				c := tint(p.x)
				if v > .12 {
					broad := 1 + 2.7*hash(k+17)
					mid := lrp(base, p, .29)
					mid.x -= side * 32 * age
					path := Curve{base, mid.add(V(0, -84*age)), lrp(base, p, .71).add(V(side*(38*age), -53*age)), p}
					prev := base
					for h := 1; h <= 10; h++ {
						q := path.at(float64(h) * .1)
						a0 := a * v * (.041 + .071*hash(k+19*h)) * (.44 + .74*float64(h)/10)
						l.stroke(prev, q, broad, c.mul(a0), a0*.74)
						prev = q
					}
					if hash(k+13) > .67 {
						l.emit(p, p.add(V(-side*7, 6+rand(k+2)*6)), .8+hash(k+55), c.mul(a*.64))
					}
				}
				if hash(k+201) > .39 {
					b := p.add(V(rand(k+5)*12, rand(k+2)*22))
					l.glow(b, 2.31, 2.3, c.mul(a))
				}
			}
		}
	}
	// Individual droplets leave the sheet on ballistic tracks.
	for i := 0; i < 6157; i++ {
		k := i*863 + 223
		u := hash(k + 11)
		side := math.Copysign(1, rand(k+37))
		t := d - .173*sq(hash(k+53))
		if t < 0 || t > 1.48 {
			continue
		}
		vx := side*(193+1351*u+189*rand(k+8)) - 219
		vy := 301 + 918*hash(k+36) + 693*sin(pi*u)
		gravity := 1420 + hash(k+75)*610
		p := V(center.x+side*(17+64*hash(k+67))+vx*t, center.y+43*rand(k+85)*t-vy*t+gravity*t*t)
		if p.y > center.y+abs(vx)*t*.102 {
			continue
		}
		size := .48 + 2.73*sq(hash(k+65))
		length := .0014 + .004*hash(k+17)
		c := tint(p.x).mul((.25 + .83*hash(k+29)) * smooth(1.39, .41, t))
		l.emit(p, p.add(V(vx*length, (2*gravity*t-vy)*length)), size, c.mul(.53))
		if i%9 == 0 {
			l.glow(p, size*3, size*3, c.mul(.236))
		}
	}
}

// Focus shifts to the approaching vehicle, then back to the marquees.
func (l lane) rack() {
	blur := l.s * (.32 + 1.93*smooth(2.21, 4.68, l.t)*smooth(5.89, 5.02, l.t))
	n := min(l.h, int(649*l.s))
	tmp := make([]Pix, l.w*n)
	radius := int(blur) + 1
	for j := 0; j < n; j++ {
		for i := 0; i < l.w; i++ {
			v := C{}
			scale := 0.
			for x := -radius; x <= radius; x++ {
				w := max(0, 1-abs(float64(x))/(blur+1))
				v = v.add(l.p[j*l.w+min(l.w-1, max(0, i+x))].col().mul(w))
				scale += w
			}
			tmp[j*l.w+i] = v.mul(1 / scale).pix()
		}
	}
	for j := 0; j < n; j++ {
		for i := 0; i < l.w; i++ {
			v := C{}
			scale := 0.
			for y := -radius; y <= radius; y++ {
				w := max(0, 1-abs(float64(y))/(blur+1))
				v = v.add(tmp[min(n-1, max(0, j+y))*l.w+i].col().mul(w))
				scale += w
			}
			l.p[j*l.w+i] = v.mul(1 / scale).pix()
		}
	}
}
func matinee(im *Img, t float64) {
	l := lane{im, t}
	l.bg()
	l.flats()
	l.cinema()
	l.umbrella(1021, roadLine(1021), .66, -5, hex(0xc4212c))
	l.umbrella(1288, roadLine(1288), .71, 2, hex(0x082438))
	l.umbrella(1368, roadLine(1368), .79, 5, hex(0x18939a))
	l.bazaar()
	l.umbrella(377, roadLine(377), .73, 4, hex(0xba2731))
	l.umbrella(454, roadLine(454), .592, -7, hex(0x1c3545))
	l.shade(V(601, 476), 257, 194, hex(0x7695a4), .23)
	l.shade(V(213, 425), 351, 241, hex(0x305768), .182)
	l.shade(V(1331, 492), 393, 123, hex(0xa54724), .141)
	l.rack()
	l.road()
	l.rings()
	l.downpour(false)
	a := car(l, false)
	if t < 5.43 {
		p := a.proj(0, 0, .6)
		w := a.width(0, .6)
		l.shade(p, 1.107*w, .194*w, hex(0x020c19), .704)
		for _, x := range []float64{-.67, .67} {
			q := a.proj(x, 0, 1.83)
			l.shade(q, .42*w, .052*w, hex(0x000911), .637)
		}
	}
	a.draw()
	l.splash()
	l.downpour(true)
	im.bloom(4, .18, .697)
	im.bloom(23, .33, .52)
	for i, v := range im.p {
		x := float64(i%im.w)/float64(im.w) - .51
		y := float64(i/im.w)/float64(im.h) - .54
		c := v.col().mul(1.02 - .61*sq(x) - .55*sq(y))
		if c.r > .79 {
			c.r = .79 + .21*sat((c.r-.79)*4.76)
		}
		if c.g > .79 {
			c.g = .79 + .21*sat((c.g-.79)*4.76)
		}
		if c.b > .8 {
			c.b = .8 + .2*sat((c.b-.8)*5)
		}
		im.p[i] = c.add(gray(.013 * rand(i))).pix()
	}
}
