package main

import "fmt"

func xsNext(x uint64) uint64        { x ^= x << 13; x ^= x >> 7; x ^= x << 17; return x }
func xsMod(x uint64, k int64) int64 { return int64(x % uint64(k)) }

type Item struct{ key, val int32 }

func main() {
	const n = 16000000
	items := make([]Item, 0, n)
	var marks []int
	r := uint64(12345)
	for i := int64(0); i < n; i++ {
		r = xsNext(r)
		items = append(items, Item{int32(xsMod(r, 1000000)), int32(i % 97)})
		if i%64 == 0 {
			marks = append(marks, len(items)-1)
		}
	}
	var total, mt int64
	for _, it := range items {
		total += int64(it.key)
	}
	for _, m := range marks {
		mt += int64(items[m].val)
	}
	fmt.Println(len(items))
	fmt.Println(len(marks))
	fmt.Println(total)
	fmt.Println(mt)
}
