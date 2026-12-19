# voice-chat-bot — agent rules

Tauri 2 app. Vanilla frontend in `src/` (no bundler, no Node). Rust backend in `src-tauri/`.
No voice-chat feature exists yet. `greet` is the only Tauri command — IPC smoke test only. Treat it as a tracer bullet: keep it until a real command replaces it, then delete it in the same commit.

Language rule: all agent-facing docs, code comments, commit messages, and identifiers in this repo are English. User-facing UI copy follows the product, not this rule.

Two terms used literally across the repo:

- **green** — `cargo fmt --check`, `cargo clippy -- -D warnings`, and `cargo check` all pass on `src-tauri`.
- **done** — behavior works end-to-end (UI, IPC, Rust). No stubs, no TODO placeholders, no mocks left behind.

## Environment facts an agent cannot guess

- The Rust toolchain lives inside this repo: `.cargo/` + `.rustup/` (gitignored). Before any cargo command, set `CARGO_HOME=<repo>\.cargo` and `RUSTUP_HOME=<repo>\.rustup`, then call `<repo>\.cargo\bin\cargo.exe`. Without those env vars, cargo fails with "no default toolchain configured".
- `.cargo/config.toml` pins `target-dir` to an absolute `G:/...` path and exists ignored. It is machine-specific: regenerate per machine, never commit it.
- Node is not installed on this machine. The frontend stays vanilla HTML/CSS/JS. A bundler or framework enters only with a written reason in the commit message.
- JS syntax has no automated check on this machine (no Node/Bun/Deno; Windows JScript is ES3 and cannot parse `async`/`await`/arrow functions). Verify JS changes by reading, and by running the app for UI/IPC changes.

## Workflow

1. Read the file you will change and its callers before changing anything.
2. Make the smallest change that satisfies the request. One commit = one intent.
3. Run the green gate: `cargo fmt`, `cargo clippy --all-targets -- -D warnings`, `cargo check` (manifest: `src-tauri/Cargo.toml`). Fix warnings in code you touched; never suppress them.
4. For UI/IPC changes, run `cargo tauri dev` and confirm no errors in the webview console or terminal. Changes not observable at runtime are proven by step 3 alone.
5. The final report names what was verified and with which command. Any claim without evidence is reported as unverified.

## Accepted change shape

- A new Tauri command always lands as three parts in one commit: handler in `src-tauri/src/lib.rs`, explicit permission in `src-tauri/capabilities/default.json`, caller in the frontend. All three present, or none.
- A new dependency is used in the same commit that adds it. Pin versions as tight as the API needs (`"2"` for Tauri, minor versions for small crates).
- Code your change kills dies in the same commit: handlers without callers, CSS without elements, assets without references, empty files.
- Comments state *why*, never *what*. No comment accompanies a line that already explains itself.
- `expect`/`panic!` only for startup invariants without which the app cannot run. Every other error surfaces to the UI as a user-readable status.
- Capability permissions stay as small as the command needs. Existing `core:default` / `opener:default` are a ceiling, not a starting point for additions.
- When torn between an existing pattern and a new one, the existing pattern wins. A second pattern is born only when the first is demonstrably insufficient, with the reason in the commit message.

## Done means

- Green gate passes; for UI/IPC changes `cargo tauri dev` runs clean.
- `git status` is clean after commit — proof that no `.cargo/`, `.rustup/`, `.tmp/`, or `target/` paths entered the repository.
- Committed and pushed when the user asked for a commit; otherwise left as a clean working tree diff against HEAD.
