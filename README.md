<p align="center">
    <picture>
        <source media="(prefers-color-scheme: dark)" srcset="assets/lockup-dark.svg">
        <img src="assets/lockup-light.svg" alt="Burn" width="320">
    </picture>
</p>

<h1 align="center">Burn</h1>

<p align="center"><b>Builds like a script, outruns Go.</b></p>

<p align="center">
    <a href="https://burn.s42yt.dev/playground">Playground</a> ·
    <a href="https://burn.s42yt.dev/tutorial">Tutorial</a> ·
    <a href="https://burn.s42yt.dev/guides">Guides</a> ·
    <a href="https://burn.s42yt.dev/">Documentation</a> ·
    <a href="examples/apps">Examples</a>
</p>

Burn is a statically typed language with type inference and smart casts. Programs run instantly while you work on them,
and build into one small native executable for Linux, macOS or Windows, in a fraction of a second and without LLVM.
Those programs run faster than Go and often faster than Rust ([benchmarks](bench/README.md)). Burn is written in Burn.

```burn
def enum Shape {
    Circle(radius: float),
    Square(side: float)
}

fun area(s: Shape): float {
    return match s {
        Shape.Circle => 3.14159 * s.radius * s.radius,
        Shape.Square => s.side * s.side
    }
}

fun main() {
    for s in [Shape.Circle(2.0), Shape.Square(3.0)] {
        print("${s} has area ${area(s)}")
    }
}
```

## Install

```sh
# Linux and macOS
curl -fsSL https://raw.githubusercontent.com/burnlang/burnup/master/install.sh | sh
```

```powershell
# Windows, in PowerShell
irm https://raw.githubusercontent.com/burnlang/burnup/master/install.ps1 | iex
```

This installs Burn, its package manager [ash](https://github.com/burnlang/ash) and the updater
[burnup](https://github.com/burnlang/burnup). Building native executables also needs a C compiler; see
[Installation](https://burn.s42yt.dev/tooling/installation) for that and the supported platforms, and
[Editors](https://burn.s42yt.dev/tooling/editors) for the VS Code, IntelliJ and Zed extensions.

## Use

```sh
burn run app.bn      # run a program right away
burn build app.bn    # build a native executable
burn test            # run a project's tests
ash init             # start a project
```

`burn --help` lists the rest.

## Learn more

- [Tutorial](https://burn.s42yt.dev/tutorial) and [guides](https://burn.s42yt.dev/guides): command line tools,
  web servers, calling C and more
- [Documentation](https://burn.s42yt.dev/): the language, the standard library, the tools and how Burn works inside
- [Changelog](https://burn.s42yt.dev/changelog) and [releases](https://github.com/burnlang/burn/releases)
- [Example programs](examples/apps) and [benchmarks](bench/README.md) against Go, Rust and Goose

## Contributing

[CONTRIBUTING.md](CONTRIBUTING.md) explains how the repository is laid out and how to build, test and send changes.
The [good first issues](https://github.com/burnlang/burn/labels/good%20first%20issue) are a place to start. Please
follow the [Code of Conduct](CODE_OF_CONDUCT.md), and report security problems as [SECURITY.md](SECURITY.md) describes.

## License

GPL-3.0, see [LICENSE](LICENSE).
