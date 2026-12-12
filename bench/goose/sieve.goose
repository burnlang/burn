// Sieve of Eratosthenes over one byte array: a tight loop of byte stores with
// a stride, then a scan. Written for the Burn benchmark set.

import std;

let N = 50000000;                        // BENCH_N

fn main() {
    var composite: u8[>..] = [];
    push_n(composite, 0 as u8, N + 1);
    var count = 0;
    var sum = 0;
    for i in 2..N + 1 {
        if composite[i] == 0 {
            count += 1;
            sum += i;
            var j = i * i;
            while j <= N {
                composite[j] = 1;
                j += i;
            }
        }
    }
    print(count);
    print(sum);
}
