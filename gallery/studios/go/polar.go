package main

import "math"

// 12. Aerial curtains fold across a polar lake. A distant meteor crosses
// between them while plates of dark ice carry the lower arc of their light.
func polar(v *world) {
	v.far = 481
	v.offset = 29
	v.radius = 1.12
	v.sunRadius = 0
	v.deep = rgb(0x081328)
	v.shallow = rgb(0x446582)
	v.mirror = 1.26
	v.wave = .11
	v.bloom = .22
	v.contrast = 1.076
	v.vignette = .19
	var curtain []V
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{-1.4 + 3.87*t, 1.81 - .49*t, 1.47 + 3.27*t}, -.091+.17*t, .678-.033*t, .611)
		w, h := f.w, f.h
		if curtain == nil {
			curtain = make([]V, w*h)
		}
		clear(curtain)
		// A narrow luminous strand projects from its lower to its upper edge.
		// Superposition of thousands of strands creates bright folds at tangency.
		for band := 0; band < 3; band++ {
			count := w * 11
			k := float64(band)
			for i := 0; i < count; i++ {
				x := 6.05 * (float64(i)/float64(count) - .5)
				phase := k*7.16 + .94*t + 1.16*x
				dir := x + .062*sin(phase*3.12) + .014*sin(11*x-.61*k+3.8*t)
				z := 1.16 + .59*k + .49*sin(phase*2.24) + .16*sin(x*6.11+3.1*t+1.2*k) + .18*x*cos(2.4*k)
				u := dir / z
				sx := (u-f.pan)*f.focus + .5*float64(w)
				if sx < -.36*f.focus || sx > float64(w)+.36*f.focus {
					continue
				}
				start := (.361 + .121*sin(2*x+2.7*t+k*2.04) + .018*noise(6*x+5*k, t*1.28)) / z
				alt := (.55 + .19*noise(x*5-t*1.5, k) + .04*sin(21*x-t*3.17+k)) / z
				bright := .56 + .31*noise(32*x-t*2.7, k+1) + .23*noise(108*x-t*6.43, k*.35) + .16*noise(301*x-t*12.3, k+.97)
				wave := clamp(.53 + .33*cos(x*6.9+t*5.76+k*2.97) + .26*noise(x*13.5-t*3.64, k*.83))
				amp := safe(bright) * wave * (.67 - .125*k) * s(3.01, 1.87, abs(x))
				if amp < .018 {
					continue
				}
				top := max(0, int(f.horizon-f.focus*(start+alt)))
				bottom := min(h-1, int(f.horizon-f.focus*(start-.071*alt)))
				for y := top; y <= bottom; y++ {
					a := ((f.horizon-float64(y))/f.focus - start) / alt
					lum := amp * s(-.067, .038, a) * sq(1-a)
					if lum < .003 {
						continue
					}
					drape := .167 * (.51*k - .46 - u) * f.focus * alt * a
					pixel := sx + drape
					ix := int(pixel)
					if ix < 0 || ix >= w-1 {
						continue
					}
					q := pixel - float64(ix)
					hue := V{31, 193, 91}.mix(V{24, 162, 136}, s(.04, .32, a))
					hue = hue.mix(V{154, 35, 149}, s(.21, .65, a))
					hue = hue.plus(V{81, 23, 107}, bell((a+.007)/.039))
					j := y*w + ix
					curtain[j] = curtain[j].plus(hue, lum*(1-q))
					curtain[j+1] = curtain[j+1].plus(hue, lum*q)
				}
			}
		}
		for y := 0; y < int(f.horizon); y++ {
			row := curtain[y*w : (y+1)*w]
			for pass := 0; pass < 4; pass++ {
				old := row[0]
				for j := 1; j < w-1; j++ {
					c := row[j]
					row[j] = old.add(c.scale(2)).add(row[j+1]).scale(.25)
					old = c
				}
			}
		}
		// Slowly rotating star field and occasional coloured stars.
		for j := 0; j < 9760; j++ {
			seed := 7*j + 148
			px := index(seed)
			py := .94 * rng(seed+1)
			a := .077 * t
			sx := float64(w)*.5 + f.focus*(px*cos(a)-py*sin(a)-f.pan)
			sy := f.horizon - f.focus*(px*sin(a)+py*cos(a))
			if sx < 2 || sy < 2 || sx > float64(w-3) || sy > float64(h-3) {
				continue
			}
			r := rng(seed + 2)
			radius := max(.79, (.71+1.04*pow16(r))*f.focus/1042)
			hue := V{151, 193, 255}.mix(V{255, 211, 136}, rng(seed+3))
			for y := int(sy) - 2; y <= int(sy)+2; y++ {
				for x := int(sx) - 2; x <= int(sx)+2; x++ {
					q := safe(1 - (sq(float64(x)-sx)+sq(float64(y)-sy))/(radius*radius))
					curtain[y*w+x] = curtain[y*w+x].plus(hue, q*q*(.13+.92*pow4(r)))
				}
			}
		}
		u := s(.383, .631, t)
		if u > 0 && u < 1 {
			for j := 0; j < 286; j++ {
				fade := float64(j) / 286
				r := u - .39*fade
				x := int(float64(w) * (.34 + .33*r))
				y := int(float64(h) * (.082 + .334*r))
				if y < 2 || y >= h-2 || x < 1 || x >= w-1 {
					continue
				}
				c := V{199, 251, 255}.scale(s(0, .08, u) * s(1, .79, u) * sq(1-fade))
				curtain[y*w+x] = curtain[y*w+x].add(c)
			}
		}
	}
	v.customSky = func(f *film, u, v float64) V {
		x := clampI(int((u-f.pan)*f.focus+.5*float64(f.w)), 0, f.w-1)
		y := clampI(int(f.horizon-v*f.focus), 0, f.h-1)
		a := curtain[y*f.w+x]
		a = a.scale(1.31 / (1 + .0036*a.light()))
		shade := rgb(0x1b4461).mix(rgb(0x080e24), s(.01, .51, v))
		veil := bell((u + .51 - .57*v) * 6.41)
		aa, bb := f.clouds.read(u*.37+.072*f.t, v*.44)
		return shade.plus(a, .918).plus(V{64, 45, 87}, veil*safe(.49+.32*aa+.27*bb))
	}
	v.height = func(x, z, dx float64) (float64, float64) {
		d := z - 81 + abs(x)*.48
		if d < -12 {
			return -4., 0
		}
		p := crag(x*.19, z*.22, 5, .51)
		h := .51 + 2.43*rough(x*.042, z*.039) + p*.79
		h += max(0., 16.1-.53*abs(x+55)-.71*abs(z-95)) + 1.56*p
		h += max(0., 26.27-.98*abs(x-56+.37*(z-94))-.86*abs(z-94))
		h += max(0., 14.71-.46*abs(x-31)-.76*abs(z-138))
		h += max(0., 11.17-.64*abs(x+22)-.64*abs(z-137))
		h += 1.18*noise(.31*x, .18*z) + .41*rough(.41*x, .67*z)
		h += abs(x)*.029 + 3.64*noise(x*.021, z*.027)
		return mix(-4, h, s(-9, 21, d)), p
	}
	v.paint = func(p patch) V {
		snow := s(.27, .91, p.n.y+p.h*.028+.21*p.mat)
		return rgb(0x030a17).mix(rgb(0x568398), snow*(.27+.64*safe(.61*p.n.y-.69*p.n.x+.66*p.n.z)))
	}
	v.customAir = func(f *film, c V, u, v, d float64) V {
		if d > 1e5 {
			return c
		}
		return c.mix(rgb(0x25475a), fogFactor(d*.0011))
	}
	v.customWater = func(f *film, c, tint V, X, Z, d, depth float64) V {
		if d > 31 {
			return c.scale(.82)
		}
		a, b := f.ripples.read(X*.13, Z*.16)
		X = X*.31 + .006*a
		Z = Z*.31 + .007*b
		cx, cz := int(math.Floor(X)), int(math.Floor(Z))
		first, second := 99., 99.
		for j := cz - 1; j <= cz+1; j++ {
			for i := cx - 1; i <= cx+1; i++ {
				n := i*17 + j*4309
				u, v := X-float64(i)-rng(n), Z-float64(j)-rng(n+3)
				l := sq(u) + sq(v)
				if l < first {
					second = first
					first = l
				} else if l < second {
					second = l
				}
			}
		}
		edge := s(.034+.0027*d, .001, second-first) * s(24., 4., d)
		c = c.scale(.86+.09*b).plus(V{55, 106, 135}, edge*.77)
		return c
	}
}
