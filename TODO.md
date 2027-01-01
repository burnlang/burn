# TODO

## Done

- Fix Date: the date library is now written in Burn and fully working
- Fix compilation to executable: `burn build` produces real native x86-64 and arm64 executables (Linux and macOS, Apple silicon included)
- Add interfaces: `def interface`, checked conformance, dynamic dispatch and smart casts
- Add better documentation using MDX: see [burnlang/docs](https://github.com/burnlang/docs) and the website at https://burn.opengl.tech/
- Add compiling to JS: `burn build --target js` covers the whole language and standard library
- Errors show up on line 1 even though the error is on another line: every diagnostic now has an exact line and column
- Finish the VSCode Burn LSP: `burn lsp` plus the extension in [vscode-burn](https://github.com/burnlang/vscode-burn)
- Add private and public for imports: `pub` and `priv`
- Add async: `async fun`, `Future<T>` and `await`
- Toolchain installer with `burni`, `burnc`, `burnfmt` and `burn-lsp`
- Formatter written in Burn (`lib/tools/fmt.bn`)
- bvm: a general-purpose virtual machine with an assembler, bytecode format, verifier, host functions and an example language (Ember)
- bvm: linking, `.bar` archives, mixins (`@Inject`, `@Overwrite`, `@Redirect`) and a native bridge
- Annotations: `def annotation`, `@Getter`, `@Setter`, `@Deprecated`, `@Export`, `@Native`, `annotationsOf`
- Bytecode libraries in Burn (`import "lib.bvmc"`) on bvm, in archives and in native executables
- Package manager: ash, `burn init`, `burn.toml`, `burn.lock` and package imports; burnup installs the toolchain
- Closures that capture local variables
- Generics for functions, methods, interfaces, `def type` and `def struct`, including generic structs that extend other structs
- `match` expressions and statements
- Bit operators (`& | ^ ~ << >> >>>`)
- Automatic memory management without a garbage collector: compiler-inserted reference counting with a cycle collector
- Sized number types (`int8` to `uint64`, `float32`) with packed arrays
- Building without the standard library (`--no-std`, `std = false`)
- Self-hosting: the compiler, the command line, `burn doc`, the REPL and the language server are written in Burn and the compiler builds itself
- No Rust: bvm and the runtime are written in Burn too, the toolchain is a native executable, and Burn builds from assembly seeds with only a C compiler
- Fast builds: the toolchain builds itself in about 25 seconds and the test suite runs in under 2 minutes
- `unsafe`, inline assembly for every target, raw memory (`std/memory`) and calling C both ways (`@Extern`)
- Import aliases (`import "std/memory" as Mem`) and imports inside functions and blocks
- bvm: a JIT that compiles hot functions and loops to x86-64 and arm64 machine code, with on-stack replacement, values in registers and inline integer and float arithmetic, arrays and reference counting
- Windows: native x86-64 executables and the whole toolchain (`burn.exe`), cross-built with mingw-w64 and tested on Windows in CI, and an installer (`install.ps1` in burnup)
- Generic enums, `std/result` and the `?` operator for errors that a program expects
- Reflection for fields: `fieldNames`, `getField`, `setField` and `fieldAnnotations`
- Annotations on function parameters, and reflection for functions: `paramNames`, `paramAnnotations` and `annotationsOf(f)`
- Faster native code and builds: floats in registers, values moved on reassignment and into returned values, folded constants, small objects allocated from slabs, no frees at the end of `main`
- Shared libraries: `@Extern(lib: ...)`, `std/dynlib`, calls through addresses and `--link`
- Values: `def value` types that are copied, stored inline in arrays and changed in place with `for &x in values`
- Proofs: `std/proof` states what a function does for every input, and `burn prove` proves it or shows an input that breaks it
- A debugger: `burn debug` with breakpoints, stepping, variables and the calls that led to a line, and `burn debug --dap` for VS Code, Zed and JetBrains IDEs
- bvm: small functions and methods are inlined when a program is loaded, after mixins, for the interpreter and the JIT

## Next

- Native code as fast as Goose on `bench/run.sh`. Burn is now faster than Go on eleven of the twelve programs and faster than Rust on nine, the fastest of the four on `sum`, `push` and `tree`, and faster than Goose on `sieve`. What is left, with what was measured:
  - `bintrees` (about 2x Goose): `make` and `check` run near what clang makes of the same code (a C `check` with the same bounds check saves 17 ms; a C `make` is slower than ours), so the gap is Goose's design: its pool is a stack region that never grows or copies, and its nodes hold self-relative references. Building each tree in a fresh array costs about 35 ms in total (allocation and growth); a size-class region for medium blocks that grows the top block in place did not change it, nor did growing small arrays by 8x. Turning `return 1 + check(l) + check(r)` into a loop with an accumulator (exact under overflow when every term is never negative) took away the self-inlining and gave nothing.
  - `words` and `strlist`: every piece of `split` is an object of its own (2M strings of 32 bytes for `strlist`), where Goose's pieces are slices of the text. Splitting is about 40 ms of `strlist`, bound by writing the new objects to memory (keeping the split loop's counters in registers changed nothing), and the scans after it are bound by reading them back. String views would still need an object per piece; the string header is now smaller (the length is 4 bytes inside the 16-byte header, so a piece of up to 15 bytes is a 32-byte object, peak memory −8%/−11%), so what is left is pieces that are not objects at all.
  - `intmap`: Burn maps keep insertion order, so an update reads the index slot and then the value in a separate array, two cache misses where Goose's map has one. Moving values into 24-byte index slots made the table half as big again and gave nothing back; 16-byte slots of the whole hash and the value, with a side array of positions, made `intmap` 8% slower. Doing the update inline at the call site (hash and probe in the function) saved 6% of the instructions and no time. A layout without positions per slot (insertion order kept only for maps that are walked) is what is left to try.
  - `nbody` (about 9% behind Goose): the pair loop keeps `bs[i]`'s fields in registers and folds field loads into the arithmetic; what is left is a bounds check per access to `bs[j]` and two-operand SSE copies, and clang pairs `x` and `y` in one `mulpd`.
  - `particles` and `graph` (5 to 10% behind): `particles` is bound by memory bandwidth (writing `x` and `y` with one 8-byte store, as clang does, changed nothing); `graph` keeps a bounds check on every `dist[w]` and `out[k]`, where Goose's typed indices need none.
  - `interp` (13 ms against 10): Goose's `eval` handles leaf children without a call. Inlining `eval` into itself once makes it larger than the register-allocating generator handles well (more stack slots than it saves).
  - The Goose suite's `blur` is left out: it is 18 times slower in Burn, because its 2D index arithmetic keeps every bounds check and no loop is vectorized.
  - The register-allocating generator (`compiler/src/native/rx.bn`) does functions with a loop or a recursive call on x86-64 for Linux and macOS, including the runtime's own loops. Not handled yet: indirect and interface calls, more than six arguments, `try`, `asm`, Windows, and loops over `int32` arrays that `x86.bn` vectorizes (it declines those).
  - SIMD for more loop shapes than integer sums over `int32` and `uint32` arrays (`[int]` sums need an overflow check per lane; float loops and loops that store).
- Found by an audit of the runtime and the middle end, not fixed yet:
  - JavaScript keeps `int` values as JavaScript numbers, so `int` values above 2^53 lose their low bits (`uint64` is exact: it uses BigInt).
  - `for c in s` builds an array of one-character strings first (ASCII characters cost no memory), and `for k, v in m` looks every value up by key, which also lets the body see values it changed for later keys.
  - Constant folding stops at literal operands: `x + 0`, `x * 1` and an `if` on a constant left over after inlining are kept.
  - Functions with a managed local or result are never inlined. Allowing it passes every test (also under `BURN_RC_CHECK`) but makes the compiler 15% bigger and compiling 2 to 3% slower, with no benchmark getting faster, so it stays as it is.
- The runtime's memory management is still about a third of the time the compiler spends compiling itself, now mostly freeing objects (`dropChildren`, `freeObj`, `releaseAny`) and allocating them; the cycle collector runs three times instead of seven. Making both cheaper speeds up every program and every build.
- Compile a Burn program as several bytecode modules, one per source file
