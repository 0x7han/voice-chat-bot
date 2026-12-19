# Environment bersama untuk scripts/*.ps1.
# Toolchain Rust lokal repo (.cargo/.rustup) bila ada; selain itu PATH.
$root = Split-Path $PSScriptRoot -Parent

if (Test-Path (Join-Path $root '.cargo\bin\cargo.exe')) {
  $env:CARGO_HOME = Join-Path $root '.cargo'
  $env:RUSTUP_HOME = Join-Path $root '.rustup'
  $script:Cargo = Join-Path $root '.cargo\bin\cargo.exe'
  $env:PATH = "$(Join-Path $root '.cargo\bin');$env:PATH"
} else {
  $script:Cargo = 'cargo'
}

# target-dir absolut (mesin-spesifik) digenerate bila belum ada.
$cfgDir = Join-Path $root '.cargo'
$cfg = Join-Path $cfgDir 'config.toml'
if (-not (Test-Path $cfg)) {
  New-Item -ItemType Directory -Force $cfgDir | Out-Null
  $target = (Join-Path $root 'src-tauri\target') -replace '\\', '/'
  "[build]`ntarget-dir = `"$target`"`n" | Set-Content -Encoding ascii $cfg
}
