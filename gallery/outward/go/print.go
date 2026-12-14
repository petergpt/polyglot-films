package main

import "math"

func (f *film) finish() {
	w, h := f.w, f.h
	sw, sh := f.sw, f.sh
	for i := range f.small {
		f.small[i] = V{}
	}
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			c := f.img[y*w+x]
			l := c.light()
			if l > 142 {
				k := (y>>3)*sw + (x >> 3)
				f.small[k] = f.small[k].plus(c, clamp((l-142)/168)/64)
			}
		}
	}
	for pass := 0; pass < 2; pass++ {
		for y := 0; y < sh; y++ {
			for x := 0; x < sw; x++ {
				z := V{}
				for k := -3; k <= 3; k++ {
					z = z.add(f.small[y*sw+clampI(x+k, 0, sw-1)])
				}
				f.blur[y*sw+x] = z.scale(1. / 7)
			}
		}
		for y := 0; y < sh; y++ {
			for x := 0; x < sw; x++ {
				z := V{}
				for k := -3; k <= 3; k++ {
					z = z.add(f.blur[clampI(y+k, 0, sh-1)*sw+x])
				}
				f.small[y*sw+x] = z.scale(1. / 7)
			}
		}
	}
	for y := 0; y < h; y++ {
		py := max(0., float64(y)/8-.4375)
		j := int(py)
		fy := py - float64(j)
		j2 := min(j+1, sh-1)
		yy := (float64(y) + .5 - .5*float64(h)) / float64(h)
		for x := 0; x < w; x++ {
			px := max(0., float64(x)/8-.4375)
			i := int(px)
			fx := px - float64(i)
			i2 := min(i+1, sw-1)
			glow := f.small[j*sw+i].mix(f.small[j*sw+i2], fx).mix(f.small[j2*sw+i].mix(f.small[j2*sw+i2], fx), fy)
			xx := (float64(x) + .5 - .5*float64(w)) / float64(w)
			vig := 1 - .26*(xx*xx*1.55+yy*yy)
			k := y*w + x
			c := f.img[k].plus(glow, .18)
			n := hashpixel(x, y) * 2.65
			c = c.scale(1.074 * .99 * vig).gain(90*(1-1.074) + n + .5)
			f.print[4*k] = filmbyte(c.x)
			f.print[4*k+1] = filmbyte(c.y)
			f.print[4*k+2] = filmbyte(c.z)
			f.print[4*k+3] = f.alpha[k]
		}
	}
}
func filmbyte(x float64) byte {
	if x > 221 {
		x = 256 - 35/(1+(x-221)/35)
	}
	return byte(math.Max(0, x))
}
