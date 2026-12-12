package main

import "fmt"

func xsNext(x uint64) uint64        { x ^= x << 13; x ^= x >> 7; x ^= x << 17; return x }
func xsMod(x uint64, k int64) int64 { return int64(x % uint64(k)) }

func main() {
	const nv = 500000
	const ne = nv * 8
	r := uint64(12345)
	esrc := make([]int32, ne)
	edst := make([]int32, ne)
	for e := 0; e < ne; e++ {
		r = xsNext(r)
		esrc[e] = int32(xsMod(r, nv))
		edst[e] = int32(xsMod(r>>24, nv))
	}
	start := make([]int32, nv+1)
	for e := 0; e < ne; e++ {
		start[esrc[e]+1]++
	}
	for v := 0; v < nv; v++ {
		start[v+1] += start[v]
	}
	fill := make([]int32, nv+1)
	copy(fill, start)
	out := make([]int32, ne)
	for e := 0; e < ne; e++ {
		s := esrc[e]
		out[fill[s]] = edst[e]
		fill[s]++
	}
	dist := make([]int32, nv)
	q := make([]int32, 0, nv)
	var total int64
	seed := uint64(999)
	for round := 0; round < 4; round++ {
		seed = xsNext(seed)
		src := xsMod(seed, nv)
		for v := range dist {
			dist[v] = -1
		}
		q = q[:0]
		dist[src] = 0
		q = append(q, int32(src))
		for qh := 0; qh < len(q); qh++ {
			u := q[qh]
			d := dist[u]
			total += int64(d)
			for k := start[u]; k < start[u+1]; k++ {
				w := out[k]
				if dist[w] < 0 {
					dist[w] = d + 1
					q = append(q, w)
				}
			}
		}
	}
	fmt.Println(nv + ne)
	fmt.Println(total)
}
