<#
  Builds PrismShare-Setup-<version>.exe with Inno Setup 6.

  Usage (from the repository folder):
    powershell -ExecutionPolicy Bypass -File installer\build.ps1              # newest PrismShare-x.y.z.exe here
    powershell -ExecutionPolicy Bypass -File installer\build.ps1 -Version 1.0.1

  Input:   PrismShare-<version>.exe in the repository folder (from PrismShare-Code\release)
  Output:  PrismShare-Setup-<version>.exe and PrismShare-Setup-<version>.exe.sha256
           installer\build\PrismShare-Updater.exe (packed into the setup; not committed)
#>
param(
  [string]$Version,
  [string]$Iscc
)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here

# ---- Inno Setup compiler ----------------------------------------------------------------
if (-not $Iscc) {
  $candidates = @(
    "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
    "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
    "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
  )
  $Iscc = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $Iscc -or -not (Test-Path $Iscc)) {
  throw 'Inno Setup 6 (ISCC.exe) was not found. Install it from https://jrsoftware.org/isdl.php or pass -Iscc <path>.'
}

# ---- which version ----------------------------------------------------------------------
if (-not $Version) {
  $found = Get-ChildItem -Path $repo -Filter 'PrismShare-*.exe' |
    Where-Object { $_.Name -match '^PrismShare-(\d+(\.\d+){0,3})\.exe$' } |
    ForEach-Object { [pscustomobject]@{ Version = [version]($Matches[1] + ('.0' * (3 - ($Matches[1].Split('.').Count - 1)))); Text = $Matches[1] } } |
    Sort-Object Version -Descending | Select-Object -First 1
  if (-not $found) { throw "No PrismShare-<version>.exe found in $repo. Copy it from PrismShare-Code\release first." }
  $Version = $found.Text
}
$exe = Join-Path $repo "PrismShare-$Version.exe"
if (-not (Test-Path $exe)) { throw "$exe not found." }

# the exe must match its published checksum, if there is one
$shaFile = "$exe.sha256"
if (Test-Path $shaFile) {
  $expected = ((Get-Content $shaFile -Raw).Trim() -split '\s+')[0]
  $actual = (Get-FileHash $exe -Algorithm SHA256).Hash
  if ($expected -ne $actual) { throw "SHA-256 of $exe ($actual) does not match $shaFile ($expected)." }
  Write-Host "Checksum OK  $actual"
}

Write-Host "Building PrismShare $Version setup with $Iscc"

# ---- 1. updater, 2. setup ---------------------------------------------------------------
& $Iscc /Q "/DAppVersion=$Version" (Join-Path $here 'Updater.iss')
if ($LASTEXITCODE -ne 0) { throw "Updater.iss failed (exit code $LASTEXITCODE)." }
& $Iscc /Q "/DAppVersion=$Version" (Join-Path $here 'PrismShare.iss')
if ($LASTEXITCODE -ne 0) { throw "PrismShare.iss failed (exit code $LASTEXITCODE)." }

$setup = Join-Path $repo "PrismShare-Setup-$Version.exe"
$hash = (Get-FileHash $setup -Algorithm SHA256).Hash
# LF line ending, same format as PrismShare-<version>.exe.sha256: "<HASH>  <file name>"
[IO.File]::WriteAllText("$setup.sha256", "$hash  PrismShare-Setup-$Version.exe`n")

$mb = [math]::Round((Get-Item $setup).Length / 1MB, 1)
Write-Host ''
Write-Host "OK  $setup  ($mb MB)"
Write-Host "    SHA-256 $hash"
