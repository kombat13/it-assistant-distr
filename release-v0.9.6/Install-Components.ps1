param(
    [string]$BundleDir = $PSScriptRoot,
    [string]$InstallRoot = (Join-Path $env:LOCALAPPDATA 'IT-Assistant'),
    [string[]]$Components = @(),
    [switch]$VerifyOnly,
    [switch]$SkipBundleVerify
)
$ErrorActionPreference = 'Stop'
$manifestPath = Join-Path $BundleDir 'release-manifest.json'
if (-not (Test-Path -LiteralPath $manifestPath)) { throw "Не найден manifest: $manifestPath" }
function Assert-BundleHashes {
    $sums = Join-Path $BundleDir 'SHA256SUMS.txt'
    if (-not (Test-Path -LiteralPath $sums)) { throw "Не найден SHA256SUMS.txt" }
    $count = 0
    foreach ($line in Get-Content -LiteralPath $sums) {
        if ($line -match '^([0-9a-fA-F]{64})\s+\*?(.+)$') {
            $expected = $matches[1].ToLowerInvariant()
            $rel = $matches[2].Trim() -replace '/', '\'
            $path = Join-Path $BundleDir $rel
            if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Отсутствует файл комплекта: $rel" }
            $actual = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($actual -ne $expected) { throw "SHA256 не совпадает: $rel" }
            $count++
        }
    }
    Write-Host "Проверено файлов комплекта: $count"
}
if (-not $SkipBundleVerify) { Assert-BundleHashes }
if ($VerifyOnly) { Write-Host 'Целостность комплекта подтверждена.'; exit 0 }
$manifest = Get-Content -Raw -LiteralPath $manifestPath | ConvertFrom-Json
$approved = @($manifest.components | Where-Object { $_.id -ne 'app' -and $_.license_status -eq 'approved' })
if ($Components.Count -gt 0) {
    $approved = @($approved | Where-Object { $Components -contains $_.id })
    if ($approved.Count -eq 0) { throw 'Выбранные компоненты не найдены в manifest.' }
}
$manifestsDir = Join-Path $InstallRoot 'manifests'
New-Item -ItemType Directory -Force -Path $manifestsDir | Out-Null
$targetManifest = Join-Path $manifestsDir 'release.json'
if (-not (Test-Path -LiteralPath $targetManifest)) {
    Copy-Item -LiteralPath $manifestPath -Destination $targetManifest -Force
}
$shell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
foreach ($component in $approved) {
    $id = [string]$component.id
    $dir = Join-Path (Join-Path $BundleDir 'components') $id
    $script = Join-Path $dir 'Install-Component.ps1'
    if (-not (Test-Path -LiteralPath $script)) { throw "Не найден скрипт компонента: $script" }
    Write-Host "Установка компонента $id…"
    & $shell -NoProfile -ExecutionPolicy Bypass -File $script -PackageDir $dir -InstallRoot $InstallRoot
    if ($LASTEXITCODE -ne 0) { throw "Ошибка установки компонента $id" }
    Write-Host "Готово: $id"
}
Write-Host "Установка локального комплекта завершена. Каталог: $InstallRoot"
