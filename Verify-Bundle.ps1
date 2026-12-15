param(
    [string]$BundleDir = $PSScriptRoot
)
$ErrorActionPreference = 'Stop'
$sums = Join-Path $BundleDir 'SHA256SUMS.txt'
if (-not (Test-Path -LiteralPath $sums)) { throw "Не найден $sums" }
$count = 0
foreach ($line in Get-Content -LiteralPath $sums) {
    if ($line -match '^([0-9a-fA-F]{64})\s+\*?(.+)$') {
        $expected = $matches[1].ToLowerInvariant()
        $rel = $matches[2].Trim() -replace '/', '\'
        $path = Join-Path $BundleDir $rel
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Отсутствует файл: $rel" }
        $actual = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actual -ne $expected) { throw "SHA256 не совпадает: $rel" }
        $count++
    }
}
Write-Host "Проверено файлов: $count. Целостность комплекта подтверждена."
