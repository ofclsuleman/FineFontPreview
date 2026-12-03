<#
    Fine Font Preview - build script (run on Windows)

    Usage, from the build folder:
      powershell -ExecutionPolicy Bypass -File build.ps1
      powershell -ExecutionPolicy Bypass -File build.ps1 -ExeMethod Ps2Exe
      powershell -ExecutionPolicy Bypass -File build.ps1 -Installer
      powershell -ExecutionPolicy Bypass -File build.ps1 -Installer -Zip

    Parameters:
      -ExeMethod   Launcher (default) = small EXE that starts the .ps1, built with csc.exe
                   Ps2Exe             = single-file EXE built with the PS2EXE module
                   None               = do not build an EXE
      -Installer   Build ..\installer\FineFontPreview-Setup.exe (needs NSIS 3)
      -Zip         Build ..\dist\FineFontPreview-v<version>.zip
      -Version     Version number used in the installer and ZIP name (default 1.0.0)
#>
param(
    [ValidateSet('Launcher', 'Ps2Exe', 'None')]
    [string]$ExeMethod = 'Launcher',
    [switch]$Installer,
    [switch]$Zip,
    [string]$Version = '1.0.0'
)

$ErrorActionPreference = 'Stop'

$buildDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$root     = Split-Path -Parent $buildDir
$appDir   = Join-Path $root 'app'
$exe      = Join-Path $appDir 'FineFontPreview.exe'
$ps1      = Join-Path $appDir 'FineFontPreview.ps1'
$icon     = Join-Path $appDir 'FineFontPreview.ico'
$setup    = Join-Path $root 'installer\FineFontPreview-Setup.exe'
$version4 = $Version + '.0'

Write-Host ''
Write-Host ('Fine Font Preview build, version ' + $Version)
Write-Host ('Project folder: ' + $root)

# ---------- 1. Icon ----------
Write-Host ''
Write-Host '== Icon'
if (Test-Path $icon) {
    Write-Host 'Using existing FineFontPreview.ico'
} else {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $ps1 -CreateIcon
    if (-not (Test-Path $icon)) { throw 'Icon was not created.' }
}

# ---------- 2. EXE ----------
if ($ExeMethod -eq 'Launcher') {
    Write-Host ''
    Write-Host '== EXE (launcher)'
    $csc = $null
    $frameworkDirs = @(
        (Join-Path $env:WINDIR 'Microsoft.NET\Framework\v2.0.50727'),
        (Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319')
    )
    foreach ($dir in $frameworkDirs) {
        $candidate = Join-Path $dir 'csc.exe'
        if (-not $csc -and (Test-Path $candidate)) { $csc = $candidate }
    }
    if (-not $csc) { throw 'csc.exe not found. Install .NET Framework 3.5 or 4.x.' }

    $source = Join-Path $buildDir 'launcher\FineFontPreview.cs'
    & $csc /nologo /target:winexe /platform:anycpu /optimize+ `
        ("/win32icon:" + $icon) `
        /reference:System.Windows.Forms.dll `
        ("/out:" + $exe) `
        $source
    if ($LASTEXITCODE -ne 0) { throw 'Launcher build failed.' }
    Write-Host ('EXE: ' + $exe)
}
elseif ($ExeMethod -eq 'Ps2Exe') {
    Write-Host ''
    Write-Host '== EXE (PS2EXE)'
    if (-not (Get-Command Invoke-ps2exe -ErrorAction SilentlyContinue)) {
        Write-Host 'Installing the PS2EXE module from the PowerShell Gallery...'
        Install-Module -Name ps2exe -Scope CurrentUser -Force
    }
    Import-Module ps2exe
    Invoke-ps2exe -inputFile $ps1 -outputFile $exe -iconFile $icon -noConsole `
        -title 'Fine Font Preview' `
        -description 'Preview text in every installed font' `
        -company 'Fine Soft & Tech' `
        -product 'Fine Font Preview' `
        -copyright 'Copyright (c) 2026 Fine Soft & Tech' `
        -version $version4
    Write-Host ('EXE: ' + $exe)
}

# ---------- 3. Installer ----------
if ($Installer) {
    Write-Host ''
    Write-Host '== Installer (NSIS)'
    $pf86 = ${env:ProgramFiles(x86)}
    $makensisCandidates = @()
    if ($pf86) { $makensisCandidates += (Join-Path $pf86 'NSIS\makensis.exe') }
    $makensisCandidates += (Join-Path $env:ProgramFiles 'NSIS\makensis.exe')

    $makensis = $null
    foreach ($candidate in $makensisCandidates) {
        if (-not $makensis -and (Test-Path $candidate)) { $makensis = $candidate }
    }
    if (-not $makensis) {
        $cmd = Get-Command makensis.exe -ErrorAction SilentlyContinue
        if ($cmd) { $makensis = $cmd.Source }
    }
    if (-not $makensis) { throw 'makensis.exe not found. Install NSIS 3 from https://nsis.sourceforge.io' }

    if (-not (Test-Path $exe)) { throw 'The installer needs app\FineFontPreview.exe. Run build.ps1 with an -ExeMethod other than None first.' }

    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $setup) | Out-Null
    Push-Location $buildDir
    try {
        & $makensis ("/DAPP_VERSION=" + $Version) ("/DAPP_VERSION4=" + $version4) 'FineFontPreview.nsi'
        if ($LASTEXITCODE -ne 0) { throw 'Installer build failed.' }
    } finally {
        Pop-Location
    }
    Write-Host ('Installer: ' + $setup)
}

# ---------- 4. Release ZIP ----------
if ($Zip) {
    Write-Host ''
    Write-Host '== Release ZIP'
    $name    = 'FineFontPreview-v' + $Version
    $tmpRoot = Join-Path $root 'dist\tmp'
    $tmp     = Join-Path $tmpRoot $name
    $zipPath = Join-Path $root ('dist\' + $name + '.zip')

    if (Test-Path $tmpRoot) { Remove-Item $tmpRoot -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null

    foreach ($folder in @('app', 'build', 'installer')) {
        $src = Join-Path $root $folder
        if (Test-Path $src) { Copy-Item $src -Destination $tmp -Recurse -Force }
    }
    foreach ($file in @('README.md', 'LICENSE.txt', 'CHANGELOG.md', 'CONTRIBUTING.md', 'SECURITY.md', '.gitignore')) {
        $src = Join-Path $root $file
        if (Test-Path $src) { Copy-Item $src -Destination $tmp -Force }
    }

    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
    Compress-Archive -Path $tmp -DestinationPath $zipPath -Force
    Remove-Item $tmpRoot -Recurse -Force
    Write-Host ('ZIP: ' + $zipPath)
}

Write-Host ''
Write-Host 'Done.'
