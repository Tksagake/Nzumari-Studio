$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
Set-Location $repoRoot

if (-not (Get-Command cmake -ErrorAction SilentlyContinue)) {
    throw "CMake is not available on PATH. Open the configured Nzumari/MuseScore developer shell first."
}

# Match the repository's Windows CI build invocation.
Set-Content -Path "build_overrides.cmake" -Value "set(CPUS 2)"
cmake -P build.cmake install -DCMAKE_BUILD_TYPE=Release -DMUSE_APP_BUILD_MODE=release -DMUE_RUN_WINDEPLOYQT=ON
if ($LASTEXITCODE -ne 0) { throw "Nzumari Studio build/install failed. Send me the first compiler error." }

$installRoot = Join-Path $repoRoot "builds"
if (Test-Path $installRoot) {
    $candidates = Get-ChildItem -Path $installRoot -Recurse -File -Filter "*.exe" |
        Where-Object { $_.Name -match "nzumari|musescore" } |
        Sort-Object LastWriteTime -Descending
    if ($candidates) {
        Write-Host "Build succeeded. Candidate Studio executable:"
        $candidates | Select-Object -First 5 -ExpandProperty FullName
    } else {
        Write-Warning "Build completed, but no obvious Studio executable was found under builds."
    }
}
