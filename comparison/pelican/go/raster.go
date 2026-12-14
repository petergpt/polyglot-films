package main

import "math"

// Screen-space x,y and inverse depth. Run the supersampling buffer in strips
// so that even at the full negative size we keep just one small band in RAM.
type projected struct{ x, y, z float32 }
type sample struct{ z, r, g, b float32 }
type vertex struct{ x, y, z, r, g, b float32 }

const (
	band = 64
	side = 800
	sam  = 2
)

var (
	W, H, stride            int
	out                     []byte
	distance                []float32
	bins                    [][]int32
	row                     []sample
	screen                  []vertex
	sunView                 []projected
	deep                    []float32
	eye, right, up, forward V
	focal, centerX, centerY float64
	light                   = V{.64, .63, -.54}.unit()
	lx                      = light.cross(Y).unit()
	ly                      = lx.cross(light).unit()
)

func initialize(w, h int) {
	W, H = w, h
	stride = W * sam
	out = make([]byte, W*H*3)
	distance = make([]float32, W*H)
	row = make([]sample, band*stride)
	bins = make([][]int32, (H*sam+band-1)/band)
	pts = make([]point, 0, 230000)
	faces = make([]tri, 0, 340000)
	deep = make([]float32, side*side)
}
func camera(aim V, yaw, d, level, span float64) {
	eye = aim.add(V{sn(yaw) * d, level - aim.y, cs(yaw) * d})
	forward = aim.sub(eye).unit()
	right = forward.cross(Y).unit()
	up = right.cross(forward)
	focal = float64(H) * d / span
	centerX, centerY = float64(W)*.5, float64(H)*.5
}
func project(p V) (float64, float64, float64) {
	v := p.sub(eye)
	z := forward.dot(v)
	f := focal / z
	return centerX + right.dot(v)*f, centerY - up.dot(v)*f, z
}
func lightView(p V) projected {
	q := p.sub(V{0, 2, 0})
	return projected{float32(400 + q.dot(lx)*120), float32(400 + q.dot(ly)*120), float32(q.dot(light) + 8)}
}
func shadowSpan(a, b, c projected) {
	if a.y > b.y {
		a, b = b, a
	}
	if b.y > c.y {
		b, c = c, b
	}
	if a.y > b.y {
		a, b = b, a
	}
	y0, y1 := max(0, int(a.y+.5)), min(side, int(c.y+.5))
	if y0 >= y1 {
		return
	}
	long := (c.x - a.x) / (c.y - a.y)
	along := (c.z - a.z) / (c.y - a.y)
	w := b.x - a.x - (b.y-a.y)*long
	if w == 0 {
		return
	}
	across := (b.z - a.z - (b.y-a.y)*along) / w
	upper, lower := (b.x-a.x)/(b.y-a.y), (c.x-b.x)/(c.y-b.y)
	for y := y0; y < y1; y++ {
		py := float32(y) + .5
		x := a.x + (py-a.y)*long
		xx := a.x + (py-a.y)*upper
		if py >= b.y {
			xx = b.x + (py-b.y)*lower
		}
		lo, hi := max(0, int(min(x, xx)+.5)), min(side, int(max(x, xx)+.5))
		start := a.z + (py-a.y)*along + (float32(lo)+.5-x)*across
		for i := y*side + lo; i < y*side+hi; i++ {
			if deep[i] < start {
				deep[i] = start
			}
			start += across
		}
	}
}
func shadow(q projected) float64 {
	x, y := int(q.x), int(q.y)
	if x < 3 || y < 3 || x >= side-3 || y >= side-3 {
		return 0
	}
	var k float32
	for j := y - 2; j <= y+2; j++ {
		n := j*side + x
		for i := n - 2; i <= n+2; i++ {
			d := deep[i] - q.z
			k += min(float32(1), max(0, (d-.032)*22))
		}
	}
	return float64(k) * .04
}
func lit(g point, q projected) V {
	if g.m == lamp {
		return g.c
	}
	p, n, c := g.p, g.n, g.c
	v := eye.sub(p).unit()
	u := n.dot(v)
	if u < 0 {
		u = -u
		n = n.mul(-1)
	}
	kd := n.dot(light)
	sky := sat(.48 + .52*n.y)
	fill := sat(.48 + .41*n.x + .18*n.z + .22*n.y)
	sh := 0.
	if kd > -.22 {
		sh = shadow(q)
	}
	key := sat(.25+.86*kd) * (1 - .86*sh)
	rim := sq(1-u) * sat(.38+.87*kd) * (1 - .74*sh)
	refl := n.mul(u * 2).sub(v)
	glint := sat(refl.dot(light))
	sun := glint * glint
	sun = sun * sun
	sun = sun * sun
	sun = sun * sun
	spec := sun * sun * (1 - .93*sh)
	ambient := V{.64, .60, .65}.plus(V{.058, .107, .17}, sky).plus(V{.09, .091, .08}, fill).plus(V{.37, .31, .22}, key).plus(V{.081, .017, -.025}, sq(1-sky))
	switch g.m {
	case feather:
		ambient = V{.687, .694, .776}.plus(V{.061, .121, .181}, sky).plus(V{.135, .123, .107}, fill).plus(V{.369, .305, .218}, key).plus(V{.069, .003, -.041}, sq(1-sky))
		c = c.had(ambient).plus(V{91, 61, 27}, rim).plus(V{12, 12, 9}, spec).plus(V{6, 9, 16}, sq(1-u)*sky)
		if g.c.z < 131 {
			c = c.plus(V{18, 29, 39}, sq(sat(refl.y))).plus(V{41, 23, 13}, rim)
		}
	case enamel, satin, leather, rubber:
		shine := .82
		if g.m == rubber {
			shine = .16
		}
		if g.m == satin {
			shine = .35
		}
		if g.m == leather {
			shine = .48
		}
		env := sq(sq(sq(sat(refl.y)))) * shine
		c = c.had(ambient.plus(V{.17, .085, .029}, key)).plus(V{72, 55, 31}, rim)
		if g.m == enamel {
			strip := sat(1-4.5*math.Abs(refl.y-.437)) * sat(.641-.311*refl.x)
			c = c.plus(V{137, 93, 71}, strip*strip).plus(V{31, 11, 8}, sat(n.y))
		}
		if g.m == satin {
			c = c.plus(V{19, 8, 3}, sky)
		}
		c = c.plus(V{53, 61, 77}, env).plus(V{211, 188, 136}, spec*shine).plus(V{40, 38, 34}, sq(1-u)*shine)
		if g.m == satin {
			c = c.plus(V{26, 9, 3}, sq(1-u))
		}
	case brass, chrome:
		y := refl.y
		f := gate(-.11, .055, y)
		env := V{.29, .24, .24}.to(V{.85, .71, .59}, sat(-y*1.42)).to(V{1.2, 1.1, .95}.to(V{.32, .51, .66}, sat(y*1.3)), f)
		c = c.had(env).mul(1-.27*sh).plus(V{140, 128, 106}, sq(gate(.81, .99, y))).plus(V{166, 144, 98}, spec).plus(V{62, 57, 42}, rim)
	case gem:
		glass := sat(.6*refl.y - .45*refl.x + .6*refl.z)
		c = c.mul(.93+.1*fill).plus(V{31, 51, 62}, sq(sq(glass))).plus(V{32, 21, 12}, rim).plus(V{200, 191, 172}, spec)
	}
	return c
}
func vertexPass() {
	if cap(screen) < len(pts) {
		screen = make([]vertex, len(pts)+4096)
		sunView = make([]projected, len(screen))
	}
	screen = screen[:len(pts)]
	clear(deep)
	for i, g := range pts {
		sunView[i] = lightView(g.p)
	}
	for _, t := range faces {
		shadowSpan(sunView[t.a], sunView[t.b], sunView[t.c])
	}
	for i, g := range pts {
		x, y, z := project(g.p)
		col := lit(g, sunView[i])
		screen[i] = vertex{float32(x * sam), float32(y * sam), float32(1 / z), float32(col.x), float32(col.y), float32(col.z)}
	}
	for j := range bins {
		bins[j] = bins[j][:0]
	}
	for i, t := range faces {
		a, b, c := screen[t.a].y, screen[t.b].y, screen[t.c].y
		lo, hi := max(0, int(min(a, b, c))/band), min(len(bins)-1, int(max(a, b, c))/band)
		for j := lo; j <= hi; j++ {
			bins[j] = append(bins[j], int32(i))
		}
	}
}

// Split each triangle at its middle scan line. The two halves share the
// longer interpolant, including the Gouraud values along each pixel span.
func drawTri(a, b, c vertex, loY, hiY int) {
	if a.y > b.y {
		a, b = b, a
	}
	if b.y > c.y {
		b, c = c, b
	}
	if a.y > b.y {
		a, b = b, a
	}
	y0, y1 := max(loY, int(a.y+.5)), min(hiY, int(c.y+.5))
	if y0 >= y1 {
		return
	}
	inv := 1 / (c.y - a.y)
	xx, zz := (c.x-a.x)*inv, (c.z-a.z)*inv
	rr, gg, bb := (c.r-a.r)*inv, (c.g-a.g)*inv, (c.b-a.b)*inv
	dy := b.y - a.y
	w := b.x - a.x - dy*xx
	if w == 0 {
		return
	}
	iz := (b.z - a.z - dy*zz) / w
	ir, ig, ib := (b.r-a.r-dy*rr)/w, (b.g-a.g-dy*gg)/w, (b.b-a.b-dy*bb)/w
	u, l := (b.x-a.x)/(b.y-a.y), (c.x-b.x)/(c.y-b.y)
	for y := y0; y < y1; y++ {
		py := float32(y) + .5
		dy := py - a.y
		x := a.x + dy*xx
		other := a.x + dy*u
		if py >= b.y {
			other = b.x + (py-b.y)*l
		}
		x0, x1 := max(0, int(min(x, other)+.5)), min(stride, int(max(x, other)+.5))
		if x0 >= x1 {
			continue
		}
		dx := float32(x0) + .5 - x
		z, r, g, bl := a.z+zz*dy+iz*dx, a.r+rr*dy+ir*dx, a.g+gg*dy+ig*dx, a.b+bb*dy+ib*dx
		start := (y - loY) * stride
		for i := start + x0; i < start+x1; i++ {
			if z > row[i].z {
				row[i] = sample{z, r, g, bl}
			}
			z += iz
			r += ir
			g += ig
			bl += ib
		}
	}
}
func asByte(x float64) byte   { return byte(min(255, max(0, x+.5))) }
func asByte32(x float32) byte { return byte(min(255, max(0, x+.5))) }
func put(i int, c V)          { out[i] = asByte(c.x); out[i+1] = asByte(c.y); out[i+2] = asByte(c.z) }
func get(i int) V             { return V{float64(out[i]), float64(out[i+1]), float64(out[i+2])} }
func foreground() {
	for k, indices := range bins {
		lo, hi := k*band, min(H*sam, k*band+band)
		if len(indices) == 0 {
			clear(distance[lo/sam*W : hi/sam*W])
			continue
		}
		clear(row)
		for _, i := range indices {
			t := faces[i]
			drawTri(screen[t.a], screen[t.b], screen[t.c], lo, hi)
		}
		for y := lo / sam; y < hi/sam; y++ {
			n := (y*sam - lo) * stride
			for x := 0; x < W; x++ {
				i := n + x*sam
				a, b, c, d := row[i], row[i+1], row[i+stride], row[i+stride+1]
				p := y*W + x
				z := max(a.z, b.z, c.z, d.z)
				if z == 0 {
					distance[p] = 0
					continue
				}
				distance[p] = 1 / z
				p *= 3
				var missing float32
				if a.z == 0 {
					missing++
				}
				if b.z == 0 {
					missing++
				}
				if c.z == 0 {
					missing++
				}
				if d.z == 0 {
					missing++
				}
				out[p] = asByte32((a.r + b.r + c.r + d.r + missing*float32(out[p])) * .25)
				out[p+1] = asByte32((a.g + b.g + c.g + d.g + missing*float32(out[p+1])) * .25)
				out[p+2] = asByte32((a.b + b.b + c.b + d.b + missing*float32(out[p+2])) * .25)
			}
		}
	}
	contact()
}

// A softened, two-scale cavity pass brings overlapping feathers and the
// thousands of small joins on the bicycle into the same space.
func contact() {
	r := max(1, int(math.Round(focal*.00087)))
	s := max(r+1, int(math.Round(focal*.0021)))
	if W < s*2 || H < s*2 {
		return
	}
	taps := [16]int{r, -r, r * W, -r * W, r * (W + 1), -r * (W + 1), r * (W - 1), -r * (W - 1),
		s + r*W, -s - r*W, s*W + r, -s*W - r, s - r*W, -s + r*W, s*W - r, -s*W + r}
	f := float32(focal)
	for y := s; y < H-s; y++ {
		for i := y*W + s; i < (y+1)*W-s; i++ {
			z := distance[i]
			if z <= 0 {
				continue
			}
			factor := float32(r) * z / f
			var v float32
			for k, o := range taps {
				dz := z - distance[i+o]
				if dz <= 0 || dz > .33 {
					continue
				}
				bias := factor
				if k >= 8 {
					bias *= 2.2
				}
				v += min(1, max(0, dz/(bias*1.8)-.63)) * (1 - dz*3)
			}
			gain := 1 - .032*v
			j := 3 * i
			out[j] = byte(float32(out[j])*gain + .5)
			out[j+1] = byte(float32(out[j+1])*gain + .5)
			out[j+2] = byte(float32(out[j+2])*(.34+.66*gain) + .5)
		}
	}
}
