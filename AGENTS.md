# voice-chat-bot — aturan kerja agent

Tauri 2. Frontend vanilla di `src/` (tanpa bundler, tanpa Node). Rust di `src-tauri/`.
Fitur voice-chat **belum ada**: `greet` satu-satunya Tauri command, fungsinya smoke test jalur IPC frontend↔Rust. Perlakukan sebagai tracer bullet — pertahankan sampai ada command nyata, lalu hapus.

Dua kata kunci dipakai harfiah di seluruh repo:

- **hijau** — `scripts/check.ps1` keluar dengan kode 0.
- **jadi** — perilaku benar-benar jalan end-to-end (UI, IPC, Rust), bukan stub, bukan TODO, bukan mock.

## Environment

- Toolchain Rust tinggal di repo: `.cargo/` + `.rustup/` (gitignored). Selalu lewat `scripts/*.ps1` — script itu menyetel `CARGO_HOME`/`RUSTUP_HOME` lokal lalu memakai `cargo.exe` dari sana. Di mesin lain tanpa folder itu, script jatuh ke `cargo` di PATH.
- `.cargo/config.toml` mematok `target-dir` ke path absolut drive G:. File itu mesin-spesifik dan gitignored; hasilkan ulang per mesin, jangan commit.
- Node tidak terinstall di mesin ini. Frontend tetap vanilla HTML/CSS/JS; bundler atau framework hanya masuk bila ada alasan tertulis di pesan commit.

## Alur kerja

1. Baca file yang akan diubah dan pemanggilnya sebelum mengubah apa pun.
2. Ubah sekecil mungkin yang menyelesaikan permintaan. Satu commit = satu maksud.
3. Jalankan `scripts/check.ps1` sampai **hijau**.
4. Perubahan UI/IPC: jalankan `scripts/dev.ps1` dan pastikan tidak ada error di konsol webview maupun terminal. Perubahan yang tak teramati runtime cukup dibuktikan langkah 3.
5. Laporan akhir menyebut apa yang diverifikasi dengan perintah apa. Klaim tanpa bukti ditulis sebagai belum terverifikasi.

## Bentuk perubahan yang diterima

- Command Tauri baru selalu tiga bagian dalam satu commit: handler di `src-tauri/src/lib.rs`, izin eksplisit di `src-tauri/capabilities/default.json`, pemanggil di frontend. Ketiganya hadir, atau ketiganya tidak.
- Dependency baru terpakai di commit yang sama dengan penambahannya. Versi dipin seketat yang dibutuhkan (`"2"` untuk Tauri, versi minor untuk crate kecil).
- Kode yang mati karena perubahanmu ikut terhapus di commit yang sama: handler tanpa pemanggil, CSS tanpa elemen, aset tanpa referensi, file tanpa isi.
- Komentar menulis *kenapa*, bukan *apa*. Baris kode yang sudah menjelaskan dirinya tidak dapat komentar pendamping.
- `expect`/`panic!` hanya untuk invariant startup yang membuat app mustahil jalan tanpa itu. Error lain naik ke UI lewat status yang terbaca pengguna.
- Permission capability sekecil yang dipakai command itu. `core:default` dan `opener:default` yang sudah ada adalah plafon, bukan titik awal untuk tambahan baru.
- Bila ragu antara pola existing dan pola baru, pola existing menang. Pola kedua lahir hanya ketika pola pertama terbukti tidak cukup, dengan alasan di pesan commit.

## Selesai artinya

- `scripts/check.ps1` hijau, dan untuk perubahan UI/IPC `scripts/dev.ps1` bersih.
- Tidak ada file `.cargo/`, `.rustup/`, `.tmp/`, atau `target/` yang ikut ter-commit (`git status` bersih setelah commit adalah bukti terakhir).
