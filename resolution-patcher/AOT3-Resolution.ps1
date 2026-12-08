#Requires -Version 5.1
<#
.SYNOPSIS
A.O.T. 3 Resolution Patcher for Windows Steam build 26917873.
.DESCRIPTION
Replaces the stock 3440x1440 preset with a supported resolution after
verifying the executable's SHA-256 hash. Apply preserves an original backup.
Restore reconstructs and verifies the original executable byte for byte.
.EXAMPLE
.\AOT3-Resolution.ps1
.EXAMPLE
.\AOT3-Resolution.ps1 -Mode Check
.EXAMPLE
.\AOT3-Resolution.ps1 -Mode Apply -Resolution 2560x1600
#>
[CmdletBinding()]
param(
    [ValidateSet('Menu', 'Check', 'Apply', 'Restore')]
    [string]$Mode = 'Menu',

    [ValidateSet('2560x1600', '5120x1440', '5120x2160', '5120x2880', '5760x1080', '7680x1440', '7680x2160')]
    [string]$Resolution,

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
    $menuPresets = [ordered]@{
        '2560x1600' = '16:10'
        '5120x1440' = '32:9'
        '5120x2160' = '5K2K ultrawide'
        '5120x2880' = '16:9'
        '5760x1080' = '48:9 (triple monitor)'
        '7680x1440' = '48:9 (triple monitor)'
        '7680x2160' = '32:9'
    }
    $menuResolutions = if ($Resolution) { $Resolution } else { $menuPresets.Keys }
    $menuActions = @(
        @{ Label = 'Check compatibility'; Arguments = @{ Mode = 'Check' } }
        foreach ($presetKey in $menuResolutions) {
            @{
                Label = "Apply $presetKey ($($menuPresets[$presetKey]))"
                Arguments = @{ Mode = 'Apply'; Resolution = $presetKey }
            }
        }
        @{ Label = 'Restore original'; Arguments = @{ Mode = 'Restore' } }
        @{ Label = 'Exit'; Arguments = @{} }
    )
    Write-Host 'A.O.T. 3 Resolution Patcher'
    Write-Host 'Windows Steam build 26917873'
    Write-Host ''
    for ($index = 0; $index -lt $menuActions.Count; $index++) {
        Write-Host "$($index + 1). $($menuActions[$index].Label)"
    }
    $choice = Read-Host "Choose 1-$($menuActions.Count)"
    $choiceNumber = 0
    if (-not [int]::TryParse($choice, [ref]$choiceNumber) -or $choiceNumber -lt 1 -or $choiceNumber -gt $menuActions.Count) {
        Write-Host 'Unrecognized choice.'
        $null = Read-Host 'Press Enter to close'
        return
    }
    $selection = $menuActions[$choiceNumber - 1].Arguments
    if ($selection.Count -eq 0) { return }
    try {
        if (-not $GameExe) {
            $GameExe = Find-Aot3Executable
        }
        if (-not $GameExe) {
            Write-Host 'In Steam, right-click the game and choose Manage > Browse local files.'
            $GameExe = (Read-Host 'Paste the path to that folder or to AOT3.exe').Trim().Trim('"')
            if (-not $GameExe) { return }
        }
        & $PSCommandPath @selection -GameExe $GameExe
    } catch {
        Write-Host $_.Exception.Message -ForegroundColor Red
    } finally {
        $null = Read-Host 'Press Enter to close'
    }
    return
}

if ($Mode -eq 'Apply' -and -not $Resolution) {
    throw 'Specify -Resolution when applying a patch.'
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
    $stockResolution = '3440x1440'
    $presets = @{
        '3440x1440' = @{ Width = 3440; Height = 1440; Hash = '7025ed923ee5561d4102f3bcb33739039347076d05e8f7625da41d4d374fee13' }
        '2560x1600' = @{ Width = 2560; Height = 1600; Hash = 'a3d779923809dbaefdcbd12c602b9ecb62906400ddbc11c389bec039d16a465e' }
        '5120x1440' = @{ Width = 5120; Height = 1440; Hash = '07b1749ef6afa43286278a52f503e771a69f521158b9406fb456f20721be842e' }
        '5120x2160' = @{ Width = 5120; Height = 2160; Hash = 'bb5878cdeb239dd1803ec1ba01f300e09a4eee501bd9dd3d10bcb71c5477c252' }
        '5120x2880' = @{ Width = 5120; Height = 2880; Hash = '5e8a0369e8c1003cb7c390e819cc65cffaa9ef766d6db377bfef7ad933a67a36' }
        '5760x1080' = @{ Width = 5760; Height = 1080; Hash = '19a49ece534a8dfb278a882d8ac104ad7f23a73ee6a3cfbf1aac0f63e72972e1' }
        '7680x1440' = @{ Width = 7680; Height = 1440; Hash = '87af16b1e1344549e4d815c544ded79253cc1e77965cd22d8a33c6a512553bdd' }
        '7680x2160' = @{ Width = 7680; Height = 2160; Hash = '66003af6a958cd9d9bcc55d840093258e222d9e5e176afafe18d57f71eaffe77' }
    }
    $originalHash = $presets[$stockResolution].Hash
    $presetOffsets = 0x3639294, 0x3651df4
    $exePath = (Get-Item -LiteralPath $resolvedPath).FullName
    $backupPath = "$exePath.32x9-original"
    $activeHash = (Get-ExecutableHash $exePath)

    $activePreset = $presets.GetEnumerator() | Where-Object { $_.Value.Hash -eq $activeHash }
    if (-not $activePreset) {
        throw "This executable differs from the supported A.O.T. 3 build (SHA-256 $activeHash)."
    }

    if ($Mode -eq 'Check') {
        if ($activeHash -eq $originalHash) {
            Write-Output 'Matched the original A.O.T. 3 build 26917873. Ready for Apply.'
        } else {
            Write-Output "The $($activePreset.Key) preset is installed."
        }
        return
    }

    $targetResolution = if ($Mode -eq 'Apply') { $Resolution } else { $stockResolution }
    $targetPreset = $presets[$targetResolution]
    $targetHash = $targetPreset.Hash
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

    if ($Mode -eq 'Apply' -and $activeHash -ne $originalHash -and -not $hasBackup) {
        throw 'The original backup is missing. Choose Restore original before applying a different resolution.'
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

    foreach ($offset in $presetOffsets) {
        [BitConverter]::GetBytes([int]$targetPreset.Width).CopyTo($bytes, $offset)
        [BitConverter]::GetBytes([int]$targetPreset.Height).CopyTo($bytes, $offset + 4)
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
        Write-Output "Installed $targetResolution. Start the game and select the new preset."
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
