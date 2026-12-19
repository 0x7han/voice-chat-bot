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
- Node is not on PATH (no system install). A portable Node 26 lives in `.node/node-v26.15.1-win-x64/` (gitignored). Call it by full path: `<repo>\.node\node-v26.15.1-win-x64\node.exe`. The frontend still stays vanilla HTML/CSS/JS (no bundler); a bundler enters only with a written reason in the commit message.
- JS syntax check: `<repo>\.node\node-v26.15.1-win-x64\node.exe --check src\main.js` (exit 0 = parses; `main.js` is an ES module using `async`/`await`).
- MCP debug server (`@hypothesi/tauri-mcp-server`, pinned `0.13.3` in `.mcp-tauri/`, gitignored; 19 tools once mounted): drive the running app for screenshots, console logs, IPC capture. **Autostart**: `.mcp.json` at the repo root is loaded by omp at session start (`mcp.enableProjectConfig=true`; verified 2026-12-19 via `omp render-system` listing the `mcp-tauri` tools in a fresh session). Never ask the user to order a manual mount, and never mount manually in a fresh session — the tools are simply there. Manual mount is only a fallback for a session that was already running before `.mcp.json` existed (project MCP config is read at startup, not reloaded mid-session): `o2ctl mcp mount tauri --cwd <repo> --env "PATH=<repo>\.node\node-v26.15.1-win-x64;<repo>\.cargo\bin;C:\Windows\System32;C:\Windows" -- <repo>\.node\node-v26.15.1-win-x64\node.exe <repo>\.mcp-tauri\node_modules\@hypothesi\tauri-mcp-server\dist\index.js`. If the tools are missing in a fresh session, check that the paths in `.mcp.json` exist (`.node/...`, `.mcp-tauri/...`) before falling back.
- MCP bridge plugin in the app (`tauri-plugin-mcp-bridge`, debug builds only, bound to `127.0.0.1` starting at port 9223 — the plugin scans upward for a free port, so read the actual port from the app log and pass it to `driver_session`): verified live 2026-12-19 — `webview_execute_js`, console `read_logs`, native `webview_screenshot`, and `ipc.execute_command` all work. Prerequisite: `mcp-bridge:default` in `src-tauri/capabilities/default.json`. Without that permission every webview-JS tool times out after 2000 ms while Rust-side tools (`manage_window`, `ipc.get_backend_state`) keep working — that pattern means ACL, not focus or a dead webview.

## Workflow

1. Read the file you will change and its callers before changing anything.
2. Make the smallest change that satisfies the request. One commit = one intent.
3. Run the green gate: `cargo fmt`, `cargo clippy --all-targets -- -D warnings`, `cargo check` (manifest: `src-tauri/Cargo.toml`). Fix warnings in code you touched; never suppress them.
4. For UI/IPC changes, build (`cargo build`), launch the exe, and confirm no errors in the terminal; drive the running app through the MCP tools (execute_js, console logs, screenshot) as live proof. Changes not observable at runtime are proven by step 3 alone.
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
