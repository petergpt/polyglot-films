package main

import "math"

// Laced spokes are thin enough to alias temporally. Integrate their arc of
// travel over a short exposure, retaining a little specular core. The seven
// pairs stay below a half-period per frame, even on the final acceleration.
func spokes() {
	angular := tau * ratio * (.805 + .0225*cs(2.5*t) - .158*gateSlope(2.985, 4.105, t) + .111*gateSlope(4.31, 5.96, t))
	for _, x := range sides {
		center := V{x * hubX, wheelR, 0}
		for _, s := range sides {
			for i := 0; i < 7; i++ {
				a := -travel/wheelR + float64(i)*tau/7 + s*.103
				p := center.add(polar(.074, a+s*.879)).plus(Z, s*.083)
				q := center.add(polar(.585, a)).plus(Z, s*.014)
				wire(p, q, .0042, angular, s)
			}
		}
	}
}
func gateSlope(a, b, t float64) float64 {
	x := sat((t - a) / (b - a))
	return 6 * x * (1 - x) / (b - a)
}
func wire(a, b V, r, angular, s float64) {
	ax, ay, az := project(a)
	bx, by, bz := project(b)
	dx, dy := bx-ax, by-ay
	length := mag(dx, dy)
	if length < .001 {
		return
	}
	dx /= length
	dy /= length
	f := focal / (az + bz) * 2
	fp := f * r
	shutter := f * .585 * angular / 247
	reach := int(1 + shutter + 2.3*fp)
	x0, x1 := max(0, int(min(ax, bx))-reach), min(W, int(max(ax, bx))+reach+1)
	y0, y1 := max(0, int(min(ay, by))-reach), min(H, int(max(ay, by))+reach+1)
	core := V{91, 86, 96}.to(V{41, 46, 65}, .5+.5*dy)
	if s < 0 {
		core = core.mul(.73)
	}
	for j := y0; j < y1; j++ {
		y := float64(j) + .5 - ay
		for i := x0; i < x1; i++ {
			x := float64(i) + .5 - ax
			u := (x*dx + y*dy) / length
			if u < 0 || u > 1 {
				continue
			}
			across := x*dy - y*dx
			d := math.Abs(across)
			half := fp * (1 + 1.02*gate(.926, .973, u))
			blur := half + mix(.096, 1, u)*shutter
			if d > blur+.63 {
				continue
			}
			offset := j*W + i
			depth := distance[offset]
			if depth > 0 && float64(depth) < mix(az, bz, u) {
				continue
			}
			central := sat(half+.5-d) - sat(-half+.5-d)
			integrated := sat(blur+.5-d) * half / max(.6, blur)
			amount := sat(.609*central + .391*integrated)
			g := gate(-.22, .83, across/max(.52, half))
			tint := core.to(V{225, 208, 181}, g)
			if u > .957 {
				tint = tint.to(gold, .35)
			}
			put(offset*3, get(offset*3).to(tint, amount))
		}
	}
}

// Warm veiling light from the low sun, a little corner falloff and a
// deterministic grain dither in the final sample.
func grade() {
	w, h := float64(W), float64(H)
	for y := 0; y < H; y++ {
		v := sq((float64(y)+.5)*2/h - 1)
		py := sq((float64(y) + .5 - sy) / focal)
		row := y * W
		for x := 0; x < W; x++ {
			u := sq((float64(x)+.5)*2/w - 1)
			fade := 1 - .043*sq(u+.812*v)
			haze := .197 / (1 + 63*(py+sq((float64(x)+.5-sx)/focal)))
			i := (x + row) * 3
			grain := (hash(x+row) - .5) * 1.86
			r, g, b := float64(out[i]), float64(out[i+1]), float64(out[i+2])
			// Preserve the deep, blue-black tips and chrome while the bill and
			// upper edges of the feathers pick up the gold from camera right.
			out[i] = asByte((r*1.031-2.8+haze*(273-r))*fade + grain)
			out[i+1] = asByte((g*1.022-1.9+haze*(195-g))*fade + grain)
			out[i+2] = asByte((b*1.013-.3+haze*(105-b))*(.19+.81*fade) + grain)
		}
	}
}
