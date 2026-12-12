# Benchmarks

Six programs from the benchmark suite of [Goose](https://github.com/aardappel/goose/tree/main/bench), in four
languages. Every version does the same work and prints the same checksums.

| Folder | What it is |
| --- | --- |
| `burn/` | the Burn versions; like the Goose versions, `push`, `particles` and `bintrees` keep records inline with `def value`, and `bintrees` builds each tree in a pool of nodes |
| `go/` | the Go versions |
| `rust/` | the suite's own Rust versions (`sum.rs`, `push.rs`, `strlist_owned.rs`, `words_hashmap.rs`, `particles_scalar.rs`, `bintrees_box.rs`) and their shared `bench.rs` |
| `goose/` | the suite's own Goose versions and their shared `rng.goose` |

The Rust and Goose files come from [aardappel/goose](https://github.com/aardappel/goose) at commit `6259e6baa51f3f733e1f8fdcba9dd123259e9aea`,
with the size on each `// BENCH_N` line set to the suite's medium size. They are under the Apache License 2.0, in
`rust/LICENSE` and `goose/LICENSE`; the rest of this folder is under Burn's license.

```sh
bench/run.sh
```

builds all four versions of every program, checks that they print the same checksums, and times the build and the run
(best of 5). It needs `burn`, `go`, `rustc`, `clang` and the `goose` compiler (set `BURN` and `GOOSE` to use
others than the ones on `PATH`).
