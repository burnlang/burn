# Security policy

## Supported versions

Security fixes go into `master` and ship as a patch release of the newest stable release (`26.1.1`, `26.1.2`, …).
Update with `burnup update` to get a fix.

| Version | Gets security fixes |
| --- | --- |
| `master` | yes |
| the newest stable release (`26.1.x`) | yes, as patch releases |
| `-experimental-N` pre-releases | no; move to the stable release |
| older releases | no |

This policy also covers the other repositories of the [burnlang](https://github.com/burnlang) organization: burnup,
ash, the ash index, the editor extensions, the GitHub Action and the documentation site.

## What counts as a vulnerability

Report anything that lets input or a program get around what Burn promises. For example:

- **Memory safety in safe code.** A program with no `unsafe`, `asm`, `@Extern` or dynamic library calls reads or
  writes memory it shouldn't: a value used after it was freed, an index past the end of an array without an error,
  a type confusion. This holds for native executables, bvm and the JIT alike.
- **Untrusted input.** The standard library crashes, hangs or corrupts memory on data a program reads from outside:
  `parseJSON`, `std/http` requests and responses, `std/fs` paths, `split`, `parseInt` and the other text functions.
- **bvm files.** The bvm verifier accepts a `.bvm` or `.bar` file that then breaks memory safety in the interpreter
  or the JIT.
- **The toolchain.** `burn`, `burnup` or `ash` run code, write files outside the project or the toolchain folder, or
  download something other than what was asked for. That includes the install scripts (`install.sh`,
  `install.ps1`) and how releases and packages are fetched and checked.
- **The language server.** Opening a project in an editor runs code from it, other than an explicit build or debug
  command.

## What is not a vulnerability

- **Code that is unsafe by design.** `unsafe` functions, `asm` blocks, `@Extern` declarations, `std/dynlib` and
  `std/process` can do anything the operating system allows. A bug that needs one of them in the program itself is a
  normal bug: open an issue.
- **Running untrusted programs.** A Burn program has the same rights as any other program you run. Burn has no
  sandbox, so `burn run untrusted.bn` is as safe as running an untrusted executable.
- **Programs that use a lot of resources.** An endless loop or deep recursion stops at the stack or heap limit with
  an error. Hitting those limits is not a vulnerability.
- **Crashes of the compiler** on odd source code. Report them as issues, unless they can be used for one of the
  points above.

## Reporting a vulnerability

**Don't open a public issue.** Report it privately through GitHub:

1. Go to [Report a vulnerability](https://github.com/burnlang/burn/security/advisories/new) (Security tab →
   Advisories → Report a vulnerability). For one of the other repositories, use its Security tab instead.
2. Describe the problem and its impact.
3. Give the smallest program or input that shows it, the Burn version (`burn --version`), the operating system and
   the processor.
4. Add a fix if you have one. It's welcome, but not required.

## What happens next

- We acknowledge your report within 48 hours.
- Within 7 days we tell you whether we can reproduce it and what we plan to do.
- We keep you updated in the advisory until it's fixed. We publish the advisory with the release that contains the
  fix, and credit you unless you'd rather stay anonymous.
- Please keep the details private until the advisory is published. If a fix takes longer than 90 days, we agree on
  a date with you.

Thank you for helping keep Burn and its users safe.
