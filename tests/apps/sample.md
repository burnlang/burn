# Burn notes

Burn is a small language with a **fast** compiler
and a *friendly* standard library.

## Getting started

1. Install the toolchain.
2. Run `burn run hello.bn`.
3. Read the [guides](https://burn.opengl.tech/guides).

Things it can build:

- command line tools
- web APIs with `std/http`
* games in the terminal

```burn
fun main() {
    print("1 < 2 && 3 > 2")
}
```

### Escaping

Text like <b>tags</b> & "quotes" is escaped, and a lone * stays as it is.
