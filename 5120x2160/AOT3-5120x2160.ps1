#Requires -Version 5.1
<#
.SYNOPSIS
A.O.T. 3 5K2K Ultrawide Patch v0.1.0 for Windows Steam build 26917873.
.DESCRIPTION
Replaces the stock 3440x1440 preset with 5120x2160 after verifying the
executable's SHA-256 hash. Apply preserves an original backup. Restore
reconstructs and verifies the original executable byte for byte.
See README.txt for compatibility and instructions for changing variants.
.EXAMPLE
.\AOT3-5120x2160.ps1
.EXAMPLE
.\AOT3-5120x2160.ps1 -Mode Check
.EXAMPLE
.\AOT3-5120x2160.ps1 -Mode Apply -GameExe 'D:\SteamLibrary\steamapps\common\AOT3\AOT3.exe'
#>
[CmdletBinding()]
param(
    [ValidateSet('Menu', 'Check', 'Apply', 'Restore')]
    [string]$Mode = 'Menu',

    [string]$GameExe
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Find-Aot3Executable {
    $nearby = Join-Path $PSScriptRoot 'AOT3.exe'
    if (Test-Path -LiteralPath $nearby -PathType Leaf) { return $nearby }

    $steamEntry = Get-ItemProperty -LiteralPath 'HKCU:\Software\Valve\Steam' -Name SteamPath -ErrorAction SilentlyContinue
    $steamRoot = if ($steamEntry) {
        $steamEntry.SteamPath
    } else {
        Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Steam'
    }

    $libraryRoots = @($steamRoot)
    $libraryFile = Join-Path $steamRoot 'steamapps\libraryfolders.vdf'
    if (Test-Path -LiteralPath $libraryFile -PathType Leaf) {
        $libraryConfig = Get-Content -LiteralPath $libraryFile -Raw
        $libraryRoots += foreach ($entry in [regex]::Matches($libraryConfig, '(?m)^\s*"path"\s+"([^"]+)"')) {
            $entry.Groups[1].Value.Replace('\\', '\')
        }
    }

    foreach ($root in $libraryRoots) {
        $candidate = Join-Path $root 'steamapps\common\AOT3\AOT3.exe'
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
    }
}

if ($Mode -eq 'Menu') {
    Write-Host 'A.O.T. 3 5K2K Ultrawide Patch v0.1.0'
    Write-Host 'Windows Steam build 26917873'
    Write-Host ''
    Write-Host '1. Check compatibility'
    Write-Host '2. Apply 5120x2160 patch'
    Write-Host '3. Restore original'
    Write-Host '4. Exit'
    $choice = Read-Host 'Choose 1-4'
    $menuMode = switch ($choice) {
        '1' { 'Check' }
        '2' { 'Apply' }
        '3' { 'Restore' }
        '4' { return }
        default {
            Write-Host 'Unrecognized choice.'
            $null = Read-Host 'Press Enter to close'
            return
        }
    }
    try {
        if (-not $GameExe) {
            $GameExe = Find-Aot3Executable
        }
        if (-not $GameExe) {
            Write-Host 'In Steam, right-click the game and choose Manage > Browse local files.'
            $GameExe = (Read-Host 'Paste the path to that folder or to AOT3.exe').Trim().Trim('"')
            if (-not $GameExe) { return }
        }
        & $PSCommandPath -Mode $menuMode -GameExe $GameExe
    } catch {
        Write-Host $_.Exception.Message -ForegroundColor Red
    } finally {
        $null = Read-Host 'Press Enter to close'
    }
    return
}

$resolvedPath = if ($GameExe) { $GameExe } else { Find-Aot3Executable }
if (-not $resolvedPath) {
    throw 'AOT3.exe was not found. Use -GameExe with the game folder or the full executable path.'
}
if (Test-Path -LiteralPath $resolvedPath -PathType Container) {
    $resolvedPath = Join-Path $resolvedPath 'AOT3.exe'
}
if (-not (Test-Path -LiteralPath $resolvedPath -PathType Leaf)) {
    throw "AOT3.exe was not found at '$resolvedPath'."
}

function Get-ExecutableHash([string]$Path) {
    $sha256 = [Security.Cryptography.SHA256]::Create()
    try {
        $stream = [IO.File]::OpenRead($Path)
        try {
            [BitConverter]::ToString($sha256.ComputeHash($stream)).Replace('-', '')
        } finally {
            $stream.Dispose()
        }
    } finally {
        $sha256.Dispose()
    }
}

function Invoke-Aot3Patch {
    $originalHash = '7025ed923ee5561d4102f3bcb33739039347076d05e8f7625da41d4d374fee13'
    $patchedHash = 'bb5878cdeb239dd1803ec1ba01f300e09a4eee501bd9dd3d10bcb71c5477c252'
    $superUltrawideHash = '07b1749ef6afa43286278a52f503e771a69f521158b9406fb456f20721be842e'
    $presetOffsets = 0x3639294, 0x3651df4
    $exePath = (Get-Item -LiteralPath $resolvedPath).FullName
    $backupPath = "$exePath.32x9-original"
    $activeHash = (Get-ExecutableHash $exePath)

    if ($activeHash -notin @($originalHash, $patchedHash, $superUltrawideHash)) {
        throw "This executable differs from the supported A.O.T. 3 build (SHA-256 $activeHash)."
    }

    if ($Mode -eq 'Check') {
        if ($activeHash -eq $patchedHash) {
            Write-Output 'The 5120x2160 preset is installed.'
        } elseif ($activeHash -eq $superUltrawideHash) {
            Write-Output 'The 5120x1440 patch is installed. Apply switches to 5120x2160 if the original backup is present.'
        } else {
            Write-Output 'Matched the original A.O.T. 3 build 26917873. Ready for Apply.'
        }
        return
    }

    $targetHash = if ($Mode -eq 'Apply') { $patchedHash } else { $originalHash }
    if ($activeHash -eq $targetHash) {
        Write-Output 'The executable is already in the requested state.'
        return
    }

    $processName = [IO.Path]::GetFileNameWithoutExtension($exePath)
    if ([Diagnostics.Process]::GetProcessesByName($processName).Length) {
        throw "Close A.O.T. 3 before running $Mode."
    }

    $hasBackup = Test-Path -LiteralPath $backupPath
    if ($hasBackup -and (Get-ExecutableHash $backupPath) -ne $originalHash) {
        throw "The file at '$backupPath' differs from the expected original. Move it aside before continuing."
    }

    if ($Mode -eq 'Apply' -and $activeHash -eq $superUltrawideHash -and -not $hasBackup) {
        throw 'Restore the stock executable with option 3, then apply 5120x2160.'
    }

    $bytes = [IO.File]::ReadAllBytes($exePath)
    $sha256 = [Security.Cryptography.SHA256]::Create()
    try {
        $sourceHash = [BitConverter]::ToString($sha256.ComputeHash($bytes)).Replace('-', '')
    } finally {
        $sha256.Dispose()
    }
    if ($sourceHash -ne $activeHash) {
        throw 'The executable changed during the check. Run the script again after Steam is idle.'
    }

    if ($Mode -eq 'Apply') {
        $newWidth = 5120
        $newHeight = 2160
    } else {
        $newWidth = 3440
        $newHeight = 1440
    }

    foreach ($offset in $presetOffsets) {
        [BitConverter]::GetBytes([int]$newWidth).CopyTo($bytes, $offset)
        [BitConverter]::GetBytes([int]$newHeight).CopyTo($bytes, $offset + 4)
    }

    $tempPath = "$exePath.$([Guid]::NewGuid().ToString('N')).tmp"
    try {
        [IO.File]::WriteAllBytes($tempPath, $bytes)
        if ((Get-ExecutableHash $tempPath) -ne $targetHash) {
            throw 'The proposed executable did not match the expected hash.'
        }
        if ((Get-ExecutableHash $exePath) -ne $activeHash) {
            throw 'The executable changed before replacement. Run the script again after Steam is idle.'
        }

        if ($Mode -eq 'Apply' -and -not $hasBackup) {
            [IO.File]::Replace($tempPath, $exePath, $backupPath)
        } else {
            [IO.File]::Replace($tempPath, $exePath, [NullString]::Value)
        }
        if ((Get-ExecutableHash $exePath) -ne $targetHash) {
            throw "The executable failed verification after $Mode."
        }
    } finally {
        if (Test-Path -LiteralPath $tempPath) {
            Remove-Item -LiteralPath $tempPath
        }
    }

    if ($Mode -eq 'Apply') {
        Write-Output 'Installed 5120x2160. Start the game and select the ultrawide preset.'
        Write-Output "Original backed up at $backupPath"
    } else {
        Write-Output 'Restored the original executable.'
    }
}

if ($Mode -eq 'Check') {
    Invoke-Aot3Patch
    return
}

$mutex = [Threading.Mutex]::new($false, 'Local\AOT3-32x9-Patcher')
$locked = $false
try {
    try {
        $locked = $mutex.WaitOne(0)
    } catch [Threading.AbandonedMutexException] {
        $locked = $true
    }
    if (-not $locked) { throw 'Another instance is already changing the game executable.' }
    Invoke-Aot3Patch
} finally {
    if ($locked) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}
