#!/bin/sh
# SessionStart hook: in Haskell projects, give Claude a short calibration note
# about the HLS-backed LSP tool so it knows when to trust it and when to fall
# back to grep/reading files. Emits nothing in non-Haskell projects.

is_haskell_project() {
  [ -f stack.yaml ] || [ -f cabal.project ] || [ -f hie.yaml ] || \
    [ -f package.yaml ] || ls ./*.cabal >/dev/null 2>&1
}

if is_haskell_project; then
  cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"haskell-lsp plugin: HLS code intelligence is active for .hs/.lhs files. Prefer the LSP tool over grep for definitions, references, and types - on single-package projects it is normally accurate and fast once warm. Known behaviors, mostly relevant on large or multi-package codebases: (1) the first query after session start can fail with 'server is starting' while HLS loads the project (roughly a minute on small projects, several on large components) - wait and retry a couple of times, do not conclude it is broken; (2) HLS indexes components lazily, so findReferences/workspaceSymbol can miss matches in packages whose files have not been opened yet; (3) results can briefly lag edits made moments ago. If LSP output looks inconsistent with the code you are reading, or the server errors persist past warmup, switch to your usual tools (grep, reading files, building) for that question instead of retrying LSP repeatedly - but when you do, tell the user in one line that Haskell code intelligence is failing and the symptom (e.g. server failed to start, haskell-language-server-wrapper not found - commonly the session was launched outside the Nix dev shell or HLS is not on PATH). They installed this plugin on purpose; a silent fallback hides a fixable setup problem."}}
EOF
fi
exit 0
