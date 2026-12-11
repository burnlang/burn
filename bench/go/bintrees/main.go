package main

import "fmt"

type TNode struct{ l, r *TNode }

func make_(d int) *TNode {
	if d == 0 {
		return &TNode{}
	}
	return &TNode{make_(d - 1), make_(d - 1)}
}

func check(n *TNode) int64 {
	if n.l != nil && n.r != nil {
		return 1 + check(n.l) + check(n.r)
	}
	return 1
}

func main() {
	const maxDepth, minDepth = 17, 4
	fmt.Println(check(make_(maxDepth + 1)))
	long := make_(maxDepth)
	for d := minDepth; d <= maxDepth; d += 2 {
		iters := 1 << (maxDepth - d + minDepth)
		var sum int64
		for i := 0; i < iters; i++ {
			sum += check(make_(d))
		}
		fmt.Println(iters)
		fmt.Println(d)
		fmt.Println(sum)
	}
	fmt.Println(check(long))
}
