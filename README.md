# voice-chat-bot

Tauri 2 desktop app. Frontend vanilla (`src/`, tanpa bundler). Rust backend di `src-tauri/`.

Status: scaffold Tauri dari template (`greet` = satu-satunya command, smoke test IPC). Fitur voice-chat belum ditulis.

## Menjalankan

Di mesin ini toolchain Rust lokal (`.cargo/`, `.rustup/`, gitignored); script menyetel environment-nya sendiri.

```powershell
# dev loop (cargo tauri dev)
powershell -ExecutionPolicy Bypass -File scripts\dev.ps1

# verifikasi: rustfmt --check, clippy -D warnings, cargo check, sintaks JS
powershell -ExecutionPolicy Bypass -File scripts\check.ps1
```

Di mesin lain: install Rust stable + Tauri CLI prerequisites (https://tauri.app/start/prerequisites/), lalu `cargo tauri dev` dari `src-tauri/`.

## Aturan kerja

[AGENTS.md](AGENTS.md) adalah satu-satunya sumber aturan untuk agent maupun manusia yang mengedit dengan agent. Istilah **hijau** dan **jadi** didefinisikan di sana.

Hook commit lokal (opsional tapi disarankan):

```sh
git config core.hooksPath .githooks
```
