fn main() {
    let n: usize = 50000000;
    let mut composite = vec![0u8; n + 1];
    let mut count: i64 = 0;
    let mut sum: i64 = 0;
    for i in 2..=n {
        if composite[i] == 0 {
            count += 1;
            sum += i as i64;
            let mut j = i * i;
            while j <= n {
                composite[j] = 1;
                j += i;
            }
        }
    }
    println!("{}", count);
    println!("{}", sum);
}
