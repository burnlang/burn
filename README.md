<p align="center">
    <picture>
        <source media="(prefers-color-scheme: dark)" srcset="assets/lockup-dark.svg">
        <img src="assets/lockup-light.svg" alt="Burn" width="320">
    </picture>
</p>

<h1 align="center">Burn</h1>

<p align="center"><b>Builds like a script, runs like Go.</b></p>

<p align="center">
    <a href="https://burn.opengl.tech/playground">Playground</a> ·
    <a href="https://burn.opengl.tech/tutorial">Tutorial</a> ·
    <a href="https://burn.opengl.tech/guides">Guides</a> ·
    <a href="https://burn.opengl.tech/">Documentation</a> ·
    <a href="examples/apps">Examples</a>
</p>

Burn is a statically typed programming language with type inference and smart casts. You run programs instantly while
you work on them, and build them into one small native executable for Linux, macOS or Windows when you ship them, in a
fraction of a second and without LLVM. Burn is written in Burn.

Current version: **27.1.0-experimental-1**, the first pre-release of 27.1. The latest stable release is **26.1.1**, and code
written for 26.1 keeps compiling with every `26.1.x` fix release.

```burn
def interface Shape {
    fun area(): float
}

def struct Circle(radius: float) :: Shape {
    fun area(): float {
        return 3.14159 * radius * radius
    }
}

fun describe(value: any): string {
    if (value is Shape) {
        return "a shape with area ${value.area()}"
    }
    return "something else"
}

fun main() {
    print(describe(new Circle(2)), describe("text"))
}
```

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/burnlang/burnup/master/install.sh | sh
```

This installs [burnup](https://github.com/burnlang/burnup), the toolchain and [ash](https://github.com/burnlang/ash),
the package manager, into `~/.burn/bin`. Burn runs on Linux and macOS, on x86-64 and arm64, and on Windows x86-64.
Building native executables needs a C compiler (`cc`; on Windows `gcc` from MinGW-w64, such as MSYS2 or w64devkit).

On Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/burnlang/burnup/master/install.ps1 | iex
```

or unzip `burn-windows-x86_64.zip` from the [releases](https://github.com/burnlang/burn/releases) and add its `bin`
folder to `PATH`.

## Use

```sh
burn run app.bn                 # run a program right away
burn build app.bn               # build a native executable ./app
burn build app.bn --target js   # or JavaScript, bytecode (bvm) or a runnable archive (bar)
burn repl                       # an interactive session
burn fmt -w app.bn              # format a file
burn test                       # run a project's tests
ash init                        # start a project
ash install github.com/you/lib  # add a package
```

`burni` and `burnc` are short forms of `burn run` and `burn build`.

Editors get completion, errors, hover and go to definition from `burn lsp`; there are extensions for
[VS Code](https://marketplace.visualstudio.com/items?itemName=burnlang.burn-language-server), [IntelliJ](https://github.com/burnlang/intellij-burn) and
[Zed](https://github.com/burnlang/zed-burn).

## What you can build

- **Command line tools**: [`examples/apps/wordfreq.bn`](examples/apps/wordfreq.bn), and the
  [command line tool guide](https://burn.opengl.tech/guides/cli-tool).
- **Web APIs and services**: `std/http` has a server; [`examples/apps/notes_api.bn`](examples/apps/notes_api.bn) is a
  JSON API in about 60 lines, built in the [web server guide](https://burn.opengl.tech/guides/web-server).
- **Bots**: [discord.bn](https://github.com/S42yt/discord.bn) is a Discord library written in Burn, with an example bot.
- **Programs that call C**: any C library or DLL, linked or loaded at run time
  ([calling C](https://burn.opengl.tech/guides/calling-c)).

Each one ships as a single executable: no runtime to install next to it.

## The language

- Types are inferred, and checks such as `x is string` or `x != null` narrow a variable's type (smart casts).
  `T?` marks a value that can be `null`.
- `def type`, `def struct`, `def interface`, `def enum` and `def annotation` define every kind of type. Structs have
  constructors, methods, inheritance and static members.
- Generics, `match`, closures, `async` / `await` on threads, sized numbers (`uint8`, `float32`, …) and checked
  integer overflow.
- Memory is freed by reference counting that the compiler inserts, with a collector for cycles; there is no garbage
  collector pause and nothing to free by hand.
- `unsafe` code can use raw memory, inline assembly and C functions (`@Extern`).
- The standard library covers strings, collections, math, files, processes, dates and times, JSON, command line
  arguments, logging, testing, and an HTTP client and server.

## How it runs

`burni` compiles a program to bytecode for bvm, the Burn virtual machine, and runs it right away. bvm interprets code
at first and compiles functions that run often to x86-64 or arm64 machine code, so hot code runs close to native
speed. `burnc` compiles a program to native code instead, or to JavaScript.

The compiler, the toolchain, bvm and the runtime are all written in Burn. To build Burn from source you only need a C
compiler: the repository keeps the compiler as assembly (`compiler/boot`), which builds the current sources.

## Speed

Burn compiles fast. Twelve benchmark programs, nine from the suite of
[Goose](https://github.com/aardappel/goose/tree/main/bench) and three of Burn's own, build into native executables in:

| Language | All twelve programs |
| --- | ---: |
| **Burn** | **0.38 s** |
| Go (standard library cached) | 1.24 s |
| Rust (`-O`) | 1.66 s |
| Goose (to C, then `clang -O2`) | 2.73 s |

That is the whole way from source to an optimized native executable. Burn has its own code generator and assembles in
parallel; Go uses its own toolchain; Rust and Goose hand their code to LLVM or a C compiler. Goose's own front end is
quick, and most of its time is spent in clang.

The compiler (69,000 lines of Burn) builds itself into a native executable in about 1.5 seconds and type-checks itself
in 0.45 seconds.

At run time, Burn is faster than Go on eleven of the twelve programs and faster than Rust on nine. It is the fastest of
the four on `sum`, `push` and `tree`, and faster than Goose on `sieve` too; Goose, which compiles through clang, is
ahead on the rest. Each program does the same work in every language and prints the same checksum (best of 5 runs on
one x86-64 Linux machine, the better of two such rounds, all measured together, so the numbers compare within a row but
not with earlier runs):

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

`push`, `particles`, `bintrees`, `tree` and `nbody` keep their records inline in arrays with
[`def value`](https://burn.opengl.tech/language/types#def-value), like the Goose versions (`bintrees` and `tree` build
their trees in a pool of nodes, as Goose's do, while the Rust and Go `bintrees` allocate every node), and every
version draws its random numbers with xorshift over `uint64`. `bench/run.sh` builds and runs all of them; see
[bench/README.md](bench/README.md) for what each program does and where each version comes from. Closing the rest of
the gap is on the [TODO list](TODO.md).

## Documentation

The documentation is at **[burn.opengl.tech](https://burn.opengl.tech/)**: the language, the
standard library, the tools, bvm, how Burn works inside, and the
[changelog](https://burn.opengl.tech/changelog). Its sources are in
[burnlang/docs](https://github.com/burnlang/docs).

## Repository

| Folder | Holds |
| --- | --- |
| `compiler/` | the compiler, the command line, bvm, the language server and `burn doc` ([compiler/README.md](compiler/README.md)) |
| `lib/std/` | the standard library |
| `lib/rt/` | the runtime of compiled programs and bvm |
| `lib/tools/` | the formatter and other tools written in Burn |
| `tests/` | test programs and the end-to-end tests |
| `examples/` | short examples of the language, complete programs in `examples/apps`, and Ember, a small language built on bvm |
| `scripts/` | building, testing and bootstrapping the toolchain |

```sh
sh scripts/package.sh --prefix ~/.burn   # build and install the toolchain from this checkout
sh scripts/test.sh                       # build a toolchain and run every test
```

Contributions are welcome: [CONTRIBUTING.md](CONTRIBUTING.md) explains how to build, test and send changes, and the
[good first issues](https://github.com/burnlang/burn/labels/good%20first%20issue) are a place to start. Please
follow the [Code of Conduct](CODE_OF_CONDUCT.md), and report security problems privately as [SECURITY.md](SECURITY.md)
describes.

## License

GPL-3.0, see [LICENSE](LICENSE).
