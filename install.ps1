# One-line install. Paste this into PowerShell (Win+X -> "Windows PowerShell" / "Terminal"):
#
#   irm https://raw.githubusercontent.com/loeiks/lua-macros/main/install.ps1 | iex
#
# Downloads this repo to %USERPROFILE%\lua-macros (or $env:LUA_MACROS_DIR) and runs Setup.
# If that folder already exists it is not touched; Setup just runs again.
#
# NOTE: keep this file ASCII only (Windows PowerShell 5.1 reads it as ANSI).

function Install-LuaMacrosRepo {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    $repoZip = 'https://github.com/loeiks/lua-macros/archive/refs/heads/main.zip'
    $target = if ($env:LUA_MACROS_DIR) { $env:LUA_MACROS_DIR } else { Join-Path $env:USERPROFILE 'lua-macros' }
    $setup = Join-Path $target 'tools\setup.ps1'

    if (Test-Path -LiteralPath $setup) {
        Write-Host "Already downloaded: $target (running Setup again)" -ForegroundColor Cyan
    } else {
        if ((Test-Path -LiteralPath $target) -and (Get-ChildItem -LiteralPath $target -Force | Select-Object -First 1)) {
            throw "$target exists and is not empty. Move it away or set `$env:LUA_MACROS_DIR to another folder."
        }

        $work = Join-Path ([IO.Path]::GetTempPath()) ('lua-macros-' + [Guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $work | Out-Null
        try {
            Write-Host "Downloading $repoZip" -ForegroundColor Cyan
            $zip = Join-Path $work 'repo.zip'
            Invoke-WebRequest -Uri $repoZip -OutFile $zip -UseBasicParsing
            Expand-Archive -LiteralPath $zip -DestinationPath $work -Force
            $inner = Get-ChildItem -LiteralPath $work -Directory | Select-Object -First 1
            New-Item -ItemType Directory -Path $target -Force | Out-Null
            Copy-Item -Path (Join-Path $inner.FullName '*') -Destination $target -Recurse -Force
        } finally {
            Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
        }
        Write-Host "Downloaded to $target" -ForegroundColor Green
    }

    # Separate process so the execution policy cannot block the script.
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $setup
}

Install-LuaMacrosRepo
