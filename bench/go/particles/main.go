package main

import "fmt"

func xsNext(x uint64) uint64        { x ^= x << 13; x ^= x >> 7; x ^= x << 17; return x }
func xsMod(x uint64, k int64) int64 { return int64(x % uint64(k)) }

type P struct{ x, y, z, vx, vy, vz float32 }

func main() {
	const n = 1000000
	ps := make([]P, 0, n)
	r := uint64(12345)
	for i := 0; i < n; i++ {
		r = xsNext(r)
		ps = append(ps, P{float32(xsMod(r, 1024)), float32(xsMod(r>>12, 1024)), float32(xsMod(r>>24, 1024)),
			float32(xsMod(r>>36, 256)-128) / 16, float32(xsMod(r>>44, 256)-128) / 16, float32(xsMod(r>>52, 256)-128) / 16})
	}
	for s := 0; s < 200; s++ {
		for i := range ps {
			p := &ps[i]
			p.vy += -0.0625
			p.x += p.vx
			p.y += p.vy
			p.z += p.vz
			if p.y < 0 {
				p.y = -p.y
				p.vy = -(p.vy * 0.5)
			}
		}
	}
	var total int64
	for _, p := range ps {
		total += int64(p.x*16) + int64(p.y*16) + int64(p.z*16)
	}
	fmt.Println(n)
	fmt.Println(total)
}
