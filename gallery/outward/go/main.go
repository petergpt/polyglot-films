// Air Mail, world seven. +z upriver towards the snowline, y vertical.
package main

import (
	"fmt"
	"os"
	"strconv"
	"time"
)

type pose struct {
	eye                    V
	pan, horizon, focus    float64
	centreX, centreY, zoom float64
}

const hit = 43.
const contact = 39.

func camera(k float64) pose {
	pull := s(0., 44., k)
	back := s(0., 53., k)
	dolly := s(0., 25., k)
	z := 35.8 - .046*k - .122*k*back - .068*safe(k-33)
	x := -1.37 + 1.69*sin(.038*k+.11) + .72*s(71, 129, k)
	y := 1.82 + .87*pull - .79*s(44, 79, k) - .47*s(83, 125, k) + .09*s(120, 142, k)
	lens := 1.124 - .345*pull - .091*s(42, 91, k) + .039*s(95, 142, k)
	d := contact - z
	cx := .5 + .043*pull
	cy := .5 + .148*pull
	centre := .68
	cameraPan := (centre-x)/d - (cx-.5)/lens
	h := cy - lens*(16./9.)*y/d
	pan := mix(cameraPan, -.092*sin(k*.052-1.7)-.014, s(43, 82, k))
	h = mix(h, .338+.027*sin(.056*k+1.13), s(43, 78, k))
	zoom := mix(1., 3.2/d*lens/1.124, s(5, 16, k))
	zoom *= 1. - .87*s(32., 44., k)
	if k == 0 {
		zoom = 1.
	}
	return pose{V{x, y, z}, pan, h, lens, mix(.5, cx, dolly*s(5., 12., k)), mix(.5, cy, dolly*s(5., 12., k)), zoom}
}

type film struct {
	w, h                int
	k, t                float64
	eye                 V
	pan, horizon, focus float64
	trail               pose
	seal                letter
	sun                 V
	img, reflect        []V
	dep, rdep           []float32
	alpha               []byte
	edges               []edge
	land                *land
	state               any
	reflected           bool
	print               []byte
	sw, sh              int
	small, blur         []V
	cliff, leaf         pyramid
	ripples             atlas
}

func begin(w, h int) *film {
	n := w * h
	f := &film{w: w, h: h, sun: V{-.089, .141, 1}}
	f.img, f.reflect = make([]V, n), make([]V, n)
	f.dep, f.rdep = make([]float32, n), make([]float32, n)
	f.print, f.alpha = make([]byte, 4*n), make([]byte, n)
	f.edges = make([]edge, w)
	f.sw, f.sh = (w+7)/8, (h+7)/8
	f.small, f.blur = make([]V, f.sw*f.sh), make([]V, f.sw*f.sh)
	f.land = survey(clampI(int(float64(w)*1.52), 1192, 3760), 352., 14., .90, V{-.33, .78, 1}, valley, colour)
	f.cliff = bark()
	f.leaf = canopy()
	f.ripples = texture(1024, func(x, y float64) (float64, float64) {
		return tilefb(x, y, 16, 6, .53), tilefb(y+.16, x-.73, 32, 5, .51)
	})
	return f
}
func (f *film) scene(frame int) {
	if frame == 0 {
		clear(f.print)
		return
	}
	k := float64(frame)
	f.k, f.t = k, k/24.
	p := camera(k)
	f.trail, f.eye = p, p.eye
	f.pan, f.horizon, f.focus = p.pan, p.horizon*float64(f.h), p.focus*float64(f.w)
	f.seal = letterPose(k, p)
	for i := range f.dep {
		f.dep[i] = 1e6
		f.rdep[i] = 1e6
		f.alpha[i] = 255
	}
	f.landscape(f.land, false, false)
	f.rock()
	forest(f, f.leaf)
	f.spruce()
	f.falls()
	f.light()
	f.landscape(f.land, true, false)
	f.img, f.dep, f.reflect, f.rdep = f.reflect, f.rdep, f.img, f.dep
	f.reflected = true
	f.eye.y = -f.eye.y
	f.spruce()
	f.falls()
	f.envelope()
	f.light()
	f.eye.y = -f.eye.y
	f.reflected = false
	f.img, f.dep, f.reflect, f.rdep = f.reflect, f.rdep, f.img, f.dep
	f.current()
	f.mist()
	f.envelope()
	f.spray()
	f.finish()
}
func fogFactor(x float64) float64 { return 1 - 1/sq(1+.5*x) }
func main() {
	if len(os.Args) == 2 && os.Args[1] == "track" {
		fmt.Println("0.5 0.5 1 0")
		for k := 1; k < 48; k++ {
			p := camera(float64(k))
			fmt.Printf("%.17g %.17g %.17g 0\n", p.centreX, p.centreY, p.zoom)
		}
		return
	}
	if len(os.Args) != 5 {
		panic("usage: ./render WIDTH HEIGHT FIRST COUNT")
	}
	num := func(i int) int {
		v, err := strconv.Atoi(os.Args[i])
		if err != nil {
			panic(err)
		}
		return v
	}
	w, h, first, count := num(1), num(2), num(3), num(4)
	if w < 2 || h < 2 || first < 0 || count < 0 || first+count > 144 {
		panic("invalid range")
	}
	if count == 0 {
		return
	}
	if first == 0 && count == 1 {
		os.Stdout.Write(make([]byte, w*h*4))
		return
	}
	started := time.Now()
	bench := os.Getenv("RIVER_STATS") != ""
	f := begin(w, h)
	if bench {
		fmt.Fprintln(os.Stderr, "setup", time.Since(started))
	}
	for n := 0; n < count; n++ {
		started = time.Now()
		f.scene(first + n)
		if _, e := os.Stdout.Write(f.print); e != nil {
			panic(e)
		}
		if bench {
			fmt.Fprintln(os.Stderr, first+n, time.Since(started))
		}
	}
}
