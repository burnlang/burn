package main

import "fmt"

func xsNext(x uint64) uint64        { x ^= x << 13; x ^= x >> 7; x ^= x << 17; return x }
func xsMod(x uint64, k int64) int64 { return int64(x % uint64(k)) }

const m = 1000003

// Node is one node of the expression tree: kind 0 is the number a, 1 adds and 2 multiplies nodes a and b, 3 negates node a.
type Node struct{ kind, a, b int32 }

var pool []Node

func build(depth int64, seed uint64) int32 {
	s := xsNext(seed)
	if depth == 0 {
		pool = append(pool, Node{0, int32(xsMod(s, 1000)), 0})
		return int32(len(pool) - 1)
	}
	k := xsMod(s, 8)
	if k < 1 {
		a := build(depth-1, s)
		pool = append(pool, Node{3, a, 0})
		return int32(len(pool) - 1)
	}
	a := build(depth-1, s)
	b := build(depth-1, xsNext(s))
	if k < 5 {
		pool = append(pool, Node{1, a, b})
	} else {
		pool = append(pool, Node{2, a, b})
	}
	return int32(len(pool) - 1)
}

func eval(i int32, p int64) int64 {
	n := &pool[i]
	switch n.kind {
	case 0:
		return (int64(n.a) + p) % m
	case 1:
		return (eval(n.a, p) + eval(n.b, p)) % m
	case 2:
		return (eval(n.a, p) * eval(n.b, p)) % m
	}
	return (m - eval(n.a, p)) % m
}

func main() {
	root := build(20, 12345)
	var total int64
	for p := int64(0); p < 8; p++ {
		total = (total + eval(root, p)) % m
	}
	fmt.Println(len(pool))
	fmt.Println(total)
}
