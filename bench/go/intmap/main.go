package main

import "fmt"

func xsNext(x uint64) uint64 { x ^= x << 13; x ^= x >> 7; x ^= x << 17; return x }

func main() {
	const n, keys = 10000000, 1000000
	r := uint64(12345)
	counts := map[int64]int64{}
	for i := 0; i < n; i++ {
		r = xsNext(r)
		counts[int64(r%keys)]++
	}
	var best, total int64
	for k, c := range counts {
		total += c * (k % 1000)
		if c > best {
			best = c
		}
	}
	fmt.Println(len(counts))
	fmt.Println(best)
	fmt.Println(total)
}
