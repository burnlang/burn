#!/bin/sh
# Builds and times twelve benchmarks (nine from the Goose suite, three of Burn's own) in Burn, Go, Rust and Goose;
# see bench/README.md.
#
# Usage: bench/run.sh
#   Needs burn, go, rustc, clang and goose; BURN and GOOSE pick other burn and goose executables.
set -eu

ROOT="$(cd "$(dirname "$0")" && pwd)"
OUT="${TMPDIR:-/tmp}/burn-bench"
BURN="${BURN:-burn}"
GOOSE="${GOOSE:-goose}"
rm -rf "$OUT"
mkdir -p "$OUT"
NAMES="sum push strlist words particles bintrees tree interp graph sieve intmap nbody"

rust_file() {
    case $1 in
        strlist) echo strlist_owned ;;
        words) echo words_hashmap ;;
        particles) echo particles_scalar ;;
        bintrees) echo bintrees_box ;;
        tree) echo tree_arena ;;
        interp) echo interp_arena ;;
        graph) echo graph_csr ;;
        *) echo "$1" ;;
    esac
}

goose_file() {
    case $1 in
        particles) echo particles_scalar ;;
        graph) echo graph_csr ;;
        *) echo "$1" ;;
    esac
}

cp "$ROOT"/rust/*.rs "$ROOT"/goose/*.goose "$OUT/"
for b in $NAMES; do
    cp -r "$ROOT/go/$b" "$OUT/go_$b"
done

ms() {
    s=$(date +%s%N)
    "$@" > /dev/null 2>&1
    e=$(date +%s%N)
    echo $(( (e - s) / 1000000 ))
}

echo "Building (each language, all twelve programs):"
for b in $NAMES; do (cd "$OUT/go_$b" && go build -o /dev/null .); done
tb=0; tg=0; tr=0; to=0
for b in $NAMES; do
    r=$(rust_file "$b")
    g=$(goose_file "$b")
    tb=$((tb + $(ms "$BURN" build "$ROOT/burn/$b.bn" -o "$OUT/$b.burn")))
    tg=$((tg + $(ms sh -c "cd '$OUT/go_$b' && go build -o '$OUT/$b.go' .")))
    tr=$((tr + $(ms rustc -O -C codegen-units=1 "$OUT/$r.rs" -o "$OUT/$b.rust")))
    to=$((to + $(ms sh -c "cd '$OUT' && '$GOOSE' -O2 --standalone -o '$g.c' '$g.goose' && clang -O2 '$g.c' -o '$b.goose' -lm -lpthread")))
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
