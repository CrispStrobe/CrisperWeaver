# Launch the exact extracted portable zip and check issue #55 against the
# real Flutter/path_provider Windows runner. No model weights or inference
# engine are required. Run in a fresh Windows CI/user profile, not against
# someone's existing CrisperWeaver data.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $ArchivePath,
    [ValidateRange(10, 300)]
    [int] $TimeoutSeconds = 90
)

$ErrorActionPreference = 'Stop'
$ArchivePath = (Resolve-Path -LiteralPath $ArchivePath).Path
$names = @('diagnostics', 'logs', 'batch', 'history', 'models')
$documents = [Environment]::GetFolderPath([Environment+SpecialFolder]::MyDocuments)
if (-not $documents) {
    throw 'Windows Documents path could not be resolved'
}
# Do not delete, overwrite or silently reuse any legacy user directories:
# the clean profile is a precondition for observing unwanted creation.
foreach ($name in $names) {
    if (Test-Path -LiteralPath (Join-Path $documents $name)) {
        throw "Expected a clean Windows profile; $documents already contains $name"
    }
}

$scratch = Join-Path ([System.IO.Path]::GetTempPath()) "cw-smoke-$([Guid]::NewGuid())"
$bundle = Join-Path $scratch 'crisper_weaver'
$root = Join-Path $bundle 'crisper-weaver-data'
$sessionLog = Join-Path $root 'logs/session.log'
$stdout = Join-Path $scratch 'stdout.log'
$stderr = Join-Path $scratch 'stderr.log'
$proc = $null
try {
    New-Item -ItemType Directory -Path $scratch | Out-Null
    Expand-Archive -LiteralPath $ArchivePath -DestinationPath $scratch
    if (-not (Test-Path -LiteralPath (Join-Path $bundle 'crisper_weaver.portable') -PathType Leaf)) {
        throw 'Portable marker was not packaged in the zip'
    }
    if (Test-Path -LiteralPath $root) {
        throw 'Portable zip unexpectedly contains pre-existing application data'
    }

    # Launch from outside the bundle (as a shortcut can): storage must be
    # executable-relative, not working-directory-relative.
    $proc = Start-Process -FilePath (Join-Path $bundle 'crisper_weaver.exe') `
        -WorkingDirectory $scratch -PassThru -RedirectStandardOutput $stdout `
        -RedirectStandardError $stderr
    # Log and crash breadcrumb are initialized during bootstrap. The batch
    # and history services run from the first-frame callback, so their
    # directories provide evidence that the actual app started, not just
    # that the root resolver was called. Models can be lazy or overridden.
    $required = @('diagnostics', 'logs', 'batch', 'history')
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    do {
        $proc.Refresh()
        if ($proc.HasExited) {
            throw "Windows runner exited during startup (code $($proc.ExitCode))"
        }
        foreach ($name in $names) {
            if (Test-Path -LiteralPath (Join-Path $documents $name)) {
                throw "Regression: $name created in the user's Documents folder"
            }
        }
        $missing = @($required | Where-Object {
            -not (Test-Path -LiteralPath (Join-Path $root $_) -PathType Container)
        })
        if ($missing.Count -eq 0 -and (Test-Path -LiteralPath $sessionLog -PathType Leaf)) {
            break
        }
        Start-Sleep -Milliseconds 500
    } while ((Get-Date) -lt $deadline)
    if ($missing.Count -ne 0 -or -not (Test-Path -LiteralPath $sessionLog -PathType Leaf)) {
        throw "Portable startup timed out; missing directories: $($missing -join ', '), session log expected at $sessionLog"
    }

    # Let queued startup work complete before asserting no late writes.
    Start-Sleep -Seconds 5
    $proc.Refresh()
    if ($proc.HasExited) {
        throw "Windows runner exited after startup (code $($proc.ExitCode))"
    }
    foreach ($name in $names) {
        if (Test-Path -LiteralPath (Join-Path $documents $name)) {
            throw "Regression: $name created in the user's Documents folder"
        }
    }
    if (Select-String -LiteralPath $sessionLog -Pattern 'Application bootstrap failed' -Quiet) {
        throw 'The startup recovery UI was reached instead of the application'
    }
    Write-Host "Windows portable smoke OK: logs, diagnostics, batch and history under $root; no Documents clutter."
} catch {
    foreach ($log in @($sessionLog, $stdout, $stderr)) {
        if (Test-Path -LiteralPath $log -PathType Leaf) {
            Write-Host "--- $log (tail) ---"
            Get-Content -LiteralPath $log -Tail 80 -ErrorAction Continue
        }
    }
    throw
} finally {
    if ($proc -and -not $proc.HasExited) {
        # The runner handles closing its own window, including flushing logs.
        $null = $proc.CloseMainWindow()
        if (-not $proc.WaitForExit(5000)) {
            # The process can exit between WaitForExit and Stop-Process.
            Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
            $proc.WaitForExit()
        }
    }
    if (Test-Path -LiteralPath $scratch) {
        Remove-Item -LiteralPath $scratch -Recurse -Force
    }
}
