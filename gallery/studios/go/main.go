package main

import (
	"fmt"
	"os"
	"runtime"
	"strconv"
	"time"
)

func main() {
	if len(os.Args) != 7 {
		panic("usage: ./render ID WIDTH HEIGHT FIRST COUNT TOTAL")
	}
	ai := func(n int) int {
		v, err := strconv.Atoi(os.Args[n])
		if err != nil {
			panic(err)
		}
		return v
	}
	id, w, h, first, count, total := ai(1), ai(2), ai(3), ai(4), ai(5), ai(6)
	if id < 1 || id > 15 || w <= 0 || h <= 0 || first < 0 || count < 0 || total <= 0 || first+count > total {
		panic("invalid range")
	}
	if count == 0 {
		return
	}
	bench := os.Getenv("WILD_STATS") != ""
	start := time.Now()
	runtime.GOMAXPROCS(1)
	f := begin(id, w, h)
	runtime.GC()
	if bench {
		fmt.Fprintln(os.Stderr, "prepare", time.Since(start))
	}
	for k := first; k < first+count; k++ {
		t := float64(k) / float64(max(1, total-1))
		start = time.Now()
		f.render(t)
		if _, err := os.Stdout.Write(f.print); err != nil {
			panic(err)
		}
		if bench {
			fmt.Fprintln(os.Stderr, k, time.Since(start))
		}
	}
}
