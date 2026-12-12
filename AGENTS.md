# Notes for coding agents

This repo is a Claude Code plugin marketplace hosting one plugin, `haskell-lsp`,
which wires `haskell-language-server` (HLS) into Claude Code's built-in LSP tool.

## Repo layout

- `.claude-plugin/marketplace.json` — marketplace manifest (this repo IS the marketplace)
- `plugins/haskell-lsp/.claude-plugin/plugin.json` — plugin manifest
- `plugins/haskell-lsp/.lsp.json` — the actual LSP server registration (the whole point of the repo)
- `plugins/haskell-lsp/hooks/` — SessionStart hook that, in Haskell projects only,
  injects a calibration note about HLS behavior (warmup, lazy indexing, when to
  fall back to grep) via `hookSpecificOutput.additionalContext`. Hooking the LSP
  tool per-call is not supported by Claude Code, which is why this is a
  session-start note instead.

There is no build step and no test suite; correctness means "the JSON is valid
and Claude Code can start HLS with it".

## Using the plugin from a session (what to expect)

- The LSP tool supports: goToDefinition, findReferences, hover, documentSymbol,
  workspaceSymbol, goToImplementation, call hierarchies. It is read-only — code
  actions, formatting, and renames are NOT exposed.
- **Warmup**: HLS loads the project cradle on first contact. Expect ~60s on a
  small project, minutes on large components. Calls made before it's ready fail
  with `server is starting` — wait and retry rather than concluding the plugin
  is broken.
- `No LSP server available for file type: .hs` means the plugin is not loaded
  in this session (it must be installed, or passed via
  `--plugin-dir .../plugins/haskell-lsp` at launch). It cannot be loaded
  mid-session.
- **Tell the user when the tooling fails.** If LSP for Haskell is unavailable
  or broken — plugin not loaded, server fails to start, binary not on PATH
  (often: session launched outside the Nix dev shell) — say so in one line and
  name the symptom before falling back to grep/reading files. The user
  installed this plugin deliberately; silently degrading hides a fixable setup
  problem. Transient warmup errors ("server is starting") are not failures and
  don't need reporting.
- findReferences only covers components HLS has already loaded; a missing
  reference in another package/executable may just mean that component hasn't
  been opened yet. Open a file from it first.
- The target project must have a working cradle. Quick check from the project
  root: `timeout 180 haskell-language-server-wrapper typecheck <small module>`.
  Multi-package stack workspaces generally need an explicit `hie.yaml`;
  packages hidden behind an alternate stack config need `STACK_YAML=...` in the
  session's environment at launch.

## Editing this repo

- Keep `plugin.json` version in sync with anything user-visible you change.
- `.lsp.json` schema: top-level key is the server name; `command` must be a
  binary on PATH at session start; `extensionToLanguage` maps file extensions
  to LSP language IDs (`haskell` is the correct ID for .hs/.lhs).
- Don't add a wrapper script around the binary unless unavoidable — users'
  PATH setups differ (ghcup, nix, stack-installed), and
  `haskell-language-server-wrapper` already dispatches to the right HLS/GHC.
