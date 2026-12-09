# claude-haskell-lsp

Haskell code intelligence for [Claude Code](https://code.claude.com), via
[haskell-language-server](https://github.com/haskell/haskell-language-server).

Claude Code ships official LSP plugins for Rust, Go, Python, TypeScript and
friends, but not for Haskell. This repo fills the gap: it's a tiny plugin that
tells Claude Code to run `haskell-language-server-wrapper --lsp` for `.hs` and
`.lhs` files. With it installed, Claude can jump to definitions, find
references, read types on hover, search workspace symbols, and see HLS
diagnostics after every edit — instead of grepping and rebuilding to answer
questions your language server already knows.

## Prerequisites

- `haskell-language-server-wrapper` on your `PATH` (the usual route is
  [ghcup](https://www.haskell.org/ghcup/): `ghcup install hls`), with a GHC
  version matching what your project builds with.
- A project HLS can load: a stack or cabal project. Multi-package setups
  usually want an explicit `hie.yaml`; single-package projects often work
  without one. If `haskell-language-server-wrapper typecheck <some module>`
  works from your project root, this plugin will too.

## Install

From the marketplace (once, applies everywhere):

```
/plugin marketplace add <github-owner>/claude-haskell-lsp
/plugin install haskell-lsp@claude-haskell-lsp
```

Or try it without installing, from a clone:

```
claude --plugin-dir path/to/claude-haskell-lsp/plugins/haskell-lsp
```

Then open Claude Code in a Haskell project and ask it something that needs
code intelligence ("where is X defined / who calls X / what's the type of
this"). It uses the LSP tool on its own; there is nothing to invoke manually.

## Good to know

- **Startup takes a while.** HLS loads your project through the cradle on
  first use — around a minute for a small project, several minutes for a big
  component. Until then LSP calls fail with "server is starting"; they succeed
  once it's warm.
- **Cross-component results are partial until loaded.** HLS indexes components
  as files from them are opened, so "find references" may miss call sites in a
  component it hasn't loaded yet.
- **Stack projects with alternate configs**: if your package set lives in a
  non-default `stack.yaml`, launch with `STACK_YAML=stack.yaml.foo claude` so
  the cradle resolves the right components.

## How it works

The entire plugin is one file, `plugins/haskell-lsp/.lsp.json`:

```json
{
  "haskell-language-server": {
    "command": "haskell-language-server-wrapper",
    "args": ["--lsp"],
    "extensionToLanguage": { ".hs": "haskell", ".lhs": "haskell" }
  }
}
```

Claude Code starts that server for Haskell files and exposes the standard LSP
requests to the model as a read-only tool. The wrapper binary picks the
HLS build matching your project's GHC, and hie-bios figures out the cradle
(stack or cabal) — the same machinery your editor uses.

If you work alongside coding agents, `AGENTS.md` documents the behaviors they
should know about (warmup, cradle requirements, retry advice).

## License

MIT
