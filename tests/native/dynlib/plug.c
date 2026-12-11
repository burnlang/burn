#include <stdint.h>

#ifdef _WIN32
#define EXPORT __declspec(dllexport)
#else
#define EXPORT
#endif

EXPORT int64_t add(int64_t a, int64_t b) { return a + b; }
EXPORT double scale(double x, int64_t k) { return x * (double)k; }
EXPORT int32_t neg32(int32_t x) { return -x; }
EXPORT int64_t sum8(int64_t a, int64_t b, int64_t c, int64_t d, int64_t e, int64_t f, int64_t g, int64_t h) { return a + b + c + d + e + f + g + h; }
EXPORT int64_t twice(int64_t (*f)(int64_t, int64_t), int64_t x) { return f(x, x); }
EXPORT int64_t counter = 41;
