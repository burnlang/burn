package main

import (
	"fmt"
	"strings"
)

func xsNext(x uint64) uint64        { x ^= x << 13; x ^= x >> 7; x ^= x << 17; return x }
func xsMod(x uint64, k int64) int64 { return int64(x % uint64(k)) }

func main() {
	const n = 4000000
	vocab := int64(n/10 + 16)
	r := uint64(12345)
	dict := make([]string, 0, vocab)
	for i := int64(0); i < vocab; i++ {
		r = xsNext(r)
		wl := 3 + xsMod(r, 12)
		w := make([]byte, 0, 20)
		for j := int64(0); j < wl; j++ {
			r = xsNext(r)
			w = append(w, byte('a'+xsMod(r, 26)))
		}
		dict = append(dict, string(w))
	}
	var b strings.Builder
	for i := 0; i < n; i++ {
		r = xsNext(r)
		a := xsMod(r, vocab)
		b.WriteString(dict[(a*a)/vocab])
		b.WriteByte(' ')
	}
	words := strings.Fields(b.String())
	counts := map[string]int32{}
	for _, w := range words {
		counts[w]++
	}
	var total int64
	for k, c := range counts {
		total += int64(c) * (int64(len(k)) + int64(k[0]))
	}
	fmt.Println(len(words))
	fmt.Println(len(counts))
	fmt.Println(total)
}
