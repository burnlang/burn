package main

import "fmt"

func main() {
	const n = 50000000
	composite := make([]uint8, n+1)
	var count, sum int64
	for i := 2; i <= n; i++ {
		if composite[i] == 0 {
			count++
			sum += int64(i)
			for j := i * i; j <= n; j += i {
				composite[j] = 1
			}
		}
	}
	fmt.Println(count)
	fmt.Println(sum)
}
