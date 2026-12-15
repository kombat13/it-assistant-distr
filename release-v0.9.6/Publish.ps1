param(
    [string]$Repo = 'kombat13/it-assistant-distr',
    [string]$ComponentsTag = 'components-v0.9.6',
    [string]$AppTag = 'v0.9.6',
    [string]$LegacyTag = 'components-v0.9.5',
    [string]$LegacyRoot = '',
    [switch]$DryRun,
    [switch]$VerifyOnly,
    [switch]$DownloadVerify
)
$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
if ([string]::IsNullOrEmpty($LegacyRoot)) {
    $LegacyRoot = Split-Path -Parent (Split-Path -Parent $Root)
    if (-not (Test-Path -LiteralPath (Join-Path $LegacyRoot 'components'))) {
        $LegacyRoot = Split-Path -Parent $Root
    }
}
$Tmp = Join-Path $Root '.publish-tmp'
$MaxPart = 1500 * 1024 * 1024
if (-not (Test-Path -LiteralPath $Tmp)) { New-Item -ItemType Directory -Force -Path $Tmp | Out-Null }

function Get-Sha256([string]$Path) {
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}
function Assert-File([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw "Не найден файл: $Path" }
}
function Read-JsonFile([string]$Path) {
    Assert-File $Path
    return (Get-Content -Raw -LiteralPath $Path | ConvertFrom-Json)
}
function Test-LocalChecksums {
    $sums = Join-Path $Root 'SHA256SUMS.txt'
    Assert-File $sums
    $count = 0
    foreach ($line in Get-Content -LiteralPath $sums) {
        if ($line -match '^([0-9a-fA-F]{64})\s+\*?(.+)$') {
            $expected = $matches[1].ToLowerInvariant()
            $rel = $matches[2].Trim() -replace '/', '\'
            $path = Join-Path $Root $rel
            Assert-File $path
            $actual = Get-Sha256 $path
            if ($actual -ne $expected) { throw "SHA-256 не совпадает: $rel" }
            $count++
        }
    }
    Write-Host "Локальные SHA-256 проверены: $count файлов"
}
function Add-Asset($List, [string]$Name, [string]$Path, [string]$Release) {
    Assert-File $Path
    $size = (Get-Item -LiteralPath $Path).Length
    $List.Add([pscustomobject]@{ Name = $Name; Path = $Path; Size = [int64]$size; Sha256 = (Get-Sha256 $Path); Release = $Release }) | Out-Null
}
function Add-ExtraAsset($List, [string]$Relative, [string]$Name, [string]$Release) {
    $path = Join-Path $Root $Relative
    if ([string]::IsNullOrEmpty($Name)) { $Name = Split-Path -Leaf $path }
    Add-Asset $List $Name $path $Release
}
function Get-ComponentMetaDir([string]$Id, [string]$ReleaseTag) {
    if ($ReleaseTag -eq $ComponentsTag) {
        return (Join-Path $Root "components\$Id")
    }
    return (Join-Path $LegacyRoot "components\$Id")
}
function Build-ManualInstallZip($Manifest) {
    $stage = Join-Path $Tmp 'manual-stage'
    $zip = Join-Path $Tmp 'it-assistant-manual-install.zip'
    if (Test-Path -LiteralPath $stage) { Remove-Item -Recurse -Force -LiteralPath $stage }
    if (Test-Path -LiteralPath $zip) { Remove-Item -Force -LiteralPath $zip }
    New-Item -ItemType Directory -Force -Path $stage | Out-Null
    foreach ($name in @('manifest.json','release-manifest.json','SHA256SUMS.txt','LICENSE','NOTICE','README.md','INSTALL.md','Install-Components.ps1','Install-ComponentPackage.ps1','Verify-Bundle.ps1')) {
        $source = Join-Path $Root $name
        if (Test-Path -LiteralPath $source) { Copy-Item -LiteralPath $source -Destination (Join-Path $stage $name) -Force }
    }
    $licenses = Join-Path $Root 'licenses'
    if (Test-Path -LiteralPath $licenses) {
        New-Item -ItemType Directory -Force -Path (Join-Path $stage 'licenses') | Out-Null
        Get-ChildItem -LiteralPath $licenses -File | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $stage 'licenses') -Force }
    }
    foreach ($component in @($Manifest.components | Where-Object { $_.id -ne 'app' })) {
        $id = [string]$component.id
        $srcDir = Get-ComponentMetaDir $id ([string]$component.release_tag)
        $dstDir = Join-Path $stage "components\$id"
        New-Item -ItemType Directory -Force -Path $dstDir | Out-Null
        foreach ($name in @('package.json','INSTALL.txt','Install-Component.ps1','Combine-And-Install.ps1')) {
            $source = Join-Path $srcDir $name
            if (Test-Path -LiteralPath $source) { Copy-Item -LiteralPath $source -Destination (Join-Path $dstDir $name) -Force }
        }
    }
    Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zip -CompressionLevel Optimal -Force
    return $zip
}
function Get-LocalAssets {
    $components = New-Object System.Collections.ArrayList
    $app = New-Object System.Collections.ArrayList
    $manifest = Read-JsonFile (Join-Path $Root 'manifest.json')
    if ([string]$manifest.app_version -ne '0.9.6') { throw "manifest.json: ожидается app_version 0.9.6" }
    $items = @($manifest.components | Where-Object { $_.id -ne 'app' })
    if ($items.Count -ne 8) { throw "В manifest.json ожидается 8 компонентов, найдено $($items.Count)" }
    $newComponents = 0
    foreach ($component in $items) {
        $id = [string]$component.id
        if ([string]$component.license_status -ne 'approved') { throw "Компонент $id не разрешён к публикации" }
        $tag = [string]$component.release_tag
        foreach ($entry in @($component.sources.github)) {
            $url = [string]$entry.url
            if ($url -notlike "https://github.com/$Repo/releases/download/$tag/*") {
                throw "URL $id не указывает на $Repo/$tag : $url"
            }
        }
        if ($tag -eq $LegacyTag) {
            Write-Host "Пропуск неизменившегося компонента $id ($LegacyTag): повторная загрузка не выполняется"
            continue
        }
        if ($tag -ne $ComponentsTag) { throw "Компонент ${id}: неожиданный release_tag $tag" }
        $newComponents++
        $pkgDir = Join-Path $Root "components\$id"
        $pkg = Read-JsonFile (Join-Path $pkgDir 'package.json')
        if ([string]$pkg.component -ne $id) { throw "package.json компонента $id повреждён" }
        if ([string]$pkg.version -ne [string]$component.version) { throw "Версия $id не совпадает с manifest.json" }
        $parts = @($pkg.parts | Where-Object { $_ -and $_.name })
        $names = @()
        if ($parts.Count -gt 0) { $names = @($parts | ForEach-Object { [string]$_.name }) } else { $names = @([string]$pkg.asset) }
        $manifestNames = @()
        foreach ($entry in @($component.sources.github)) {
            if ($entry.parts) { foreach ($part in @($entry.parts)) { $manifestNames += [string]$part.name } }
            else { $manifestNames += [string]$entry.name }
        }
        foreach ($name in $names) {
            $path = Join-Path $pkgDir $name
            Assert-File $path
            $size = (Get-Item -LiteralPath $path).Length
            if ($size -gt $MaxPart) { throw "Файл $name превышает 1500 МиБ" }
            $expected = $null
            foreach ($part in $parts) { if ([string]$part.name -eq $name) { $expected = [string]$part.sha256; if ([int64]$part.size -ne $size) { throw "Размер части $name не совпадает с package.json" } } }
            if ($null -eq $expected -and $names.Count -eq 1) { $expected = [string]$pkg.sha256; if ([int64]$pkg.download_size -ne $size) { throw "Размер $name не совпадает с package.json" } }
            if ([string]::IsNullOrEmpty($expected)) { throw "Нет SHA-256 для $name" }
            $actual = Get-Sha256 $path
            if ($actual -ne $expected.ToLowerInvariant()) { throw "SHA-256 $name не совпадает с package.json" }
            if ($manifestNames -notcontains $name) { throw "Asset $name отсутствует в sources.github манифеста" }
            Add-Asset $components $name $path $ComponentsTag
        }
    }
    if ($newComponents -eq 0) { throw "Нет новых компонентов для $ComponentsTag" }
    foreach ($name in @('manifest.json','release-manifest.json','SHA256SUMS.txt','LICENSE','NOTICE','README.md','INSTALL.md','Install-Components.ps1','Install-ComponentPackage.ps1','Verify-Bundle.ps1')) {
        Add-ExtraAsset $components $name '' $ComponentsTag
    }
    $licenses = Join-Path $Root 'licenses'
    if (-not (Test-Path -LiteralPath $licenses -PathType Container)) { throw "Не найден каталог лицензий: $licenses" }
    Get-ChildItem -LiteralPath $licenses -File | Sort-Object Name | ForEach-Object {
        Add-ExtraAsset $components ("licenses\" + $_.Name) $_.Name $ComponentsTag
    }
    $manualZip = Build-ManualInstallZip $manifest
    Add-Asset $components 'it-assistant-manual-install.zip' $manualZip $ComponentsTag
    Add-ExtraAsset $app 'IT-Assistant-Setup.exe' '' $AppTag
    Add-ExtraAsset $app 'SHA256SUMS.txt' '' $AppTag
    $seen = @{}
    foreach ($asset in $components) {
        if ($seen.ContainsKey($asset.Name)) { throw "Дублирующееся имя asset: $($asset.Name)" }
        $seen[$asset.Name] = $true
    }
    return @{ Components = $components; App = $app }
}
function Ensure-Release([string]$Tag, [string]$Title, [string]$NotesFile, $Assets) {
    $oldPref = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $view = & gh release view $Tag --repo $Repo --json assets,isPrerelease,url 2>$null
    $viewCode = $LASTEXITCODE
    $ErrorActionPreference = $oldPref
    if ($viewCode -ne 0) {
        Write-Host "Создание prerelease $Tag в $Repo…"
        & gh release create $Tag --repo $Repo --prerelease --title $Title --notes-file $NotesFile
        if ($LASTEXITCODE -ne 0) { throw "Не удалось создать релиз $Tag" }
        $view = & gh release view $Tag --repo $Repo --json assets,isPrerelease,url
        if ($LASTEXITCODE -ne 0) { throw "Не удалось прочитать релиз $Tag" }
    }
    $rel = $view | ConvertFrom-Json
    if (-not $rel.isPrerelease) { throw "Релиз $Tag существует, но не является prerelease; перезапись не выполняется" }
    $existing = @{}
    foreach ($item in @($rel.assets)) { $existing[[string]$item.name] = $item }
    $toUpload = @()
    foreach ($asset in $Assets) {
        if ($existing.ContainsKey($asset.Name)) {
            $remote = $existing[$asset.Name]
            if ([int64]$remote.size -ne [int64]$asset.Size) { throw "Существующий asset $($asset.Name) имеет другой размер; перезапись запрещена" }
            Write-Host "Уже существует: $($asset.Name)"
        } else { $toUpload += $asset }
    }
    $batchSize = 3
    for ($i = 0; $i -lt $toUpload.Count; $i += $batchSize) {
        $batch = @()
        $end = [Math]::Min($i + $batchSize, $toUpload.Count)
        for ($j = $i; $j -lt $end; $j++) { $batch += $toUpload[$j].Path }
        Write-Host "Загрузка $($i + 1)-$end из $($toUpload.Count) в $Tag…"
        & gh release upload $Tag @batch --repo $Repo
        if ($LASTEXITCODE -ne 0) { throw "Ошибка загрузки assets в $Tag" }
    }
}
function Verify-PublicRelease([string]$Tag, $Assets) {
    $view = & gh release view $Tag --repo $Repo --json assets,isPrerelease,url
    if ($LASTEXITCODE -ne 0) { throw "Релиз $Tag не найден" }
    $rel = $view | ConvertFrom-Json
    if (-not $rel.isPrerelease) { throw "Релиз $Tag не является prerelease" }
    $remote = @{}
    foreach ($asset in @($rel.assets)) { $remote[[string]$asset.name] = $asset }
    foreach ($asset in $Assets) {
        if (-not $remote.ContainsKey($asset.Name)) { throw "В релизе $Tag отсутствует asset $($asset.Name)" }
        $item = $remote[$asset.Name]
        if ([int64]$item.size -ne [int64]$asset.Size) { throw "Размер $($asset.Name) не совпадает: $($item.size) != $($asset.Size)" }
        $url = "https://github.com/$Repo/releases/download/$Tag/$($asset.Name)"
        $probe = & curl.exe -sS -L -I -o NUL -w "%{http_code}" --max-time 60 $url
        if ($LASTEXITCODE -ne 0) { throw "Прямая ссылка недоступна: $($asset.Name)" }
        $code = [int]([string]$probe).Trim()
        if ($code -ne 200) { throw "HTTP $code при проверке прямой ссылки: $($asset.Name)" }
        if ($DownloadVerify) {
            $out = Join-Path $Tmp ("verify-" + $asset.Name)
            if (Test-Path -LiteralPath $out) { Remove-Item -Force -LiteralPath $out }
            & curl.exe -sS -L --fail --max-time 900 -o $out $url
            if ($LASTEXITCODE -ne 0) { throw "Не удалось скачать без авторизации: $($asset.Name)" }
            if ((Get-Sha256 $out) -ne $asset.Sha256) { throw "SHA-256 загруженного asset не совпадает: $($asset.Name)" }
            Remove-Item -Force -LiteralPath $out
        }
        Write-Host "OK $Tag $($asset.Name) $($asset.Size) Б sha256=$($asset.Sha256.Substring(0,12))…"
    }
    Write-Host "Публичная проверка $Tag пройдена: $($Assets.Count) assets, $($rel.url)"
}
function Ensure-Gh {
    $oldPref = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $null = & gh --version 2>$null
    $versionCode = $LASTEXITCODE
    & gh auth status *> $null
    $authCode = $LASTEXITCODE
    $ErrorActionPreference = $oldPref
    if ($versionCode -ne 0) { throw 'GitHub CLI (gh) не установлен.' }
    if ($authCode -ne 0) { throw 'GitHub CLI не авторизован. Выполните: gh auth login' }
}

Test-LocalChecksums
$assets = Get-LocalAssets
$componentAssets = @($assets.Components)
$appAssets = @($assets.App)
Write-Host "Новые компоненты: $($componentAssets.Count) assets, $(($componentAssets | Measure-Object Size -Sum).Sum) байт"
Write-Host "Установщик: $($appAssets.Count) assets, $(($appAssets | Measure-Object Size -Sum).Sum) байт"
if ($DryRun) {
    foreach ($asset in $componentAssets) { Write-Host "DRY components $($asset.Name) $($asset.Size)" }
    foreach ($asset in $appAssets) { Write-Host "DRY app $($asset.Name) $($asset.Size)" }
    Write-Host 'DRY-RUN: публикация не выполнялась. Неизменившиеся модели components-v0.9.5 не загружаются.'
    exit 0
}
Ensure-Gh
if ($VerifyOnly) {
    Verify-PublicRelease $ComponentsTag $componentAssets
    Verify-PublicRelease $AppTag $appAssets
} else {
    Ensure-Release $ComponentsTag 'IT Assistant components v0.9.6' (Join-Path $Root 'RELEASE_NOTES-components-v0.9.6.md') $componentAssets
    Ensure-Release $AppTag 'IT Assistant v0.9.6' (Join-Path $Root 'RELEASE_NOTES-v0.9.6.md') $appAssets
    Verify-PublicRelease $ComponentsTag $componentAssets
    Verify-PublicRelease $AppTag $appAssets
}
Write-Host "Установщик: https://github.com/$Repo/releases/download/$AppTag/IT-Assistant-Setup.exe"
Write-Host "Компоненты: https://github.com/$Repo/releases/tag/$ComponentsTag"
