package main

type letter struct {
	p, a, b, n  V
	curl, twist float64
}

const paperW = 1.46
const paperH = .866

func letterPose(k float64, cam pose) letter {
	sec := (k - hit) / 24.
	lift := s(69, 84, k) * s(125, 99, k)
	skip := s(43, 47, k) * s(57, 47, k)
	tail := s(118, 130, k) * s(144, 131, k)
	dx := sec
	dist := contact - camera(hit).eye.z - 5.32*s(43, 94, k) - .75*s(92, 132, k) + .29*sin(.163*(k-hit))*s(43, 65, k)
	center := V{.68, 0., cam.eye.z + dist}
	if k < hit {
		center.z = contact - .082*(k-hit)
		center.x = .68 - .056*(k-hit)
		center.y = .081 - 2.92*sec + 3.74*sec*sec
	} else {
		center.x = mix(.68, cam.eye.x+dist*(cam.pan+.087*sin(.142*(k-72))-.03), s(43, 76, k))
		center.y = .066 + .15*s(67, 70, k)*s(78, 70, k) + .224*skip + .94*lift + .47*tail + .028*sin(sec*12.31) + .19*lift*sin(.197*k)
	}
	tumble := s(43, 31, k)
	beta := .031 + 1.12*tumble + .21*sin(dx*8.2)*tumble + lift*(.79+.179*sin(.278*k)) + .29*skip + .169*s(67, 71, k)*s(77, 71, k) + .54*tail + .031*sin(k*.31)
	yaw := .17 + .27*sin(.068*k+.79) + .37*tumble*sin(.177*k) + .21*lift*cos(.12*k)
	roll := -.03 + .093*sin(.208*k) + .18*lift*sin(k*.157) + .49*tumble*sin(.236*k)
	right := V{cos(yaw), 0, sin(yaw)}
	upwards := V{-sin(yaw) * cos(beta), sin(beta), cos(yaw) * cos(beta)}
	normal := upwards.cross(right)
	a := right.scale(cos(roll)).plus(upwards, sin(roll))
	b := upwards.scale(cos(roll)).plus(right, -sin(roll))
	return letter{center, a, b, normal, .05 + .063*(tumble+lift), .05 * sin(.248*k)}
}
func (p letter) corner(u, v, t float64) V {
	x, y := (u - .5), (.5 - v)
	curl := p.curl*(2.6*x*x-.38*y+.69*y*sin(5*u+2*t)) + .029*cos(4*u+7*t)*y + 3.17*p.twist*x*y
	return p.p.plus(p.a, x*paperW).plus(p.b, y*paperH).plus(p.n, curl)
}
func (f *film) envelope() {
	if f.k < 18 {
		return
	}
	const nu = 18
	const nv = 12
	p := f.seal
	var prev [nu + 1]V
	for j := 0; j <= nv; j++ {
		v := float64(j) / nv
		var left V
		for i := 0; i <= nu; i++ {
			u := float64(i) / nu
			node := f.project(p.corner(u, v, f.t))
			if i > 0 {
				if j > 0 {
					f.paperTri(prev[i-1], prev[i], node, u-1./nu, v-1./nv, 1./nu, 0, 1./nu, 1./nv)
					f.paperTri(prev[i-1], node, left, u-1./nu, v-1./nv, 1./nu, 1./nv, 0, 1./nv)
				}
				prev[i-1] = left
			}
			left = node
		}
		prev[nu] = left
	}
}
func (f *film) paperTri(a, b, c V, u, v, bu, bv, cu, cv float64) {
	if min(a.z, b.z, c.z) < .3 {
		return
	}
	x0, y0 := max(0, int(min(a.x, b.x, c.x))), max(0, int(min(a.y, b.y, c.y)))
	x1, y1 := min(f.w-1, int(max(a.x, b.x, c.x))), min(f.h-1, int(max(a.y, b.y, c.y)))
	det := (b.y-c.y)*(a.x-c.x) + (c.x-b.x)*(a.y-c.y)
	if abs(det) < 1e-6 {
		return
	}
	for y := y0; y <= y1; y++ {
		for x := x0; x <= x1; x++ {
			xx, yy := float64(x)+.5-c.x, float64(y)+.5-c.y
			i, j := ((b.y-c.y)*xx+(c.x-b.x)*yy)/det, ((c.y-a.y)*xx+(a.x-c.x)*yy)/det
			if i < 0 || j < 0 || i+j > 1 {
				continue
			}
			k := (1 - i - j) / c.z
			i /= a.z
			j /= b.z
			d := 1 / (i + j + k)
			index := y*f.w + x
			if float64(f.dep[index]) <= d {
				continue
			}
			U, V := u+d*(j*bu+k*cu), v+d*(j*bv+k*cv)
			f.dep[index] = float32(d)
			f.img[index] = f.paper(U, V, d/f.focus)
			if !f.reflected {
				f.alpha[index] = 255
			}
		}
	}
}
func (f *film) paper(u, v, pixel float64) V {
	t := f.t
	const ratio = paperW / paperH
	x, y := (u-.5)*ratio, v-.566
	fold := y + .641*abs(x)
	edge := min((.5-abs(u-.5))*ratio, .5-abs(v-.5))
	// Transmitted sunlight is strongest on the single layer above the
	// fold. A little of the green reflected light catches the damp corners.
	fiber := .027*rough(144*u, 103*v) + .011*noise(26*u, 181*v)
	tilt := f.seal.a.y + .43*f.seal.n.x
	shade := .976 + .073*sin(5.8*u+1.97*t-1.1*v) + fiber + .054*f.seal.n.y - .11*tilt*x
	base := V{248, 222, 159}.mix(V{266, 252, 203}, s(.42, .014, v))
	back := s(-pixel, pixel, fold)
	seam := .21 * bell((abs(x)-.966*(v-.217))/.015) * back
	c := base.scale(shade * (1. - .111*back - .073*back*bell((fold-.047)/.062) - .22*bell((fold-.019)/.022) - seam + .129*bell((fold+.013)/.011)))
	if edge < .104 {
		q := u*ratio + .053
		if v > .5 {
			q = -q
		}
		if min(u, 1-u)*ratio < min(v, 1-v) {
			q = v + .089
			if u < .5 {
				q = -q
			}
		}
		q = (q + .58*edge) / .241
		r := frac(q)
		ink := rgb(0xd52a21)
		if r > .5 {
			ink = rgb(0x15508d)
		}
		mark := s(.086, .067, edge) * s(.004, .013, edge) * s(.163, .114, abs(frac(q*2)-.49)*.32)
		c = c.mix(ink.scale(shade), mark)
		c = c.scale(.65 + .35*s(.001, .009, edge))
	}
	wet := s(hit-1, hit+2, f.k) * s(.97, .13, f.seal.p.y) * s(.091, .003, edge) * clamp(.44+.51*noise(33*u, 19*v))
	c = c.mix(c.mul(V{.59, .75, .92}), wet)
	c = c.plus(V{137, 109, 68}, s(.019, .002, edge)*clamp(.86-.67*v-.29*u))
	r := hypot(x, y)
	wax := .131 + .008*rough(x*19, y*21)
	if r < wax+.041 {
		c = c.scale(1 - .61*bell((hypot(x-.008, y-.019)-wax)/.016))
		red := rgb(0x9c1511).mix(rgb(0xfe3920), clamp(.66-2.4*y-1.31*x+.23*noise(17*x, 21*y)))
		shine := bell((x+.036+.055*tilt)/.041) * bell((y+.046+.045*f.seal.n.y)/.018)
		red = red.plus(V{221, 155, 84}, (.37+.41*safe(-7*x-5*y))*bell((r-.105)/.009)+.85*shine).scale(1. - .28*s(.097, .134, r))
		c = c.mix(red, s(wax+pixel, wax-pixel, r))
	}
	return c
}
