package main

import "fmt"

func xsNext(x uint64) uint64        { x ^= x << 13; x ^= x >> 7; x ^= x << 17; return x }
func xsMod(x uint64, k int64) int64 { return int64(x % uint64(k)) }

func main() {
	const n = 16000000
	r := uint64(12345)
	data := make([]int32, 0, n)
	for i := 0; i < n; i++ {
		r = xsNext(r)
		data = append(data, int32(xsMod(r, 1000)))
	}
	var total int64
	for p := int64(0); p < 8; p++ {
		for _, x := range data {
			total += int64(x) ^ p
		}
	}
	fmt.Println(len(data))
	fmt.Println(total)
}
