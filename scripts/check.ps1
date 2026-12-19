# Satu gerbang verifikasi. Hijau = semua langkah di bawah lulus.
# Pakai: powershell -ExecutionPolicy Bypass -File scripts\check.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'env.ps1')

function Step([string]$name, [scriptblock]$body) {
  Write-Host "`n== $name ==" -ForegroundColor Cyan
  & $body
  if ($LASTEXITCODE -ne 0) { throw "Langkah gagal: $name (exit $LASTEXITCODE)" }
}

Step 'rustfmt (check)' {
  & $Cargo fmt --manifest-path (Join-Path $root 'src-tauri\Cargo.toml') -- --check
}

Step 'clippy (warnings as errors)' {
  & $Cargo clippy --manifest-path (Join-Path $root 'src-tauri\Cargo.toml') --all-targets -- -D warnings
}

Step 'cargo check' {
  & $Cargo check --manifest-path (Join-Path $root 'src-tauri\Cargo.toml')
}

Step 'sanity JS (main.js)' {
  # LIMIT: ini BUKAN parse-check. Mesin ini tidak punya Node/Bun/Deno, dan
  # JScript bawaan Windows (ES3) tidak bisa mem-parse async/await/arrow.
  # Langkah ini hanya menangkap file hilang/kosong dan kurung tidak seimbang.
  # Parse-check sungguhan baru bisa ditambah bila runtime JS terinstall.
  $js = Join-Path $root 'src\main.js'
  if (-not (Test-Path $js)) { throw "src\main.js hilang" }
  $src = Get-Content $js -Raw
  if ([string]::IsNullOrWhiteSpace($src)) { throw "src\main.js kosong" }
  foreach ($pair in @(@('(', ')'), @('{', '}'), @('[', ']'))) {
    $open = ([regex]::Matches($src, [regex]::Escape($pair[0]))).Count
    $close = ([regex]::Matches($src, [regex]::Escape($pair[1]))).Count
    if ($open -ne $close) { throw "Kurung tidak seimbang: $($pair[0]) x$open vs $($pair[1]) x$close" }
  }
}

Write-Host "`nHIJAU - semua langkah lulus." -ForegroundColor Green
