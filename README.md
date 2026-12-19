# voice-chat-bot

Tauri 2 desktop app. Vanilla frontend (`src/`, no bundler). Rust backend in `src-tauri/`.

Status: scaffold from the Tauri template (`greet` is the only command, an IPC smoke test). The voice-chat feature is not written yet.

## Running

Install the Rust stable toolchain and the Tauri prerequisites for your OS (https://tauri.app/start/prerequisites/), then:

```sh
cargo tauri dev   # from src-tauri/
```

On the development machine this repo was created on, the toolchain lives locally in `.cargo/` / `.rustup/` and the launch env vars are documented in [AGENTS.md](AGENTS.md).

## Agent rules

[AGENTS.md](AGENTS.md) is the single source of agent rules (environment, workflow, definition of done). [CLAUDE.md](CLAUDE.md) points Claude Code at it.
