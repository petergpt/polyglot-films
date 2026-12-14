package main

import "math"

var (
	midnight = rgb(0x202336)
	ink      = rgb(0x343b56)
	chalk    = rgb(0xfffcf1)
	glacier  = rgb(0xdfebed)
)

// A quill is an asymmetric spindle. Its shaft follows the bow of the vane.
// The local long axis and normal both evolve along its length.
func quill(a, b, bow, axis V, width, depth float64, c, d V, rachis bool) {
	mid := a.to(b, .5).add(bow)
	shape := func(t float64) section {
		p := arc(a, mid, b, t)
		along := a.to(mid, t).sub(mid.to(b, t)).unit()
		normal := along.cross(axis).unit()
		wing := normal.cross(along)
		w := math.Sqrt(max(.00003, 4*t*(1-t))) * (.735 + .41*t)
		return section{p, wing.mul(width * w), normal.mul(depth * w)}
	}
	rows, cols := 12, 8
	if rachis {
		rows, cols = 27, 12
	}
	shell(feather, rows, cols, shape, func(u, r float64) V {
		col := c.to(d, gate(.135, .945, u))
		if rachis && d.z < 125 {
			col = ivory.to(c, gate(.035, .361, u)).to(d, gate(.527, 1, u))
		}
		return col.mul(.913 + .087*math.Abs(sn(r)))
	})
	if rachis {
		tube(func(t float64) V {
			q := shape(t*.872 + .067)
			if q.b.z < 0 {
				q.b = q.b.mul(-1)
			}
			return q.p.plus(q.b, .991)
		}, .0042, .0008, c.to(ivory, .21), feather, 14, 5)
		if a.z > .256 {
			for j := 0; j < 13; j++ {
				for _, s := range sides {
					source := .193 + .048*float64(j) + .017*hash(j+int(17*c.y))
					end := .122 + .093*hash(j+17)
					tint := c.to(d, .411)
					if d.z < 127 {
						tint = tint.to(rgb(0x94a5c7), .119)
					} else {
						tint = tint.to(rgb(0xaabecb), .147)
					}
					base := len(pts)
					for i := 0; i <= 7; i++ {
						f := float64(i) / 7
						q := shape(min(source+end*f, .996))
						if q.b.z < 0 {
							q.b = q.b.mul(-1)
						}
						u := .103 + .804*f
						p := q.p.plus(q.b, math.Sqrt(1-u*u)).plus(q.a, u*s)
						n := q.b.unit().plus(q.a.unit(), .43*u*s).unit()
						v := q.a.unit().mul(.0014 * sn(pi*f))
						vert(p.add(v), n, tint, feather)
						vert(p.sub(v), n, tint, feather)
					}
					sew(base, 7, 1)
				}
			}
		}
	}
}
func mantle(p V) V {
	return neutralBody.add(hips).add(p.sub(neutralBody).turn(.019*sn(phase) + .027*pride - .086*startle))
}
func plumage() {
	ruffle := bell(t, 3.444, .502)
	for j := -5; j < 6; j++ {
		u := float64(j) / 5
		a := mantle(V{-1.034, 2.349, .184 * u})
		lift := .131*ruffle + .036*sn(phase*2+u) + .024*cs(t*16+5*u)*ruffle
		b := mantle(V{-1.986 + .207*u*u, 2.604 + .17*(1-u*u) + lift, .493 * u})
		quill(a, b, V{0, -.077, .019 * u}, V{0, .37 * u, 1}, .129, .048, ivory, chalk, true)
	}
	for _, s := range sides {
		balance(s)
	}
	// Back-swept crest, with a delayed flick in the wind.
	for j := -4; j <= 4; j++ {
		u := float64(j) / 4
		lift := .085*ruffle + .036*sn(t*11+u)*ruffle + .021*cs(phase*2+u)
		a := facePos(V{.022, .301, .155 * u})
		b := facePos(V{-.797 + .249*u*u, .368 - .235*u*u + lift, .347 * u})
		quill(a, b, faceDir(V{0, .194 + .043*cs(u*5), .038 * u}), faceDir(V{.08, -.52 * u, 1}), .096, .042, cream, chalk, false)
	}
	for _, s := range sides {
		for j := 0; j < 6; j++ {
			u := float64(j) / 5
			a := facePos(V{-.063, .19 - .314*u, .363 * s})
			b := facePos(V{-.687 + .22*u - .053*sn(6*u), .229 - .587*u + .047*sn(t*11+4*u)*ruffle, .242 * s})
			quill(a, b, faceDir(V{0, -.167*u + .021*sn(7*u), .152 * s}), faceDir(Y), .081-.02*u, .03, ivory, chalk, false)
		}
	}
}

// The two wrists follow different arcs. The visible wing fans aft into
// the wind while the other wing rises, rolling over the far shoulder.
func wingPoint(fold, open V, s, amount float64) V {
	if s < 0 {
		fold.z *= -1
		x, y, z := open.x+.117, open.y-2.473, open.z-.413
		open = V{-.117 + 1.143*y + .589*z - .316*x, 2.473 - .962*x + .064*y, -.413 - .807*z + .427*x}
	}
	w := sn(amount * pi)
	p := fold.to(open, amount)
	span := clamp((open.sub(V{-.117, 2.473, .413 * s})).len()*.41, 0, 1)
	p.y += w * (.403 + .082*sn(t*9)) * span
	p.z += s * w * (.331 + .511*gate(0, -1, s)) * span
	p.y += amount * (.093*sn(9*t+span*2.9) - .027*cs(16*t)) * span
	return mantle(p)
}
func reach(s, delay float64) float64 {
	q := t - delay
	if s < 0 {
		q += .055 + .086*gate(3.759, 4.048, t)
	}
	return gate(3.081, 3.621, q) * (1 - gate(4.008, 4.796, q))
}
func balance(s float64) {
	// The dark hand feathers separate perceptibly at the ends of the stroke.
	for i := 9; i >= 0; i-- {
		u := float64(i) / 9
		theta := .817 - 1.569*u
		a, b := reach(s, .011+.057*u), reach(s, .055+.127*u)
		fold0 := V{-.917 + .354*u, 2.534 - .33*u, .438 + .083*u}
		fold1 := V{-2.146 + .831*u, 2.451 - .412*u - .046*sn(pi*u), .141 + .281*u}
		open0 := V{-1.207 + .145*u, 2.975 - .352*u, 1.327 + .053*u}
		open1 := V{-1.192 - (1.423+.093*sn(4.2*u+1))*cs(theta) + .134*u, 2.93 + 1.213*sn(theta) - .169*u, 1.811 - .311*u}
		p := wingPoint(fold0, open0, s, a)
		q := wingPoint(fold1, open1, s, b)
		q.y += .041*sn(phase*2+2*u) + b*.036*cs(15*t-float64(i)*.77)
		d := q.sub(p)
		color := ink.to(midnight, .42+.27*sn(u*15))
		quill(p, q, V{-.041, -.101 + .088*b, .106 * s}, V{d.y, -d.x, 0}, .081+.043*b, .031, color, midnight, true)
	}
	// From wrist to shoulder, the upper arm has a broad airfoil section.
	shell(feather, 34, 20, func(u float64) section {
		a := reach(s, .069*(1-u))
		p := wingPoint(V{-1.287 + 1.353*u, 2.424 + .072*u, .388 + .089*sn(pi*u)}, V{-1.269 + 1.351*u, 2.891 - .412*u + .146*sn(pi*u), 1.201 - .835*u}, s, a)
		r := math.Sqrt(max(.0002, 4*u*(1-u)))
		across := Y
		if s < 0 {
			across = Y.to(X, a).unit()
		}
		return section{p, across.mul((.37 - .093*a) * r), Z.mul(s * (.193 - .037*a) * r)}
	}, solid(ivory))
	// Secondaries, median coverts, lesser coverts and shoulder tuft. The four
	// rows have different widths, lengths, orientations and delayed flex.
	for k, n := range []int{10, 9, 8, 6} {
		for j := 0; j < n; j++ {
			u := float64(j) / float64(n-1)
			q := sn(pi * u)
			r := float64(k)
			a, b := reach(s, .042*(1-u)), reach(s, (.039+.068*(1-u))*(1-r*.21))
			var f0, f1 V
			switch k {
			case 0:
				f0 = V{-.904 + .803*u, 2.584 - .121*u, .481 + .133*q}
				f1 = V{-1.796 + 1.284*u, 2.616 - .552*u - .163*q, .345 + .258*u + .087*q}
			case 1:
				f0 = V{-.654 + .676*u, 2.601 - .103*u, .568 + .062*q}
				f1 = V{-1.404 + 1.103*u, 2.691 - .579*u - .106*q, .455 + .157*u + .087*q}
			case 2:
				f0 = V{-.387 + .426*u, 2.645 - .163*u, .522 + .041*q}
				f1 = V{-1.061 + .959*u, 2.741 - .526*u - .068*q, .51 + .051*u + .163*q}
			case 3:
				f0 = V{-.183 + .225*u, 2.621 - .104*u, .479}
				f1 = V{-.669 + .671*u, 2.733 - .409*u - .035*q, .561 - .079*u + .126*q}
			}
			g0 := V{-1.171 + 1.084*u, 3.05 - .563*u + .217*q, 1.418 - .936*u}
			g1 := V{-2.035 + 1.655*u, 1.971 + .134*u + .178*q, 1.931 - 1.113*u}
			kf := r / 4
			g1 = g1.to(g0, kf).plus(Y, kf*.15).plus(Z, .159*sn(pi*kf))
			g0 = g0.plus(Y, .081*kf).plus(Z, .122*kf)
			p, h := wingPoint(f0, g0, s, a), wingPoint(f1, g1, s, b)
			h.y += (.009 + .027*b) * sn(phase*2+u*3+r*1.3)
			d := h.sub(p)
			width := V{d.y, -d.x, 0}
			tint := glacier.to(ivory, .473+.38*cs(u*7+kf*8))
			quill(p, h, V{-.033 - .073*b, -.029 + .041*b, s * (.202 - .017*r)}, width, .123-.011*r+.037*b, .046, tint, chalk, k < 2)
		}
	}
}
