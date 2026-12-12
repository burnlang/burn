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
- A debugger: `burn debug` with breakpoints, stepping, variables and the calls that led to a line, and `burn debug --dap` for VS Code, Zed and JetBrains IDEs
- bvm: small functions and methods are inlined when a program is loaded, after mixins, for the interpreter and the JIT

## Next

- Native code as fast as Goose on `bench/run.sh`. Burn is now faster than Go on eleven of the twelve programs, the fastest of the four on `push` and as fast as Goose on `sum`. What is left:
  - `graph` and `tree`: `main` of `graph` has more hot locals than the five saved registers, so the breadth-first search keeps its queue head, vertex and distance on the stack; `tree` is a recursive walk whose locals all live on the stack. Both wait on the register allocator below.
  - Measured where the instructions go: loads and stores of locals on the stack are 40% of `tree`, 25% of `bintrees` and `interp` and 13% of `graph`. Giving the locals of functions without loops the five saved registers (a lower heat threshold) does not help, because saving and restoring them on every call, also on the calls that return early, costs as much as it saves; it needs shrink-wrapping (saving a register only on the paths that use it) or a register allocator. Keeping an array's length in a register across a loop that only pushes to it cut 2 to 4% of the instructions of `strlist` and `sum` but no time, and cost 0.6% more compile time, so it is not done.
  - `intmap`: Burn maps keep insertion order, so an update reads the index slot and then the value in a separate array, two cache misses where Goose's map has one. Measured: skipping the value array would make `intmap` about 20% faster, but moving values into 24-byte index slots (hash and position, key, value) made the table half as big again and gave nothing back. 16-byte slots of the whole hash (`hashBits` is invertible, so it identifies a number key) and the value, with a side array of positions for removal and insertion order, made the counting loop cheaper but `intmap` 8% slower: the side array is written in random order on every insert and every growth. A layout without positions per slot (for example insertion order kept only for maps that are walked) is what is left to try.
  - `nbody` (343 ms against Rust's 216): the pair loop is about 65 instructions against Rust's 30; results go through xmm0 and are copied to the local's register instead of computed in place, and each access to `bs[i]` and `bs[j]` keeps its bounds check.
  - `sieve` is bound by memory in every language; Go is a little ahead.
  - The Goose suite's `blur` is left out: it is 18 times slower in Burn, because its 2D index arithmetic keeps every bounds check and no loop is vectorized.
  - `words` and `strlist`: string views for `split` and `substring`, so pieces point into the text instead of being copied into new strings (splitting is most of the gap; the scans after it are bound by memory, so cutting their instructions, for example one ASCII check per statement instead of per operation, did not change the time). Moving values at their last use would also let `for w in split(..) { words.push(w) }` take the pieces over instead of counting each twice.
  - `bintrees` (about 65 instructions per node against Goose's 40): `check` reaches nodes through the pool and an index with bounds checks where Goose holds a reference, and its second recursive call could become a loop (tail recursion with an accumulator), which needs care so that integer overflow is still reported exactly where it was. Giving the parameters of recursive functions registers cost more in saving them than it saved.
  - `particles` (about 12% behind): the inner loop is 18 instructions against clang's 16, which adds `x` and `y` with one `addps` and counts by byte offset instead of index.
  - Everywhere: a register allocator that keeps more than five locals in registers and passes values between expressions in registers instead of through `rax` and the stack. Locals of functions without loops still live in memory.
  - SIMD for more loop shapes than integer sums over `int32` and `uint32` arrays (`[int]` sums need an overflow check per lane; float loops and loops that store).
  - Constant locals (`var n = 4000000` never set again): replacing them by their constant is correct but made compiling 2% slower for a 0.3% gain, so it is not done; doing it while lowering, where the tree is rebuilt anyway, would be cheaper.
- Found by an audit of the runtime and the middle end, not fixed yet:
  - JavaScript keeps `int` values as JavaScript numbers, so `int` values above 2^53 lose their low bits (`uint64` is exact: it uses BigInt).
  - `for c in s` builds an array of one-character strings first (ASCII characters cost no memory), and `for k, v in m` looks every value up by key, which also lets the body see values it changed for later keys.
  - Constant folding stops at literal operands: `x + 0`, `x * 1` and an `if` on a constant left over after inlining are kept.
  - Functions with a managed local or result are never inlined. Allowing it passes every test (also under `BURN_RC_CHECK`) but makes the compiler 15% bigger and compiling 2 to 3% slower, with no benchmark getting faster, so it stays as it is.
- The runtime's memory management is still about a third of the time the compiler spends compiling itself, now mostly freeing objects (`dropChildren`, `freeObj`, `releaseAny`) and allocating them; the cycle collector runs three times instead of seven. Making both cheaper speeds up every program and every build.
- Locals in the registers that calls change (rsi, rdi, r8, r9, r11). Tried three ways:
  - per-statement liveness, saving them around statements that call: correct, but only `push` gained (5%) and building got 8% slower;
  - integer locals in rsi and rdi in loops that call nothing: no measurable gain, because the benchmarks' hot loops either call something or fit in the saved registers;
  - the first two parameters left in rdi and rsi in functions that call nothing: 0.2%, because almost every function retains or releases something.
  A real register allocator is the next step there.
- Compile a Burn program as several bytecode modules, one per source file
