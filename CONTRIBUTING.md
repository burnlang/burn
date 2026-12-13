# Contributing to Burn

Thanks for wanting to help. Bug reports, fixes, new features, tests, docs and benchmarks are all welcome. This guide
covers how the repository is built and tested, and what a pull request needs to get merged.

By taking part you agree to the [Code of Conduct](CODE_OF_CONDUCT.md). Report security problems privately, as
[SECURITY.md](SECURITY.md) describes, not in an issue.

## Where things live

Burn is spread over several repositories in [burnlang](https://github.com/burnlang):

| Repository | Holds |
| --- | --- |
| `burn` (this one) | the compiler, bvm, the runtime, the standard library, the formatter, the language server and the tests |
| `docs` | the documentation at [burn.opengl.tech](https://burn.opengl.tech), including the changelog |
| `burnup` | the installer and toolchain manager |
| `ash` and `ash-index` | the package manager and the official package index |
| `vscode-burn`, `zed-burn`, `intellij-burn` | the editor extensions |
| `action-runner` | the GitHub Action that sets up Burn in CI |

In this repository:

| Folder | Holds |
| --- | --- |
| `compiler/src/` | the compiler, written in Burn; [compiler/README.md](compiler/README.md) maps each folder |
| `compiler/boot/` | the seeds: an earlier compiler as assembly, which the build starts from |
| `lib/rt/` | the runtime of native executables and bvm, written in Burn |
| `lib/std/` | the standard library |
| `lib/js/` | the runtime of programs compiled to JavaScript |
| `lib/tools/` | the formatter |
| `tests/` | test programs and the end-to-end tests (`tests/run.bn`) |
| `bench/` | the benchmarks against Rust, Go and Goose |
| `scripts/` | building, testing and bootstrapping |

## Building

You need a C compiler (`cc`, gcc or clang: it assembles and links the generated code), `tar` and `xz`. No Burn
installation is needed: the build starts from the seed in `compiler/boot/`.

```sh
sh scripts/package.sh --prefix /tmp/burn-dev     # build a toolchain from this checkout (about a minute)
/tmp/burn-dev/bin/burn run examples/fib.bn       # try it
```

`package.sh` builds the compiler with itself in stages and checks that the last two stages give the same assembly,
byte for byte. **Warnings are errors** in the compiler and the runtime, so fix every warning before building.

Windows release archives are cross-built on Linux with `scripts/package-windows.sh`.

The playground on the documentation site runs the compiler in the browser: `scripts/playground.sh out.js` compiles
its front end and JavaScript backend (`compiler/src/bin/playground.bn`) to one JavaScript file, which the
documentation repository copies in as a static file.

## Testing

```sh
sh scripts/test.sh --toolchain /tmp/burn-dev -j 8              # every test
sh scripts/test.sh --toolchain /tmp/burn-dev vm_matches_expected_output   # only some tests
```

The tests run each program in `tests/` on bvm, as a native executable and as JavaScript, and compare the results.
`burn tests/run.bn --list` names all the tests. CI also runs them for arm64 under qemu, on Apple silicon and on
Windows.

Where to add a test:

| Change | Test |
| --- | --- |
| a language feature or a runtime fix | a program in `tests/cases/` with its expected output in a `.out` file next to it |
| a new compile error or warning | `tests/errors/<name>.bn` with the expected message in `<name>.err` |
| a fix suggestion | `tests/fix/` |
| the command line, projects, the debugger or the language server | `tests/e2e/` and `tests/run.bn` |

A test program should print its results, so that every backend can be compared with the same `.out` file.

## Code style

- Format with `burn fmt` (`burn fmt --check` must pass). CI checks `examples/`, `lib/std/` and `lib/tools/`.
- No `//` comments in the source. Document public functions and types with Burndoc (`/** ... */`): what it does,
  its parameters and anything surprising. Code should explain itself through names; when it can't, say why in the
  Burndoc of the function.
- Prefer clear code over clever code, except in the runtime's hot paths, where speed matters and a benchmark proves
  it.
- Keep compile time in mind: the compiler builds itself in a few seconds, and changes should keep it that way.

## Generated files

Some sources are generated and committed. Regenerate them when you change what they come from:

| File | Comes from | Regenerate with |
| --- | --- | --- |
| `compiler/src/js/prelude.bn` | `lib/js/prelude.js` | `burn compiler/src/bin/genjs.bn > compiler/src/js/prelude.bn` |
| `compiler/src/project/stdlib.bn` | `lib/std/`, `lib/tools/fmt.bn` | `burn compiler/src/bin/genstd.bn > compiler/src/project/stdlib.bn` |
| `compiler/src/doc/assets.bn` | `lib/doc/` | `burn compiler/src/bin/gendoc.bn > compiler/src/doc/assets.bn` |
| `tests/bvm/runtime.out` | the runtime functions | `bvm runtime > tests/bvm/runtime.out` |

Run them with a toolchain built from your checkout.

## Adding a runtime function

A function in `lib/rt` that compiled code calls (an `Rt` call in the HIR) has to be registered for every backend:

1. The function itself in `lib/rt`, with `@Extern("burn_<name>")`.
2. `compiler/src/bvm/rtfns.bn`: append its name to `RT_NAMES`, its symbol to `RT_SYMBOLS` and its argument count to
   `RT_ARGC`, declare it with `@Extern`, and add it to the `__cfun` table at the end.
3. `compiler/src/vm/runtime.bn`: map the name to the symbol.
4. `lib/js/prelude.js`: the JavaScript version, then regenerate `prelude.bn`.
5. Regenerate `tests/bvm/runtime.out`.

The ownership pass treats arguments of runtime functions as borrowed and their results as owned. If the function can
free values, add it to `RELEASERS` in `compiler/src/lower/borrow.bn`.

## Changing the language

The compiler is built from the seed in `compiler/boot/`, so `compiler/src` can only use features the seed knows. A new
feature can be used in the compiler itself only after the seeds are updated (`scripts/bootstrap.sh --update`).

For a new feature, update:

- the parser, the checker and every backend: bvm, x86-64, arm64 and JavaScript;
- the formatter (`lib/tools/fmt.bn`), if it adds syntax;
- the editor grammars in the extension repositories, if it adds a keyword;
- the documentation in `burnlang/docs`, and the "Unreleased" section of its `content/changelog.mdx`.

## Performance changes

Measure before and after with the benchmarks:

```sh
BURN=/tmp/burn-dev/bin/burn sh bench/run.sh
```

The script checks that every language prints the same result, and prints build times and the best of five runs. A
pull request that claims a speedup should include those numbers. Also check that building the compiler doesn't get
slower.

## Pull requests

- One change per pull request. Split large work into parts that each build, pass the tests and can be merged on
  their own.
- Describe what changed and why, how you tested it and, for speed changes, the numbers.
- All tests pass, `burn fmt --check` passes and the build has no warnings.
- User-visible changes come with documentation in `burnlang/docs`.
- Keep commit messages short: a summary line, a blank line, then what changed and why.

For a large change, such as new syntax or a new backend, open an issue first so the design can be agreed on before you
write the code.

## Questions

Open an issue or a discussion. A question is a contribution too: if something here was unclear, that's a bug in this
guide.

Burn is licensed under GPL-3.0. By contributing, you agree that your contributions are licensed under it too.
