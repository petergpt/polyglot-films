package main

import (
	"fmt"
	"os"
	"runtime"
	"strconv"
)

func main() {
	runtime.GOMAXPROCS(1)
	args := os.Args[1:]
	if len(args) != 6 || args[0] != "6" {
		panic("render 6 WIDTH HEIGHT FIRST COUNT TOTAL")
	}
	var numbers [5]int
	for i, s := range args[1:] {
		v, e := strconv.Atoi(s)
		if e != nil {
			panic(e)
		}
		numbers[i] = v
	}
	width, height, first, count, total := numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]
	if width <= 0 || height <= 0 || first < 0 || count < 0 || first+count > total || total <= 0 {
		panic("bad interval")
	}
	initialize(width, height)
	for i := first; i < first+count; i++ {
		frame(6 * float64(i) / float64(total))
		n, e := os.Stdout.Write(out)
		if e != nil || n != len(out) {
			fmt.Fprintln(os.Stderr, "frame write failed", e)
			os.Exit(1)
		}
	}
}
