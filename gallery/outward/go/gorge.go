package main

// Two broken ledges pinch the river, then open onto a chain of hanging
// valleys. The fall lips and their streams share the same world coordinates.
type fall struct{ bank, z, width, drop, speed float64 }

var cascades = []fall{
	{-1, 59., 4.1, 17.2, 2.23}, {1, 50.4, 2.94, 12.8, 1.96},
	{-1, 34.7, 2.41, 9.47, 1.61}, {1, 23.4, 2.77, 14.83, 1.81},
	{-1, 75.4, 2.86, 19.6, 1.74}, {1, 89.3, 4.9, 20.6, 2.31},
}

func centre(z float64) float64 {
	return 1.26*sin(.123*z+.31) + 1.72*sin(.069*z+1) + 3.48*s(56, 99, z)*sin(.086*z+.25)
}
func shore(sign, z float64) float64 {
	return centre(z) + sign*(8.12+1.12*sin(.181*z+sign)+.51*noise(.37*z, sign*7)+s(73., 95., z)*4.3)
}
func valley(x, z, step float64) (float64, float64) {
	w := x - centre(z)
	sign := 1.
	if w < 0 {
		sign = -1
	}
	d := sign * (x - shore(sign, z))
	r := rough(.41*x, .38*z)
	if z < 109. {
		bank := crag(.24*x, .19*z, 5, .51)
		cliff := noise(.097*x, .053*z)
		toe := -2.89 + .61*bank + .19*r + 2.54*s(-4.18, -.72, d)
		terrace := 4.1 + 3.28*cliff + 3.46*bank + .88*r
		ridge := max(1., 17.+.16*d+9.21*rough(.074*x, .091*z)+5.74*bank)
		h := mix(toe, terrace, s(-1.1, 1.48, d+.58*r))
		h = mix(h, ridge, s(.67, 10.84, d+1.9*bank))
		h += s(6, 27, d) * (14.3 + 9.94*rough(.067*x, .121*z))
		for _, p := range cascades {
			if sign != p.bank || abs(p.z-z) > p.width*1.75 {
				continue
			}
			l := s(1.75, .91, abs(z-p.z)/p.width)
			plunge := mix(-2.95+.31*r, p.drop+.31*r+.29*bank, s(-.33, .61, d+.07*r))
			h = mix(h, plunge, l*s(6.5, 1.83, d))
		}
		return h, bank
	}
	b := crag(.103*x, .085*z, 7, .52)
	var summit float64 = -4
	for _, p := range []V{{-35, 35, 134}, {43, 34, 139}, {-9, 58.7, 211}, {24, 43.6, 195}, {-45, 50.3, 233}, {58, 64., 213}, {-12, 83.8, 293}} {
		v := p.y - 1.26*abs(x-p.x+.29*(z-p.z)) - .74*abs(z-p.z)
		summit = max(summit, v)
	}
	summit += 4.44*b + .47*r + 2.31*rough(.093*x, .081*z)
	return mix(-3, summit, s(109, 122, z)), b
}
func colour(p patch) V {
	if p.z > 109 {
		ice := s(.24, .71, p.n.y+.3*p.mat+.014*(p.h-39.))
		shade := clamp(.19 + .48*p.sun + .47*safe(-p.n.x) + .16*p.curve + .08*p.mat)
		return rgb(0x102b46).mix(rgb(0x99adc5), ice*.74).mix(rgb(0xffd39c).mix(V{265, 259, 214}, ice), shade*ice).scale(.79 + .32*shade)
	}
	light := clamp(.53*p.shadow + .41*p.sun + .13*p.curve + .21*p.n.y)
	dark := rgb(0x061923).mix(rgb(0x79644c), .75*light+.16*p.n.y)
	moss := rgb(0x0c3b35).mix(rgb(0xbbca52), clamp(.24+.53*light+.27*p.mat))
	green := s(.13, .83, p.n.y+.4*p.mat+.23*noise(.53*p.x, .37*p.z)) * s(-.07, .76, p.h)
	c := dark.mix(moss, green)
	c = c.scale(.64+.29*p.occlusion+.28*light).plus(V{52, 38, 13}, p.sun*p.shadow)
	return c
}
func (f *film) rock() {
	for y := 0; y < f.h; y++ {
		v := (f.horizon - float64(y) - .5) / f.focus
		for x := 0; x < f.w; x++ {
			i := y*f.w + x
			d := float64(f.dep[i])
			if d > 103 {
				continue
			}
			Y := f.eye.y + d*v
			if Y < -.08 {
				continue
			}
			X := f.eye.x + d*(f.pan+(float64(x)+.5-.5*float64(f.w))/f.focus)
			Z := f.eye.z + d
			a, b := f.cliff.sample(.076*(X+.69*Z), .068*(Y+.083*Z-.13*X), d*.074/f.focus)
			h, l := f.leaf.sample(.087*(Z-.24*X), .094*(Y-.24*X), d*.087/f.focus)
			m := s(.15, 1.64, b+.55*l+.67*noise(.55*Z, .219*Y)) * s(.0, .78, Y)
			c := f.img[i].scale(max(.08, .87+.32*a+.139*b+.092*h))
			leaf := rgb(0x092926).mix(rgb(0xadca48), s(-.8, 2.18, .86*h+.52*a+.31*l))
			f.img[i] = c.mix(leaf, m*.81)
		}
	}
}
func (f *film) spruce() {
	for j := 0; j < 2146; j++ {
		k := j*9 + 7
		z := 14 + 97*rng(k)
		if z < f.eye.z+4 {
			continue
		}
		x := centre(z) + (8.48+18*pow4(rng(k+1)))*float64(2*(j%2)-1)
		y := f.land.point(x, z)
		d := z - f.eye.z
		if y < .61 || y > 28 || y > f.eye.y+d*.43 {
			continue
		}
		if abs(x-f.eye.x-f.pan*d) > d*.84+1.32 {
			continue
		}
		f.conifer(V{x, y - .13, z}, .69+2.77*rng(k+2), k)
	}
}
func (f *film) light() {
	start := 0
	if f.reflected {
		start = max(0, int(f.horizon-.093*f.focus))
	}
	for j := start; j < f.h; j++ {
		v := (f.horizon - float64(j) - .5) / f.focus
		if f.reflected {
			v = -v
		}
		for i := 0; i < f.w; i++ {
			id := j*f.w + i
			u := (float64(i)+.5-.5*float64(f.w))/f.focus + f.pan
			d := float64(f.dep[id])
			c := f.img[id]
			a, b := u-f.sun.x, v-f.sun.y
			r := sq(a) + sq(b)
			if d > 1e5 {
				c = rgb(0xffdeb3).mix(rgb(0x408abd), s(-.03, .33, v))
				px, py := .257*u/(v+.139)+.039*f.t, .19/(v+.139)
				q, t := f.ripples.read(px*.31, py*.24)
				c = c.mix(rgb(0xffebce), .55*s(.14, .82, q+.32*t))
				c = c.plus(V{276, 201, 114}, .43/(1+37*r)+.64/(1+661*r)+2.13*s(.014, .012, sqrt(r)))
			} else {
				source := bell(a*5.71) * bell(b*4.9)
				fog := rgb(0x76aaaa).mix(rgb(0xffd492), source)
				c = c.mix(fog, fogFactor(.0068*d))
				if d > 16 && v < .239 {
					sine := a / (.307 - v)
					shaft := safe(.31 + .54*noise(7*sine+.168*f.t, 1.47) + .31*noise(32*sine, .062*f.t))
					beam := s(16, 83, d) * s(.62, .0, abs(a)) * .346 * s(.239, .129, v)
					c = c.plus(V{187, 136, 57}, beam*shaft)
				}
				c = c.plus(V{166, 128, 64}, .47/(1+83*r)*fogFactor(d*.026))
			}
			f.img[id] = c
		}
	}
}
