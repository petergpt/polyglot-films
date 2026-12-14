package main

import "math"

// The iris, lids and highlights all follow the same curved cornea. Lids meet
// along an arc under the brow, allowing the eye to narrow without scaling it.
func watch(s float64) {
	n := V{.326, .174, s * .929}.unit()
	ex := V{n.z * s, 0, -n.x * s}.unit()
	ey := n.cross(ex).mul(s)
	ex, ey, n = faceDir(ex), faceDir(ey), faceDir(n)
	o := facePos(V{.174, .107, .367 * s})
	spot := func(x, y, z float64) V { return o.plus(ex, x).plus(ey, y).plus(n, z) }
	blink := sat(bell(t, .832, .052) + bell(t, 2.306, .053) + bell(t, 3.225, .068) + bell(t, 4.604, .061) + bell(t, 5.581, .052))
	surprise := gate(2.961, 3.149, t) * (1 - gate(3.713, 4.35, t))
	blink = gate(.055, .852, blink)
	oval(spot(0, 0, -.011), ex.mul(.208), ey.mul(.211), n.mul(.061), apricot, satin, 44)
	oval(spot(0, 0, .013), ex.mul(.174), ey.mul(.177), n.mul(.042), rgb(0xb55324), satin, 48)
	const w = .169
	const h = .174
	sphere := func(x, y, z float64) V {
		return spot(x*w, y*h, .049+.102*math.Sqrt(max(0, 1-.955*(x*x+y*y)))+z)
	}
	normal := func(x, y float64) V {
		return ex.mul(x*.629).plus(ey, y*.623).plus(n, math.Sqrt(max(0, 1-.955*(x*x+y*y)))).unit()
	}
	// A spherical white, a domed limbal ring and an almost black pupil.
	const sectors = 68
	const bands = 24
	for layer := 0; layer < 2; layer++ {
		base := len(pts)
		look := .149 + .047*cs(phase*.47) - .373*surprise
		dy := -.024 + .061*sn(t*3) + .072*pride + .032*surprise
		for i := 0; i <= bands; i++ {
			r := float64(i) / bands
			for j := 0; j <= sectors; j++ {
				phi := float64(j) * tau / sectors
				x, y := r*cs(phi), r*sn(phi)
				color := rgb(0xfffcdc).to(rgb(0xe7ceb4), .64*sq(sq(r)))
				lift := 0.
				if layer == 1 {
					x, y = x*.714+look, y*.755+dy
					lift = .004 + .007*(1-r*r)
					glint := .057*cs(19*phi) + .086*sn(31*phi)
					iris := rgb(0x17586d).to(rgb(0x49d6ae), sat(.441-.58*y+glint))
					iris = iris.to(rgb(0x0a2939), gate(.846, .956, r))
					color = rgb(0x0a1020).to(iris, gate(.623+.046*surprise, .683+.042*surprise, r))
				}
				vert(sphere(x, y, lift), normal(x, y), color, gem)
			}
		}
		sew(base, bands, sectors)
		if layer == 1 {
			for _, h := range []V{{.237, .318, .027}, {-.231, -.219, .009}} {
				p := sphere(look+h.x, dy+h.y, .013)
				oval(p, ex.mul(h.z), ey.mul(h.z*1.03), n.mul(.008), rgb(0xfffcef), lamp, 20)
			}
		}
	}
	for _, sign := range sides {
		edge := .872 + .072*surprise
		if sign > 0 {
			edge -= .141 * pride
		}
		if sign < 0 {
			edge -= .067 * pride
		}
		edge = mix(edge, -.031*sign-.018, blink)
		f := func(u, v float64) (V, V) {
			x, arc := math.Sincos((u - .5) * pi)
			y := mix(edge, 1.014, v) * arc * sign
			return sphere(x, y, (.018+.009*sign)*arc*(1-.48*v)+.006), normal(x, y)
		}
		base := len(pts)
		for i := 0; i <= 44; i++ {
			for j := 0; j <= 14; j++ {
				b := float64(j) / 14
				p, q := f(float64(i)/44, b)
				vert(p, q, apricot.to(cream, .141+.841*b), satin)
			}
		}
		sew(base, 44, 14)
		tube(func(u float64) V { p, _ := f(u, 0); return p }, .011, .008, rgb(0x562631), satin, 42, 10)
	}
	brow := .181 + .042*surprise - .026*pride
	quill(spot(-.201, brow-.06, -.012), spot(.119, brow-.001, .008), ey.mul(.138).plus(n, .084), ey, .036, .028, cream, chalk, false)
}
