param(
    [string]$PackageDir = $PSScriptRoot,
    [string]$InstallRoot = (Join-Path $env:LOCALAPPDATA 'IT-Assistant'),
    [switch]$NoRegistry
)
$ErrorActionPreference = 'Stop'
$packagePath = Join-Path $PackageDir 'package.json'
if (-not (Test-Path -LiteralPath $packagePath)) { throw "Не найден package.json в $PackageDir" }
$pkg = Get-Content -Raw -LiteralPath $packagePath | ConvertFrom-Json
$id = [string]$pkg.component
$version = [string]$pkg.version
$targetRel = ([string]$pkg.target) -replace '/', '\'
$targetPath = Join-Path $InstallRoot $targetRel
$tempRoot = Join-Path $InstallRoot 'runtime\temp\manual-install'
New-Item -ItemType Directory -Force -Path $tempRoot | Out-Null
$runDir = Join-Path $tempRoot ($id + '-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $runDir | Out-Null
function Assert-Hash([string]$Path, [string]$Expected, [string]$Label) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw "Отсутствует файл: $Label" }
    $actual = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $Expected.ToLowerInvariant()) { throw "SHA256 не совпадает: $Label" }
}
function Verify-Files([string]$Root, [string]$PrefixRel, [bool]$SingleFile) {
    $result = @()
    foreach ($f in @($pkg.files)) {
        $rel = ([string]$f.path) -replace '/', '\'
        if ($SingleFile) { $full = $Root } else { $full = Join-Path $Root $rel }
        if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { throw "Отсутствует установленный файл: $($f.path)" }
        if ((Get-Item -LiteralPath $full).Length -ne [int64]$f.size) { throw "Размер не совпадает: $($f.path)" }
        Assert-Hash $full ([string]$f.sha256) ([string]$f.path)
        $fullRel = if ($SingleFile) { $PrefixRel } else { ($PrefixRel.TrimEnd('/') + '/' + ([string]$f.path)) }
        $result += @{ path = $fullRel; size = [int64]$f.size; sha256 = [string]$f.sha256 }
    }
    return $result
}
try {
    $sourceFile = $null
    $parts = @($pkg.parts | Where-Object { $_ -and $_.name })
    if ($parts.Count -gt 0) {
        $joined = Join-Path $runDir ($pkg.asset + '.joined.zip')
        $out = [IO.File]::Open($joined, [IO.FileMode]::Create, [IO.FileAccess]::Write, [IO.FileShare]::None)
        try {
            foreach ($part in $parts) {
                $partPath = Join-Path $PackageDir ([string]$part.name)
                Assert-Hash $partPath ([string]$part.sha256) ([string]$part.name)
                $in = [IO.File]::OpenRead($partPath)
                try { $in.CopyTo($out) } finally { $in.Dispose() }
            }
        } finally { $out.Dispose() }
        Assert-Hash $joined ([string]$pkg.sha256) ([string]$pkg.asset)
        $sourceFile = $joined
    } else {
        $sourceFile = Join-Path $PackageDir ([string]$pkg.asset)
        Assert-Hash $sourceFile ([string]$pkg.sha256) ([string]$pkg.asset)
    }
    $isZip = ([string]$pkg.asset).ToLowerInvariant().EndsWith('.zip')
    if ($isZip) {
        $extractDir = Join-Path $runDir 'extracted'
        Expand-Archive -LiteralPath $sourceFile -DestinationPath $extractDir -Force
        $installedFiles = Verify-Files $extractDir ($targetRel -replace '\\', '/') $false
        $parent = Split-Path -Parent $targetPath
        if ($parent) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
        $backup = $null
        if (Test-Path -LiteralPath $targetPath) {
            $backup = "$targetPath.old-manual"
            if (Test-Path -LiteralPath $backup) { Remove-Item -Recurse -Force -LiteralPath $backup }
            Move-Item -LiteralPath $targetPath -Destination $backup
        }
        try { Move-Item -LiteralPath $extractDir -Destination $targetPath }
        catch {
            if ($backup -and (Test-Path -LiteralPath $backup) -and -not (Test-Path -LiteralPath $targetPath)) {
                Move-Item -LiteralPath $backup -Destination $targetPath
            }
            throw
        }
        if ($backup -and (Test-Path -LiteralPath $backup)) { Remove-Item -Recurse -Force -LiteralPath $backup }
    } else {
        $targetIsFile = ([string]$pkg.target).ToLowerInvariant().EndsWith('.onnx') -or ([string]$pkg.target).ToLowerInvariant().EndsWith('.gguf') -or ([string]$pkg.target).ToLowerInvariant().EndsWith('.bin')
        if ($targetIsFile) { $dest = $targetPath } else {
            New-Item -ItemType Directory -Force -Path $targetPath | Out-Null
            $dest = Join-Path $targetPath ([string]$pkg.asset)
        }
        $destParent = Split-Path -Parent $dest
        if ($destParent) { New-Item -ItemType Directory -Force -Path $destParent | Out-Null }
        Copy-Item -LiteralPath $sourceFile -Destination $dest -Force
        $installedFiles = Verify-Files $dest (($targetRel -replace '\\', '/')) $true
    }
    if (-not $NoRegistry) {
        $registryPath = Join-Path $InstallRoot 'manifests\installed.json'
        $registryDir = Split-Path -Parent $registryPath
        New-Item -ItemType Directory -Force -Path $registryDir | Out-Null
        $components = [ordered]@{}
        if (Test-Path -LiteralPath $registryPath) {
            try {
                $existing = Get-Content -Raw -LiteralPath $registryPath | ConvertFrom-Json
                if ($existing.components) {
                    foreach ($prop in $existing.components.PSObject.Properties) { $components[$prop.Name] = $prop.Value }
                }
            } catch { }
        }
        $components[$id] = [ordered]@{
            version = $version
            release_tag = "component-$id-$version"
            license_status = 'approved'
            files = @()
            download_source = 'offline-manual'
            installed_files = @($installedFiles)
        }
        [ordered]@{ schema_version = 1; components = $components } | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $registryPath -Encoding UTF8
    }
    Write-Host "Установлен компонент $id версии $version в $targetPath"
} finally {
    if (Test-Path -LiteralPath $runDir) { Remove-Item -Recurse -Force -LiteralPath $runDir }
}
