package main

import "math"

var (
	sunRay          = V{.308, .072, -1}.unit()
	sx, sy, horizon float64
	shotSun         V
)

func field(x, y float64) float64 {
	xi, yi := int(math.Floor(x)), int(math.Floor(y))
	u, v := smooth(x-float64(xi)), smooth(y-float64(yi))
	k := xi + yi*8191
	return mix(mix(hash(k), hash(k+1), u), mix(hash(k+8191), hash(k+8192), u), v)
}
func coast() {
	shotSun = V{sunRay.dot(right), sunRay.dot(up), sunRay.dot(forward)}
	sx = centerX + focal*shotSun.x/shotSun.z
	sy = centerY - focal*shotSun.y/shotSun.z
	horizon = centerY + focal*forward.y/up.y
	// The horizon is computed from the camera, while the promenade and every
	// wavelet are evaluated in world space as the tracking car moves.
	for y := 0; y < H; y++ {
		row := y * W * 3
		dy := (centerY - float64(y) - .5) / focal
		d := forward.plus(up, dy)
		if d.y >= 0 {
			skyLine(row, y, d)
		} else {
			surfaceLine(row, y, d)
		}
	}
	islands()
	focus()
}
func skyLine(row, y int, d V) {
	h := d.y
	high := rgb(0x2683ab)
	base := rgb(0xffb67d).to(rgb(0xffac94), gate(0, .096, h)).to(rgb(0x939ec2), gate(.025, .207, h)).to(high, gate(.12, .329, h))
	low := gate(0, .065, h)
	cy := h*53 + .226*sn(h*47)
	rowDistance := sq((float64(y) - sy) / focal)
	for x := 0; x < W; x++ {
		dx := (float64(x) + .5 - centerX) / focal
		az := (d.x + right.x*dx) / (1.292 - d.z - right.z*dx)
		sunD := sq((float64(x)-sx)/focal) + rowDistance
		glow := 1 / (1 + sunD*21)
		c := base.to(V{255, 194, 102}, glow*.88)
		// Anisotropic octaves give the wind-scoured, elongated undersides of
		// the clouds a second, sun-facing band of orange.
		a := az*15 - .018*t
		cloud := field(a, cy+71+.851*field(a*1.3, cy*.67))
		cloud = cloud*.462 + .303*field(a*2.7+8, cy*2.24+cloud*2) + .171*field(a*6.23+11, cy*5.68) + .064*field(a*12.12-2, cy*15.46)
		cover := gate(.537, .669, cloud+.081*cs(26*h-2.8)) * (1 - .57*gate(.136, .33, h)) * low
		tint := rgb(0xffd697).to(rgb(0xe88573), gate(.557, .82, cloud)).to(rgb(0xeea6a4), gate(.076, .257, h))
		c = c.to(tint, .726*cover)
		c = c.plus(V{51, 75, 92}, 1/(1+sunD*119))
		c = c.plus(V{46, 47, 108}, 1/(1+sunD*641))
		c = c.to(V{255, 222, 142}, .86*gate(.019, .0017, sunD))
		c = c.to(V{255, 255, 236}, 1-gate(.001625, .001823, sunD))
		put(row+x*3, c)
	}
}
func surfaceLine(row, y int, d V) {
	depth := -eye.y / d.y
	wallAt := -2.107
	v := (float64(y) + .5 - horizon) / float64(H)
	near := gate(.004, .261, v)
	seaBase := rgb(0x688daa).to(rgb(0x2688a5), gate(.006, .121, v)).to(rgb(0x0d586c), gate(.112, .245, v))
	far := gate(.147, .002, v)
	slabDepth := (.635 - eye.y) / d.y
	lightTint := V{252, 185, 94}
	for i := 0; i < W; i++ {
		dx := (float64(i) + .5 - centerX) / focal
		rx, rz := d.x+right.x*dx, d.z+right.z*dx
		f := 3*i + row
		wallDepth := (wallAt - eye.z) / rz
		yWall := eye.y + d.y*wallDepth
		if yWall <= 0 {
			put(f, paving(eye.x+depth*rx, eye.z+depth*rz))
			continue
		}
		if yWall <= .635 {
			x := travel + eye.x + wallDepth*rx
			put(f, parapet(x, yWall))
			continue
		}
		z := eye.z + slabDepth*rz
		if z >= wallAt-.397 {
			x := eye.x + travel + slabDepth*rx
			glint := 1 / (1 + sq((float64(i)-sx)*7/focal))
			joint := jointAt(x+1.5, 1.616, .037)
			c := V{249, 197, 132}.plus(V{29, 44, 56}, glint).plus(V{24, 28, 31}, gate(wallAt-.331, wallAt-.399, z))
			grit := field(x*4, z*10)
			put(f, c.mul(.968+.073*grit-.294*joint))
			continue
		}
		// A falling scale of wavelets below the horizon. Suppress frequencies
		// where the distant water would alias against the camera's movement.
		px, pz := eye.x+travel+depth*rx, eye.z+depth*rz
		a := field(px*.538+.21*t, pz*1.671-.64*t)
		b := field(px*1.408-.183*t, pz*4.61+.32*t+1.52*a)
		k := field(px*3.791-.59*t, pz*13.062-.326*t+b*2.5)
		waves := .54*a + .32*b + .14*k
		murk := gate(.381, .713, waves)
		c := seaBase.to(V{50, 169, 171}, (.76*near+.25)*murk)
		c = c.plus(V{42, 53, 49}, (b-.48)*(1-far*.91)).plus(V{31, 35, 29}, (k-.5)*near)
		crest := gate(.698, .803, .33*b+.291*k+.379*a)
		c = c.to(V{183, 229, 211}, crest*near*.862)
		column := (float64(i) - sx) / focal
		blaze := 1 / (1 + sq(column*(9-3.31*near)))
		glint := gate(.808-.235*blaze, .833-.16*blaze, .55*k+.45*b)
		c = c.to(lightTint, .914*blaze).plus(V{227, 151, 116}, glint*glint*(.282+blaze*1.54)*(1-far*.43))
		c = c.to(V{239, 181, 152}, far*.364)
		put(f, c)
	}
}
func jointAt(x, period, width float64) float64 {
	u := x / period
	dist := math.Abs(u-math.Floor(u)-.5) * period
	return 1 - gate(width*.16, width, dist)
}
func parapet(x, y float64) V {
	stone := field(x*1.9, y*3.84)
	rough := field(x*15, y*23)
	face := V{139, 124, 141}.to(V{197, 152, 142}, gate(.09, .471, y))
	face = face.plus(V{18, 15, 17}, stone-.44).plus(V{12, 11, 5}, rough-.46)
	if y > .535 {
		face = V{222, 167, 129}.to(V{254, 195, 129}, gate(.552, .642, y))
		face = face.plus(V{49, 62, 75}, gate(.604, .632, y))
		face = face.mul(1 - .255*jointAt(x+1.5, 1.616, .032))
	} else {
		face = face.mul(1 - .237*gate(.44, .519, y))
		face = face.mul(1 - .177*jointAt(x+1.294, 1.616, .034))
		if y < .087 {
			face = V{144, 115, 123}.mul(.842 + .083*stone)
		}
		if y >= .087 && y < .104 {
			face = V{213, 153, 115}
		}
	}
	return face
}
func paving(x, z float64) V {
	xw := x + travel
	row := math.Floor((z + 2.46) / .887)
	tile := int(math.Floor(xw/1.72 + .5 + .233*row))
	streak := field(.88*xw, z*1.412)
	sheen := field(4.22*xw, 16*z)
	variation := hash(tile + 161*int(row))
	c := V{201, 135, 106}.to(V{254, 189, 114}, .302*streak+.519*variation+.163*sheen)
	c = c.to(V{165, 106, 114}, gate(.43, 1.95, z)*.43)
	c = c.mul(1 - .235*jointAt(xw+1.72*.233*row, 1.72, .015) - .166*jointAt(z+2.46+.4435, .887, .022))
	c = c.mul(.72 + .28*gate(-2.102, -1.798, z))
	// Directional shadow from the very same triangles as the rider.
	q := lightView(V{x, 0, z})
	cast := shadow(q)
	tire := sq((math.Abs(x)-hubX)/.389) + sq(z/.076)
	contact := 1 / (1 + tire)
	tone := c.to(V{84, 69, 98}, .738*cast).mul(1 - .582*contact)
	return tone
}
