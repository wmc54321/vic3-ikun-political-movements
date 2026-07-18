param(
    [string]$RepositoryRoot = (Join-Path $PSScriptRoot "..")
)

$ErrorActionPreference = "Stop"
$RepositoryRoot = (Resolve-Path -LiteralPath $RepositoryRoot).Path
$ModId = "ikun_political_movement_sound"
$ModRoot = Join-Path $RepositoryRoot "mod\$ModId"
$errors = [System.Collections.Generic.List[string]]::new()

function Add-ValidationError([string]$Message) {
    $script:errors.Add($Message)
}

foreach ($required in @(
    "README.md",
    "CHANGELOG.md",
    "LICENSE",
    "NOTICE.md",
    ".env.example",
    "docs\agent-handoff.md",
    "docs\implementation-map.md",
    "docs\publishing.md",
    "docs\workshop-description.md",
    "mod\$ModId.mod",
    "mod\$ModId\descriptor.mod",
    "mod\$ModId\.metadata\metadata.json",
    "mod\$ModId\thumbnail.png",
    "mod\$ModId\.metadata\thumbnail.png",
    "mod\$ModId\sound\banks\Interface.bank",
    "source_audio\ikun.ogg",
    "source_audio\ikun.wav",
    "tools\generate_audio_layers.py"
)) {
    if (-not (Test-Path -LiteralPath (Join-Path $RepositoryRoot $required))) {
        Add-ValidationError "Missing required file: $required"
    }
}

$legacyDescriptor = Get-Content -LiteralPath (Join-Path $ModRoot "descriptor.mod") -Raw
$launcherDescriptor = Get-Content -LiteralPath (Join-Path $RepositoryRoot "mod\$ModId.mod") -Raw
$metadata = Get-Content -LiteralPath (Join-Path $ModRoot ".metadata\metadata.json") -Raw | ConvertFrom-Json
$expectedName = 'IKUN「你干嘛～哎哟～」政治运动造反音效'

$legacyVersion = [regex]::Match($legacyDescriptor, '(?m)^version="([^"]+)"').Groups[1].Value
$launcherVersion = [regex]::Match($launcherDescriptor, '(?m)^version="([^"]+)"').Groups[1].Value
$versions = @(@($legacyVersion, $launcherVersion, [string]$metadata.version) | Select-Object -Unique)
if ($versions.Count -ne 1 -or [string]::IsNullOrWhiteSpace($versions[0])) {
    Add-ValidationError "Version mismatch across descriptor.mod, launcher descriptor, and metadata.json."
}

$legacyGameVersion = [regex]::Match($legacyDescriptor, '(?m)^supported_version="([^"]+)"').Groups[1].Value
$launcherGameVersion = [regex]::Match($launcherDescriptor, '(?m)^supported_version="([^"]+)"').Groups[1].Value
$gameVersions = @(@($legacyGameVersion, $launcherGameVersion, [string]$metadata.supported_game_version) | Select-Object -Unique)
if ($gameVersions.Count -ne 1 -or [string]::IsNullOrWhiteSpace($gameVersions[0])) {
    Add-ValidationError "Supported game version mismatch across launcher metadata."
}

$legacyName = [regex]::Match($legacyDescriptor, '(?m)^name="([^"]+)"').Groups[1].Value
$launcherName = [regex]::Match($launcherDescriptor, '(?m)^name="([^"]+)"').Groups[1].Value
if (@($legacyName, $launcherName, [string]$metadata.name | Select-Object -Unique).Count -ne 1 -or
    $legacyName -ne $expectedName) {
    Add-ValidationError "Public mod name is not synchronized."
}

$thumbnail = Join-Path $ModRoot "thumbnail.png"
$metadataThumbnail = Join-Path $ModRoot ".metadata\thumbnail.png"
if ((Test-Path -LiteralPath $thumbnail) -and (Test-Path -LiteralPath $metadataThumbnail)) {
    if ((Get-FileHash -LiteralPath $thumbnail).Hash -ne (Get-FileHash -LiteralPath $metadataThumbnail).Hash) {
        Add-ValidationError "Launcher thumbnails do not match."
    }
    Add-Type -AssemblyName System.Drawing
    $thumbnailImage = [System.Drawing.Image]::FromFile($thumbnail)
    try {
        if ($thumbnailImage.Width -ne 512 -or $thumbnailImage.Height -ne 512) {
            Add-ValidationError "Workshop thumbnail must be exactly 512x512 pixels."
        }
    } finally {
        $thumbnailImage.Dispose()
    }
}

$bankPath = Join-Path $ModRoot "sound\banks\Interface.bank"
if (Test-Path -LiteralPath $bankPath) {
    $bankBytes = [IO.File]::ReadAllBytes($bankPath)
    if ($bankBytes.Length -lt 16 -or [Text.Encoding]::ASCII.GetString($bankBytes, 0, 4) -ne "RIFF") {
        Add-ValidationError "Interface.bank does not have an FMOD RIFF bank header."
    }

    $fsbOffset = -1
    for ($i = 0; $i -le $bankBytes.Length - 4; $i++) {
        if ($bankBytes[$i] -eq 0x46 -and $bankBytes[$i + 1] -eq 0x53 -and $bankBytes[$i + 2] -eq 0x42 -and $bankBytes[$i + 3] -eq 0x35) {
            $fsbOffset = $i
            break
        }
    }
    if ($fsbOffset -lt 0) {
        Add-ValidationError "Interface.bank does not contain an FSB5 sample bank."
    } elseif ($fsbOffset + 12 -le $bankBytes.Length) {
        $sampleCount = [BitConverter]::ToUInt32($bankBytes, $fsbOffset + 8)
        if ($sampleCount -ne 966) {
            Add-ValidationError "Unexpected Interface.bank sample count: $sampleCount (expected 966 for the current 1.13 build)."
        }
    }
}

$versionedDocuments = @("README.md", "CHANGELOG.md", "docs\workshop-description.md")
foreach ($document in $versionedDocuments) {
    $content = Get-Content -LiteralPath (Join-Path $RepositoryRoot $document) -Raw
    if ($content -notmatch [regex]::Escape([string]$metadata.version)) {
        Add-ValidationError "Current mod version is missing from $document."
    }
}

$warningDocuments = @("README.md", "docs\publishing.md", "docs\workshop-description.md", "docs\agent-handoff.md")
foreach ($document in $warningDocuments) {
    $content = Get-Content -LiteralPath (Join-Path $RepositoryRoot $document) -Raw
    if ($content -notmatch '(?i)Interface\.bank' -or $content -notmatch '更新|update') {
        Add-ValidationError "Game-update compatibility warning is missing from $document."
    }
}

$textExtensions = @(".md", ".txt", ".mod", ".json", ".ps1", ".example")
foreach ($file in Get-ChildItem -LiteralPath $RepositoryRoot -Recurse -File | Where-Object {
    $textExtensions -contains $_.Extension -and
    $_.FullName -notmatch '[\\/]\.git[\\/]' -and
    $_.FullName -notmatch '[\\/]work[\\/]' -and
    $_.FullName -notmatch '[\\/]release[\\/]' -and
    $_.Name -ne ".env.local"
}) {
    $content = Get-Content -LiteralPath $file.FullName -Raw
    if ($content -match '(?i)C:\\Users\\|steamapps\\common') {
        Add-ValidationError "Machine-specific path found in $($file.FullName)"
    }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    throw "Release validation failed with $($errors.Count) error(s)."
}

Write-Host "Release validation passed. Mod version: $($versions[0]); game version: $($gameVersions[0]); samples: 966."
