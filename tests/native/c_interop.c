long burn_compare_ints(long a, long b);
double burn_twice(double x, long n);
long burn_count_up(long from);

void *c_compare_ints_address(void) {
    return (void *)burn_compare_ints;
}

double c_twice_via_burn(double x) {
    return burn_twice(x, 3) + 0.5;
}

long c_calls_burn(long x) {
    return burn_count_up(x) * 10;
}

long burn_six(long a, long b, long c, long d, long e, long f);

long c_six_via_burn(void) {
    return burn_six(1, 2, 3, 4, 5, 6) + 1000;
}

long c_eight(long a, long b, long c, long d, long e, long f, long g, long h) {
    return a + 2 * b + 3 * c + 4 * d + 5 * e + 6 * f + 7 * g + 8 * h;
}
