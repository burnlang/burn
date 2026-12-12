// Counting integer keys in the standard library's dictionary: 10M updates
// over 1M distinct keys, then a pass over every entry. Written for the Burn
// benchmark set.

import rng;
import dictionary;

let N = 10000000;                        // BENCH_N
let KEYS = 1000000;

fn main() {
    var r: u64 = 12345;
    var counts = dictionary<i64, i64> {};
    for i in N {
        r = xs_next(r);
        counts.update(xs_mod(r, KEYS), 0) { it += 1; }
    }
    var best = 0;
    var total = 0;
    counts.each() { k, c =>
        total += c * (k % 1000);
        if c > best { best = c; }
    };
    print(counts.count);
    print(best);
    print(total);
}
