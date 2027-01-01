# Example programs

Complete programs, each a single file that runs with `burn run` and builds to one executable with `burn build`.

| Program | What it shows |
| --- | --- |
| [`wordfreq.bn`](wordfreq.bn) | a command line tool: options with `std/cli`, files or standard input, maps, sorting |
| [`todo.bn`](todo.bn) | subcommands, a data file, exit codes and messages on standard error |
| [`notes_api.bn`](notes_api.bn) | a JSON web API with `std/http`'s `Server`: routes, path parameters, status codes |
| [`releases.bn`](releases.bn) | calling a web API with `std/http`, JSON, and `Result` for errors |
| [`life.bn`](life.bn) | Conway's Game of Life animated in the terminal |
| [`markdown.bn`](markdown.bn) | a Markdown to HTML converter: headings, paragraphs, lists, code blocks and inline markup |

```sh
burn run wordfreq.bn --top 5 README.md
burn run life.bn
burn run markdown.bn --title Notes notes.md > notes.html
burn run notes_api.bn
burn build notes_api.bn && ./notes_api
```

The guides at https://burn.opengl.tech/guides build `todo.bn`, `releases.bn` and `notes_api.bn` step by step.

A Discord bot is in [discord.bn](https://github.com/S42yt/discord.bn), a Discord library written in Burn: see its
`examples/bot`.
