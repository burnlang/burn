use std::collections::HashMap;
fn xs_next(x: u64) -> u64 {
    let mut v = x;
    v ^= v << 13;
    v ^= v >> 7;
    v ^= v << 17;
    v
}
fn main() {
    let n = 10000000;
    let keys: u64 = 1000000;
    let mut r: u64 = 12345;
    let mut counts: HashMap<i64, i64> = HashMap::new();
    for _ in 0..n {
        r = xs_next(r);
        let k = (r % keys) as i64;
        *counts.entry(k).or_insert(0) += 1;
    }
    let mut best = 0i64;
    let mut total = 0i64;
    for (k, c) in &counts {
        total += c * (k % 1000);
        if *c > best {
            best = *c;
        }
    }
    println!("{}", counts.len());
    println!("{}", best);
    println!("{}", total);
}
