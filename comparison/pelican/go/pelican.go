package main

import "math"

var (
	pearl     = rgb(0xfff9ed)
	ivory     = rgb(0xf8f1df)
	buff      = rgb(0xf1dfc7)
	cream     = rgb(0xffedc6)
	tangerine = rgb(0xff8a28)
	apricot   = rgb(0xffbe49)
	vermilion = rgb(0xea5626)
)

func bird() {
	for _, s := range sides {
		leg(s)
	}
	torso()
	bill()
	for _, s := range sides {
		watch(s)
	}
	plumage()
}

type contour struct{ y, l, r, z float64 }

var profile = [...]contour{
	{1.739, -.62, -.534, .047}, {1.79, -.979, -.106, .277}, {1.959, -1.287, .224, .455},
	{2.224, -1.473, .426, .588}, {2.425, -1.526, .484, .601}, {2.624, -1.39, .47, .542},
	{2.748, -.99, .418, .437}, {2.84, -.43, .369, .356}, {2.943, -.164, .347, .315},
	{3.116, -.151, .434, .328}, {3.259, -.086, .617, .373}, {3.412, .032, .776, .403},
	{3.535, .131, .804, .371}, {3.65, .254, .658, .21},
}

func cubic(a, b, c, d, t float64) float64 {
	return b + .5*t*((c-a)+t*((2*a-5*b+4*c-d)+t*((3*b-a)-3*c+d)))
}
func torso() {
	shell(feather, 84, 68, torsoSection, func(u, a float64) V {
		white := buff.to(pearl, gate(.028, .452, u))
		return white.mul(1 - .117*gate(.54, .16, u)*gate(.22, .69, math.Abs(sn(a))))
	})
	oval(facePos(O), faceDir(X.mul(.508)), faceDir(Y.mul(.458)), faceDir(Z.mul(.439)), pearl, feather, 72)
	breast()
}
func torsoSection(u float64) section {
	end := len(profile) - 1
	v := u * float64(end)
	i := min(end-1, int(v))
	t := v - float64(i)
	a, b, c, d := profile[max(0, i-1)], profile[i], profile[i+1], profile[min(end, i+2)]
	l := cubic(a.l, b.l, c.l, d.l, t)
	r := cubic(a.r, b.r, c.r, d.r, t)
	z := cubic(a.z, b.z, c.z, d.z, t)
	y := cubic(a.y, b.y, c.y, d.y, t)
	p := bodyPos(V{(l + r) * .5, y, 0})
	return section{p, bodyPos(V{r, y, 0}).sub(p), bodyPos(V{(l + r) * .5, y, z}).sub(p)}
}
func breast() {
	// Soft rows run down each side of the curved neck into the breast.
	for _, sign := range sides {
		for j := 0; j < 3; j++ {
			for i := 0; i < 6; i++ {
				u := float64(i) / 5
				theta := (.432 + 1.207*u + .077*sn(float64(j)*pi/2)) * sign
				v := .817 - .119*float64(j) + .029*cs(3.213*u)
				normal := V{cs(theta), 0, sn(theta)}
				sample := func(q float64) V {
					sec := torsoSection(v - .135*q)
					a := theta + sign*.337*q
					return sec.p.plus(sec.a, cs(a)).plus(sec.b, sn(a))
				}
				p, r := sample(0).plus(normal, -.036), sample(1).plus(normal, .003)
				center := sample(.5).plus(normal, .009)
				sideways := V{-sn(theta), 0, cs(theta)}
				quill(p, r, center.sub(p.to(r, .5)).mul(2), sideways, .073+.009*float64(j), .017, ivory, pearl, false)
			}
		}
	}
}
func leg(s float64) {
	p := pedal(s)
	hip := bodyPos(V{-.176, 1.936, .361 * s})
	heel := p.add(V{-.098, .114, .017 * s})
	d := heel.sub(hip)
	a, b := .806, .797
	h := d.len()
	along := clamp((a*a+h*h-b*b)/(2*h), 0, a)
	offset := math.Sqrt(max(0, a*a-along*along))
	joint := hip.plus(d.unit(), along).plus(V{d.y, -d.x, 0}.unit(), offset*.91)
	joint.z += .052 * s
	cone(hip, joint, .101, .066, vermilion, satin, 16)
	cone(joint, heel, .072, .052, tangerine, satin, 26)
	bead(joint, .084, vermilion, satin, 20)
	// Feathered thighs and rounded hocks.
	axis := joint.sub(hip).unit()
	u := axis.cross(Z).unit()
	v := u.cross(axis)
	oval(hip.plus(axis, .089), axis.mul(.311), u.mul(.172), v.mul(.17), ivory, feather, 28)
	for k := -2; k < 3; k++ {
		f := float64(k) * .43
		oval(hip.plus(axis, .187-.052*f*f).plus(u, .116*sn(f)).plus(v, .117*cs(f)*s), axis.mul(.183), u.mul(.057), v.mul(.046), ivory, feather, 14)
	}
	axis = heel.sub(joint).unit()
	u = axis.cross(Z).unit()
	v = u.cross(axis)
	for i := 0; i < 7; i++ {
		t := .825 + .022*float64(i)
		torus(joint.to(heel, t), u, v, mix(.071, .053, t), .004, .006, 0, tau, rgb(0xda5521), satin, 12, 6)
	}
	bead(heel, .073, tangerine, satin, 18)
	// Each foot flattens on the platform and its outer toes flex in the air.
	press := .5 + .5*cs(phase)*s
	point := func(a, b float64) V {
		spread := .195 + .055*press
		return p.add(V{-.116 + a*(.399-.059*b*b+.015*s*b), .082 - .025*sn(a*1.57) - .026*a*a*b*b - .095*a*b*s + .021*sq(1-press)*a*a, .013*s + b*(.041+a*spread)})
	}
	for k := -1; k <= 1; k++ {
		w := float64(k)
		bead(point(0, w), .044, tangerine, satin, 14)
		tube(func(t float64) V { return point(t, w) }, .043, .022, tangerine, satin, 16, 14)
		tip := point(1, w)
		bead(tip, .023, tangerine, satin, 12)
		tube(path(tip, tip.plus(X, .024), tip.add(V{.041, -.005, .01 * w}), tip.add(V{.043, -.027, .017 * w})), .014, .001, rgb(0xd55623), satin, 6, 6)
	}
	for k := -1; k < 1; k++ {
		base := len(pts)
		for i := 0; i <= 10; i++ {
			a := float64(i) / 10
			for j := 0; j <= 8; j++ {
				b := float64(j) / 8
				q := sn(pi * b)
				w := float64(k) + b
				g := point(a*(1-.123*q), w).plus(Y, .018*q*sn(a*pi))
				vert(g, V{.11, 1, .39*s - .26*cs(pi*b)}.unit(), tangerine.to(rgb(0xff5821), a*.81).to(apricot, .81*q), satin)
			}
		}
		sew(base, 10, 8)
	}
	tube(path(heel, heel.add(V{-.024, -.051, 0}), p.add(V{-.139, .024, 0}), p.add(V{-.179, -.005, 0})), .052, .018, vermilion, satin, 9, 8)
}
func bill() {
	beat := sn(phase*2 - .93)
	swell := .037*beat + .104*startle + .062*sn(t*18)*bell(t, 3.64, .584) + .046*pride
	gap := .135 * gate(3.132, 3.402, t) * (1 - gate(3.776, 4.128, t))
	var center = func(a float64) V { return V{.015 + 1.948*a, -.083 - .176*a - .062*sn(pi*a) - .041*gate(.932, 1, a), 0} }
	width := func(a float64) float64 {
		if a < 0 {
			return .466 * math.Sqrt(max(.0001, 1-sq(a/.063)))
		}
		return (.432 - .365*a - .063*sn(pi*a) + .034*gate(.213, 0, a)) * math.Sqrt(max(.008, 1-sq(gate(.941, 1, a))))
	}
	lip := func(a, q float64) V {
		p := center(a)
		p.y -= q * gap * a
		return facePos(p)
	}
	for _, s := range sides {
		// Buttress the mouth corners with a continuous patch of bare cheek.
		oval(facePos(V{.051, -.118, .328 * s}), faceDir(X.mul(.187)), faceDir(Y.mul(.112)), faceDir(Z.mul(.103)), tangerine, satin, 40)
	}
	// Fine, slightly arched hard upper mandible with a dorsal highlight.
	shell(satin, 82, 44, func(u float64) section {
		u = 1.063*u - .063
		h := (.217 - .161*u) * math.Sqrt(max(.001, 1-sq(gate(.928, 1, u))))
		return section{lip(u, 0).plus(faceDir(Y), h*.316), faceDir(Y.mul(h * .653)), faceDir(Z.mul(width(u)))}
	}, func(u, a float64) V {
		return rgb(0xff9329).to(rgb(0xffd655), sat(.55+.6*cs(a))).to(vermilion, .93*gate(.898, 1, u)).to(vermilion, .51*gate(.27, 0, u))
	})
	tube(func(a float64) V { u := a*.864 + .088; return lip(u, 0).plus(faceDir(Y), (.217-.161*u)*.967) }, .014, .006, rgb(0xffdc7c), satin, 38, 8)
	// Flexible gular pouch, a hollow-looking pear section tapering to the hook.
	pouch := func(u, a float64) V {
		h := .055 + .111*(1-u) + (.418+swell)*math.Pow(max(.0002, sn(pi*u)), .72)*(1-.57*u)
		h *= math.Sqrt(max(.001, 1-sq(gate(.93, 1, u))))
		p := lip(u, 1)
		w := width(u) * (.973 + .078*sn(pi*u))
		s, c := math.Sincos(a)
		rib := .993 + .007*cs(a*21)*sn(pi*u)
		return p.plus(faceDir(Y), -h*(.352+.642*c)*rib).plus(faceDir(Z), s*w*rib)
	}
	base := len(pts)
	for i := 0; i <= 80; i++ {
		u := 1.063*float64(i)/80 - .063
		for j := 0; j <= 72; j++ {
			a := tau * float64(j) / 72
			p := pouch(u, a)
			n := pouch(u, a+.001).sub(pouch(u, a-.001)).cross(pouch(min(u+.001, 1), a).sub(pouch(max(-.063, u-.001), a))).unit()
			c := rgb(0xffc748).to(rgb(0xfa542c), sat(cs(a)*.87+.136+.088*sn(pi*u)))
			c = c.mul(.985 + .015*cs(a*21))
			vert(p, n, c, satin)
		}
	}
	sew(base, 80, 72)
	for _, s := range sides {
		curve := func(u, q float64) V { return lip(u, q).plus(faceDir(Z), width(u)*s*1.001).plus(faceDir(Y), -.006) }
		if gap > .002 {
			// Only the moist inside of the open bill is visible from this side.
			start := len(pts)
			for i := 0; i <= 48; i++ {
				u := float64(i) / 48
				for j := 0; j <= 1; j++ {
					vert(curve(u, float64(j)).plus(faceDir(Z), -s*.05*(1-u)), faceDir(Z.mul(s)), rgb(0x812836), satin)
				}
			}
			sew(start, 48, 1)
		}
		bead(curve(0, 1).plus(faceDir(Y), -.022), .027, apricot, satin, 18)
		bead(curve(0, 0).plus(faceDir(Y), .023), .017, tangerine, satin, 16)
		tube(func(a float64) V { return curve(a, 1).plus(faceDir(Y), -.022) }, .027, .017, apricot, satin, 50, 10)
		tube(func(a float64) V { return curve(a, 0) }, .022, .008, rgb(0xa43821), leather, 56, 10)
		tube(func(a float64) V { return curve(a, 0).plus(faceDir(Y), .023) }, .017, .01, tangerine, satin, 48, 8)
		tube(path(curve(.017, 0), facePos(V{-.011, -.083, .481 * s}), facePos(V{-.072, -.039, .414 * s}), facePos(V{-.084, -.026, .387 * s})), .021, .004, rgb(0x9f321e), satin, 16, 10)
		for k := 0; k < 6; k++ {
			w := float64(k) / 5
			a := (.462 + .95*w) * s
			tube(func(r float64) V {
				u := .121 + .046*w + .664*r
				return pouch(u, a+.049*sn(pi*u))
			}, .00192, .0004, rgb(0xf27633).to(apricot, .781*w), satin, 28, 5)
		}
		tube(func(a float64) V {
			u := .191 + .101*a
			return lip(u, 0).plus(faceDir(Y), (.217-.161*u)*(.683+.043*sn(pi*a))).plus(faceDir(Z), width(u)*.81*s)
		}, .011, .002, rgb(0xbe5118), satin, 16, 10)
	}
	p := lip(.961, 0)
	tube(path(p.plus(faceDir(Y), .043), p.add(faceDir(V{.093, .051, 0})), p.add(faceDir(V{.135, -.082, 0})), p.add(faceDir(V{.071, -.114, 0}))), .047, .008, vermilion, satin, 18, 12)
}
