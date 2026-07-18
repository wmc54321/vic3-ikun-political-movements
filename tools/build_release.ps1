param(
    [string]$RepositoryRoot = (Join-Path $PSScriptRoot "..")
)

$ErrorActionPreference = "Stop"
$RepositoryRoot = (Resolve-Path -LiteralPath $RepositoryRoot).Path
$ModId = "ikun_political_movement_sound"
& (Join-Path $PSScriptRoot "validate_release.ps1") -RepositoryRoot $RepositoryRoot

$metadata = Get-Content -LiteralPath (Join-Path $RepositoryRoot "mod\$ModId\.metadata\metadata.json") -Raw | ConvertFrom-Json
$releaseRoot = Join-Path $RepositoryRoot "release"
$stagingRoot = Join-Path $releaseRoot "staging"
$archivePath = Join-Path $releaseRoot "$ModId-v$($metadata.version).zip"

if (-not (Test-Path -LiteralPath $releaseRoot)) {
    New-Item -ItemType Directory -Force -Path $releaseRoot | Out-Null
}

if (Test-Path -LiteralPath $stagingRoot) {
    Remove-Item -LiteralPath $stagingRoot -Recurse -Force
}

Get-ChildItem -LiteralPath $releaseRoot -Filter "*.zip" -File |
    Remove-Item -Force

New-Item -ItemType Directory -Force -Path $stagingRoot | Out-Null

$stagedMod = Join-Path $stagingRoot $ModId
Copy-Item -LiteralPath (Join-Path $RepositoryRoot "mod\$ModId") -Destination $stagedMod -Recurse
Copy-Item -LiteralPath (Join-Path $RepositoryRoot "mod\$ModId.mod") -Destination $stagingRoot

foreach ($developmentFile in @("AGENTS.md", "README.md")) {
    $path = Join-Path $stagedMod $developmentFile
    if (Test-Path -LiteralPath $path) {
        Remove-Item -LiteralPath $path -Force
    }
}

if (Test-Path -LiteralPath $archivePath) {
    Remove-Item -LiteralPath $archivePath -Force
}
Compress-Archive -Path (Join-Path $stagingRoot "*") -DestinationPath $archivePath -CompressionLevel Optimal
Remove-Item -LiteralPath $stagingRoot -Recurse -Force

Write-Host "Created release archive: $archivePath"
