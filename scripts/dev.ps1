# Dev loop: cargo tauri dev dengan toolchain lokal.
# Pakai: powershell -ExecutionPolicy Bypass -File scripts\dev.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'env.ps1')

& (Join-Path $root '.cargo\bin\cargo-tauri.exe') dev --manifest-path (Join-Path $root 'src-tauri\Cargo.toml')
exit $LASTEXITCODE
