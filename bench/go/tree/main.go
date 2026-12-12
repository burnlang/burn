package main

import "fmt"

func xsNext(x uint64) uint64        { x ^= x << 13; x ^= x >> 7; x ^= x << 17; return x }
func xsMod(x uint64, k int64) int64 { return int64(x % uint64(k)) }

// TNode links to its children by index into the pool; 0 is the null sentinel.
type TNode struct{ v, l, r int32 }

var pool []TNode

func build(depth int64, seed uint64) int32 {
	if depth == 0 {
		pool = append(pool, TNode{int32(xsMod(seed, 1000)), 0, 0})
		return int32(len(pool) - 1)
	}
	l := build(depth-1, xsNext(seed))
	r := build(depth-1, xsNext(seed+1))
	pool = append(pool, TNode{int32(xsMod(seed, 1000)), l, r})
	return int32(len(pool) - 1)
}

func sumTree(n int32, p int64) int64 {
	t := &pool[n]
	s := int64(t.v) ^ p
	if t.l != 0 {
		s += sumTree(t.l, p)
	}
	if t.r != 0 {
		s += sumTree(t.r, p)
	}
	return s
}

func main() {
	pool = append(pool, TNode{})
	root := build(20, 12345)
	var total int64
	for p := int64(0); p < 8; p++ {
		total += sumTree(root, p)
	}
	fmt.Println(len(pool) - 1)
	fmt.Println(total)
}
