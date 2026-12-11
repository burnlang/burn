package main

import (
	"fmt"
	"strings"
)

func xsNext(x uint64) uint64        { x ^= x << 13; x ^= x >> 7; x ^= x << 17; return x }
func xsMod(x uint64, k int64) int64 { return int64(x % uint64(k)) }

func main() {
	const n = 2000000
	var b strings.Builder
	r := uint64(12345)
	for i := 0; i < n; i++ {
		r = xsNext(r)
		wl := 3 + xsMod(r, 18)
		for j := int64(0); j < wl; j++ {
			r = xsNext(r)
			b.WriteByte(byte('a' + xsMod(r, 26)))
		}
		b.WriteByte(' ')
	}
	words := strings.Fields(b.String())
	var total int64
	for p := 0; p < 4; p++ {
		for _, w := range words {
			total += int64(len(w)) + int64(w[0]) + int64(w[len(w)-1])
		}
	}
	fmt.Println(len(words))
	fmt.Println(total)
}
