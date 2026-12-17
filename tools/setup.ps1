# Sets up the macro keyboard on Windows 10 / 11. Run it with Setup.cmd.
# Safe to run again at any time (it only does what is missing).
#
#   -Unattended         no questions, answer "yes" to everything
#   -LuaMacrosZip <x>   use this luamacros.zip (file path or URL) first
#
# NOTE: keep this file ASCII only (Windows PowerShell 5.1 reads it as ANSI).

[CmdletBinding()]
param(
    [switch]$Unattended,
    [string]$LuaMacrosZip
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest is very slow with the progress bar
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$Root    = Split-Path -Parent $PSScriptRoot
$LuaDir  = Join-Path $Root 'lua'
$LuaExe  = Join-Path $LuaDir 'LuaMacros.exe'
$DataDir = Join-Path $env:USERPROFILE '.ahk'
$StartAhk = Join-Path $Root 'Start.ahk'

# SHA-256 of LuaMacros.exe (version from 2020-07-14, the last release).
# Every download is checked against it, so any mirror is safe to use.
$LuaMacrosExeSha256 = '8E2557B0D0F2302BBDD94536311DF25C91313E19B65B583CDC45D9EE505A84D5'

# Tried in this order. The official site is often down, so there are copies.
$LuaMacrosMirrors = @(
    'https://github.com/loeiks/lua-macros/releases/download/luamacros/luamacros.zip',
    'https://www.hidmacros.eu/luamacros.zip',
    'http://www.hidmacros.eu/luamacros.zip',
    'https://web.archive.org/web/20250729000322id_/http://www.hidmacros.eu/luamacros.zip',
    'https://73fb76f9-addf-4969-8e12-3d5bb9494ae6.usrfiles.com/archives/73fb76_2e7c52a159b441a3a848900bde2b6cea.zip'
)

function Write-Step($text) { Write-Host ''; Write-Host "==> $text" -ForegroundColor Cyan }
function Write-Ok($text)   { Write-Host "    OK: $text" -ForegroundColor Green }
function Write-Warn2($text){ Write-Host "    !! $text" -ForegroundColor Yellow }
function Write-Info($text) { Write-Host "    $text" }

# Just pressing Enter means yes.
function Confirm-Step($question) {
    if ($Unattended) { return $true }
    $answer = Read-Host "    $question [Y/n]"
    return ($answer -eq '' -or $answer -match '^[yYeE]')
}

function Test-LuaMacrosExe($path) {
    if (-not (Test-Path -LiteralPath $path)) { return $false }
    return ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -eq $LuaMacrosExeSha256)
}

# Gets a zip (local file or URL), checks LuaMacros.exe inside, copies it to lua\.
function Install-LuaMacrosFrom($source) {
    $work = Join-Path ([IO.Path]::GetTempPath()) ('luamacros-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $work | Out-Null
    try {
        $zip = Join-Path $work 'luamacros.zip'
        if ($source -match '^https?://') {
            Invoke-WebRequest -Uri $source -OutFile $zip -UseBasicParsing -TimeoutSec 90
        } else {
            Copy-Item -LiteralPath $source -Destination $zip
        }

        $extracted = Join-Path $work 'x'
        Expand-Archive -LiteralPath $zip -DestinationPath $extracted -Force

        $exe = Get-ChildItem -LiteralPath $extracted -Recurse -Filter 'LuaMacros.exe' | Select-Object -First 1
        if (-not $exe) { throw 'zip does not contain LuaMacros.exe' }
        if (-not (Test-LuaMacrosExe $exe.FullName)) { throw 'LuaMacros.exe checksum does not match (unknown or damaged file)' }

        # Copy the program files next to our LuaMacros.lua (never overwrite our .lua script).
        & robocopy.exe $exe.DirectoryName $LuaDir /E /XF LuaMacros.lua /NFL /NDL /NJH /NJS /NP | Out-Null
        if ($LASTEXITCODE -ge 8) { throw "copying files to $LuaDir failed (robocopy exit code $LASTEXITCODE)" }

        Start-Sleep -Milliseconds 500
        if (-not (Test-Path -LiteralPath $LuaExe)) {
            throw 'LuaMacros.exe disappeared after copying. Windows Security probably removed it (see README > Troubleshooting).'
        }
        return $true
    } finally {
        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Find-AutoHotkey {
    $candidates = @()
    foreach ($key in 'HKCU:\Software\AutoHotkey', 'HKLM:\SOFTWARE\AutoHotkey', 'HKLM:\SOFTWARE\WOW6432Node\AutoHotkey') {
        $dir = (Get-ItemProperty -Path $key -ErrorAction SilentlyContinue).InstallDir
        if ($dir) {
            $candidates += (Join-Path $dir 'v2\AutoHotkey64.exe')
            $candidates += (Join-Path $dir 'v2\AutoHotkey32.exe')
        }
    }
    $candidates += (Join-Path $env:ProgramFiles 'AutoHotkey\v2\AutoHotkey64.exe')
    $candidates += (Join-Path $env:LOCALAPPDATA 'Programs\AutoHotkey\v2\AutoHotkey64.exe')
    foreach ($c in $candidates) {
        if ($c -and (Test-Path -LiteralPath $c)) { return $c }
    }
    return $null
}

Write-Host ''
Write-Host '  Macro keyboard setup (AutoHotkey v2 + LuaMacros)' -ForegroundColor White
Write-Host "  Folder: $Root"

# ---------------------------------------------------------------------------
Write-Step 'Unblocking downloaded files'
# Files from a downloaded zip are marked "from the internet"; that causes
# security prompts every time a script runs.
Get-ChildItem -LiteralPath $Root -Recurse -File | Unblock-File -ErrorAction SilentlyContinue
Write-Ok 'done'

# ---------------------------------------------------------------------------
Write-Step "Creating $DataDir"
New-Item -ItemType Directory -Path $DataDir -Force | Out-Null
$keypresses = Join-Path $DataDir 'keypresses.txt'
if (-not (Test-Path -LiteralPath $keypresses)) { New-Item -ItemType File -Path $keypresses | Out-Null }
Write-Ok 'keypresses.txt is ready'

# ---------------------------------------------------------------------------
Write-Step 'LuaMacros'
if (Test-Path -LiteralPath $LuaExe) {
    if (Test-LuaMacrosExe $LuaExe) { Write-Ok 'already installed' }
    else { Write-Warn2 'lua\LuaMacros.exe exists but is a different build than expected; keeping it.' }
} else {
    $sources = @()
    if ($LuaMacrosZip) { $sources += $LuaMacrosZip }
    # A zip you downloaded by hand is picked up automatically from these places.
    foreach ($dir in @($LuaDir, $Root, (Join-Path $env:USERPROFILE 'Downloads'))) {
        $sources += @(Get-ChildItem -LiteralPath $dir -Filter 'luamacros*.zip' -File -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending | ForEach-Object { $_.FullName })
    }
    $sources += $LuaMacrosMirrors

    $installed = $false
    foreach ($source in $sources) {
        Write-Info "trying $source"
        try {
            $installed = Install-LuaMacrosFrom $source
            if ($installed) { Write-Ok "installed from $source"; break }
        } catch {
            Write-Warn2 $_.Exception.Message
        }
    }

    if (-not $installed) {
        Write-Warn2 'Could not get LuaMacros automatically.'
        Write-Info  'Download luamacros.zip by hand from one of these links, put it in your'
        Write-Info  'Downloads folder (do not unzip it) and run Setup.cmd again:'
        foreach ($m in $LuaMacrosMirrors) { Write-Info "  $m" }
        if (Confirm-Step 'Open the archive.org copy in the browser now?') {
            Start-Process 'https://web.archive.org/web/20250729000322/http://www.hidmacros.eu/luamacros.zip'
        }
    }
}

# ---------------------------------------------------------------------------
Write-Step 'AutoHotkey v2'
$ahk = Find-AutoHotkey
if ($ahk) {
    Write-Ok "found $ahk"
} else {
    Write-Warn2 'AutoHotkey v2 is not installed.'
    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if ($winget -and (Confirm-Step 'Install it now with winget?')) {
        & winget install --id AutoHotkey.AutoHotkey --exact --accept-source-agreements --accept-package-agreements
    } elseif (Confirm-Step 'Download the installer in the browser?') {
        Start-Process 'https://www.autohotkey.com/download/ahk-v2.exe'
        if (-not $Unattended) { Read-Host '    Install it, then press Enter here to continue' | Out-Null }
    }
    $ahk = Find-AutoHotkey
    if ($ahk) { Write-Ok "found $ahk" } else { Write-Warn2 'Still not found. Install AutoHotkey v2 and run Setup.cmd again.' }
}

# ---------------------------------------------------------------------------
Write-Step 'Start with Windows'
$startup = [Environment]::GetFolderPath('Startup')
$shell = New-Object -ComObject WScript.Shell
$shortcutPath = Join-Path $startup 'Macro Keyboard.lnk'

if (Confirm-Step 'Start LuaMacros and the macros automatically when Windows starts?') {
    # Shortcuts from the old setup (LuaMacrosAutoRunner.ahk) are replaced by this one.
    Get-ChildItem -LiteralPath $startup -Filter '*.lnk' -ErrorAction SilentlyContinue | ForEach-Object {
        $old = $shell.CreateShortcut($_.FullName)
        if ("$($_.Name) $($old.TargetPath) $($old.Arguments)" -match 'LuaMacrosAutoRunner') {
            Remove-Item -LiteralPath $_.FullName -Force
            Write-Info "removed old startup shortcut: $($_.Name)"
        }
    }

    $lnk = $shell.CreateShortcut($shortcutPath)
    if ($ahk) {
        $lnk.TargetPath = $ahk
        $lnk.Arguments = '"' + $StartAhk + '"'
    } else {
        $lnk.TargetPath = $StartAhk
    }
    $lnk.WorkingDirectory = $Root
    $lnk.Description = 'Starts LuaMacros and the AHK macro engine'
    $lnk.Save()
    Write-Ok "shortcut created: $shortcutPath"
} elseif (Test-Path -LiteralPath $shortcutPath) {
    Remove-Item -LiteralPath $shortcutPath -Force
    Write-Info 'removed the startup shortcut'
}

# ---------------------------------------------------------------------------
Write-Step 'Done'
$ready = (Test-Path -LiteralPath $LuaExe) -and $ahk
if ($ready) {
    $keyboardFile = Join-Path $DataDir 'keyboard-id.txt'
    if (-not (Test-Path -LiteralPath $keyboardFile)) {
        Write-Info 'First start: LuaMacros will ask you to press any key on the keyboard'
        Write-Info 'you want to use for macros. Press one key on THAT keyboard.'
    }
    Write-Info 'Your macros go in: scripts\macros.ahk'
    if (Confirm-Step 'Start everything now?') {
        Start-Process -FilePath $ahk -ArgumentList ('"' + $StartAhk + '"') -WorkingDirectory $Root
    }
} else {
    Write-Warn2 'Setup is not complete yet, see the messages above.'
}
