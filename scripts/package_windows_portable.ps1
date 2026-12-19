# Stage a Windows runner as the portable zip without modifying the original
# build directory (which is also used to produce the MSIX installer).
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $RunnerDir,
    [Parameter(Mandatory = $true)]
    [string] $ArchivePath
)

$ErrorActionPreference = 'Stop'
$RunnerDir = (Resolve-Path -LiteralPath $RunnerDir).Path
$ArchivePath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ArchivePath)
if (-not (Test-Path -LiteralPath (Join-Path $RunnerDir 'crisper_weaver.exe') -PathType Leaf)) {
    throw "Windows runner not found in $RunnerDir"
}

$scratch = Join-Path ([System.IO.Path]::GetTempPath()) "cw-package-$([Guid]::NewGuid())"
$bundle = Join-Path $scratch 'crisper_weaver'
try {
    New-Item -ItemType Directory -Path $bundle -Force | Out-Null
    # In particular, never put a developer's local logs, history, models or
    # other app-owned data into the distributable when packaging a used build.
    # Also exclude the separately published installer and its checksum.
    Get-ChildItem -LiteralPath $RunnerDir -Force |
        Where-Object {
            $_.Name -notin @('crisper-weaver-data', 'crisper_weaver.portable') -and
            $_.Extension -notin @('.msix', '.sha256')
        } |
        Copy-Item -Destination $bundle -Recurse -Force
    # Only the portable package gets this marker; the MSIX and ordinary
    # development build continue to use Windows' application support path.
    New-Item -ItemType File -Path (Join-Path $bundle 'crisper_weaver.portable') | Out-Null
    # The marker is intentionally not dot-prefixed/hidden: Compress-Archive
    # skips hidden files.
    Compress-Archive -Path $bundle -DestinationPath $ArchivePath -CompressionLevel Optimal -Force
    Write-Host "Portable zip: $ArchivePath"
} finally {
    if (Test-Path -LiteralPath $scratch) {
        Remove-Item -LiteralPath $scratch -Recurse -Force
    }
}
