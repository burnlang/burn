#!/bin/sh
# Builds and times six benchmarks from the Goose suite (https://github.com/aardappel/goose/tree/main/bench)
# in Burn, Go, Rust and Goose: the same work and the same checksums in every language.
#
# Usage: bench/run.sh <goose checkout>
#   Needs burn, go, rustc, clang and a built goose compiler (<goose checkout>/build/goose).
#   The Rust and Goose programs are the suite's own (`rust/*.rs` and `goose/*.goose`), at its medium sizes.
set -eu

GOOSE_DIR="$(cd "$1" && pwd)"
ROOT="$(cd "$(dirname "$0")" && pwd)"
OUT="${TMPDIR:-/tmp}/burn-bench"
BURN="${BURN:-burn}"
rm -rf "$OUT"
mkdir -p "$OUT"
NAMES="sum push strlist words particles bintrees"

rust_file() {
    case $1 in
        strlist) echo strlist_owned ;;
        words) echo words_hashmap ;;
        particles) echo particles_scalar ;;
        bintrees) echo bintrees_box ;;
        *) echo "$1" ;;
    esac
}

goose_file() {
    case $1 in
        particles) echo particles_scalar ;;
        *) echo "$1" ;;
    esac
}

size() {
    case $1 in
        sum|push) echo 16000000 ;;
        strlist) echo 2000000 ;;
        words) echo 4000000 ;;
        particles) echo 1000000 ;;
        bintrees) echo 17 ;;
    esac
}

cp "$GOOSE_DIR/bench/rust/bench.rs" "$GOOSE_DIR/bench/goose/rng.goose" "$OUT/"
for b in $NAMES; do
    r=$(rust_file "$b")
    g=$(goose_file "$b")
    sed -E "s/^(const [A-Z]+: i64 = )[0-9]+;( +\/\/ BENCH_N)/\1$(size "$b");\2/" "$GOOSE_DIR/bench/rust/$r.rs" > "$OUT/$r.rs"
    sed -E "s/^(let [A-Z]+ = )[0-9]+;( +\/\/ BENCH_N)/\1$(size "$b");\2/" "$GOOSE_DIR/bench/goose/$g.goose" > "$OUT/$g.goose"
    cp -r "$ROOT/go/$b" "$OUT/go_$b"
done

ms() {
    s=$(date +%s%N)
    "$@" > /dev/null 2>&1
    e=$(date +%s%N)
    echo $(( (e - s) / 1000000 ))
}

echo "Building (each language, all six programs):"
for b in $NAMES; do (cd "$OUT/go_$b" && go build -o /dev/null .); done
tb=0; tg=0; tr=0; to=0
for b in $NAMES; do
    r=$(rust_file "$b")
    g=$(goose_file "$b")
    tb=$((tb + $(ms "$BURN" build "$ROOT/burn/$b.bn" -o "$OUT/$b.burn")))
    tg=$((tg + $(ms sh -c "cd '$OUT/go_$b' && go build -o '$OUT/$b.go' .")))
    tr=$((tr + $(ms rustc -O -C codegen-units=1 "$OUT/$r.rs" -o "$OUT/$b.rust")))
    to=$((to + $(ms sh -c "'$GOOSE_DIR/build/goose' -O2 --standalone -o '$OUT/$g.c' '$OUT/$g.goose' && clang -O2 '$OUT/$g.c' -o '$OUT/$b.goose' -lm -lpthread")))
done
echo "  Burn  ${tb} ms"
echo "  Go    ${tg} ms (standard library cached)"
echo "  Rust  ${tr} ms"
echo "  Goose ${to} ms (to C, then clang -O2)"

echo "Running (best of 5):"
for b in $NAMES; do
    "$OUT/$b.rust" > "$OUT/$b.expected"
    line="  $b:"
    for l in rust go goose burn; do
        "$OUT/$b.$l" | cmp -s - "$OUT/$b.expected" || { echo "$b: $l prints a different checksum"; exit 1; }
        best=999999
        for i in 1 2 3 4 5; do
            t=$(ms "$OUT/$b.$l")
            [ "$t" -lt "$best" ] && best=$t
        done
        line="$line $l ${best} ms,"
    done
    echo "$line"
done
