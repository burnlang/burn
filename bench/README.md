# Benchmarks

Twelve programs in four languages: nine from the benchmark suite of [Goose](https://github.com/aardappel/goose/tree/main/bench),
and three of Burn's own. Every version does the same work and prints the same checksums.

| Program | What it does | From |
| --- | --- | --- |
| `sum` | build a 16M-element `int32` array, scan it 8 times | Goose suite |
| `push` | push 16M small records into an array | Goose suite |
| `strlist` | split 2M words out of a text and scan them | Goose suite |
| `words` | split a 4M-word text and count the words in a hash map | Goose suite |
| `particles` | 200 steps of `float32` vector math over 1M particles | Goose suite |
| `bintrees` | build and drop binary trees up to depth 17 (the classic benchmark) | Goose suite |
| `tree` | build a 2M-node binary tree in a pool, walk it 8 times recursively | Goose suite |
| `interp` | evaluate a depth-20 expression tree 8 times, an interpreter's inner loop | Goose suite |
| `graph` | build a 500K-vertex, 4M-edge graph in CSR form, run 4 breadth-first searches | Goose suite |
| `sieve` | sieve of Eratosthenes up to 50M in a byte array | Burn |
| `intmap` | 10M updates of 1M integer keys in the standard hash map | Burn |
| `nbody` | the n-body simulation: 5 bodies, 5M steps, all `float` | Burn |

| Folder | What it is |
| --- | --- |
| `burn/` | the Burn versions; like the Goose versions, `push`, `particles`, `bintrees`, `tree` and `nbody` keep records inline with `def value`, and `bintrees` and `tree` build their trees in a pool of nodes |
| `go/` | the Go versions |
| `rust/` | the Rust versions: the suite's own for its nine programs (`sum.rs`, `push.rs`, `strlist_owned.rs`, `words_hashmap.rs`, `particles_scalar.rs`, `bintrees_box.rs`, `tree_arena.rs`, `interp_arena.rs`, `graph_csr.rs`) and their shared `bench.rs`, plus `sieve.rs`, `intmap.rs` and `nbody.rs` |
| `goose/` | the Goose versions: the suite's own and their shared `rng.goose`, plus `sieve.goose`, `intmap.goose` and `nbody.goose` |

Where the suite has several versions of a program in one language, the table above names the one used: the
idiomatic Rust version, and the arena or CSR version when that is the fastest one the suite offers.

The suite's Rust and Goose files come from [aardappel/goose](https://github.com/aardappel/goose) at commit
`6259e6baa51f3f733e1f8fdcba9dd123259e9aea`, with the size on each `// BENCH_N` line set to the suite's medium size.
They are under the Apache License 2.0, in `rust/LICENSE` and `goose/LICENSE`. The rest of this folder, including the
`sieve`, `intmap` and `nbody` versions in every language, is under Burn's license.

```sh
bench/run.sh
```

builds all four versions of every program, checks that they print the same checksums, and times the build and the run
(best of 5). It needs `burn`, `go`, `rustc`, `clang` and the `goose` compiler (set `BURN` and `GOOSE` to use
others than the ones on `PATH`).

## Results

The best of 5 runs on one x86-64 Linux machine, the better of two such rounds, measured shortly before Burn 26.1. All four
languages were measured together, so the numbers compare within a row but not with other runs or machines.

From source to optimized native executables:

| Language | All twelve programs |
| --- | ---: |
| **Burn** | **0.38 s** |
| Go (standard library cached) | 1.24 s |
| Rust (`-O`) | 1.66 s |
| Goose (to C, then `clang -O2`) | 2.73 s |

Burn has its own code generator and assembles in parallel; Go uses its own toolchain; Rust and Goose hand their code to
LLVM or a C compiler.

Running them:

| Benchmark | Rust | Go | Goose | Burn |
| --- | ---: | ---: | ---: | ---: |
| sum: build and scan an int array | 75 ms | 130 ms | 73 ms | **68 ms** |
| push: 16M small records | 94 ms | 107 ms | 92 ms | **69 ms** |
| strlist: split and scan 2M words | 230 ms | 358 ms | 126 ms | **144 ms** |
| words: count words in a map | 526 ms | 652 ms | 267 ms | **407 ms** |
| particles: float32 vector math | 275 ms | 389 ms | 271 ms | **303 ms** |
| bintrees: build and drop binary trees | 505 ms | 752 ms | 80 ms | **162 ms** |
| tree: walk a 2M-node tree recursively | 54 ms | 254 ms | 51 ms | **50 ms** |
| interp: evaluate an expression tree | 12 ms | 41 ms | 10 ms | **13 ms** |
| graph: breadth-first search, 4M edges | 183 ms | 215 ms | 162 ms | **171 ms** |
| sieve: primes up to 50M | 254 ms | 229 ms | 257 ms | **242 ms** |
| intmap: 10M updates of an int-keyed map | 366 ms | 411 ms | 238 ms | **319 ms** |
| nbody: 5 bodies, 5M steps of `float` math | 176 ms | 407 ms | 250 ms | **272 ms** |

Burn is faster than Go on eleven of the twelve programs, about 1.9 times as fast on average (geometric mean), and faster
than Rust on nine. Against Goose it is ahead on four. On `bintrees` part of the lead comes from the pool: the
Go and Rust versions allocate every node by itself.
