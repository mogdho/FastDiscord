<#
Builds Fast Discord's Windows installer on Windows, into target\dist\discord.

  powershell -ExecutionPolicy Bypass -File scripts\build-windows-installer.ps1

It needs the tools in docs/building.md#windows, and Python 3.11 or newer. Inno
Setup, which makes the installer, is downloaded into .local on the first run.
Like scripts/build-windows, its Linux counterpart, it leaves this computer's
folder names out of the program.
#>
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$target = 'x86_64-pc-windows-msvc'
Set-Location $root

# Native programs only set an exit code; stop on a failed one.
function Invoke-Checked([string]$what, [scriptblock]$command) {
    & $command
    if ($LASTEXITCODE -ne 0) { throw "$what failed (exit code $LASTEXITCODE)" }
}

# --- Tools
if (-not (Get-Command cl.exe -ErrorAction SilentlyContinue)) {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (-not (Test-Path $vswhere)) { throw 'Install Visual Studio Build Tools with "Desktop development with C++".' }
    $vs = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    if (-not $vs) { throw 'Visual Studio Build Tools lacks "Desktop development with C++".' }
    # Take on the environment vcvars64 sets.
    cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul 2>nul && set" | ForEach-Object {
        $name, $value = $_ -split '=', 2
        if ($name -and $value) { Set-Item -Path "Env:$name" -Value $value }
    }
}
foreach ($folder in "$env:ProgramFiles\LLVM\bin", "$env:LOCALAPPDATA\bin\NASM", "$env:ProgramFiles\NASM") {
    if (Test-Path $folder) { $env:Path = "$folder;$env:Path" }
}
foreach ($tool in 'cargo', 'clang-cl', 'lld-link', 'nasm', 'python', 'git') {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "$tool isn't on PATH; see docs/building.md#windows."
    }
}
if (-not $env:LIBCLANG_PATH) { $env:LIBCLANG_PATH = Split-Path -Parent (Get-Command clang-cl).Source }

# --- Flags: scripts/release-env's, for a native build
$home_ = $env:USERPROFILE
$cargoHome = if ($env:CARGO_HOME) { $env:CARGO_HOME } else { "$home_\.cargo" }
# Widest first: rustc and Clang take the last mapping that matches.
$maps = "$home_=/home", "$cargoHome=/cargo", "$root=/yapfast"
if ($maps -match '\s') { throw "Build from a folder without spaces in its path: $root" }
# These replace .cargo/config.toml's, so the static C runtime is repeated.
$rust = @('-Ctarget-feature=+crt-static') + ($maps | ForEach-Object { "--remap-path-prefix=$_" })
$env:CARGO_ENCODED_RUSTFLAGS = $rust -join [char]0x1f
# FFmpeg and the camera shim build with clang-cl and the rest with cl, which
# tract-linalg's MASM assembly needs, so CC stays unset. Each compiler ignores
# the other's flag: cl's cuts these folders from the front of a path.
$c = (@($maps | ForEach-Object { "/clang:-ffile-prefix-map=$_" }) +
    @($root, $cargoHome, $home_ | ForEach-Object { "/d1trimfile:$_\" })) -join ' '
$env:CFLAGS_x86_64_pc_windows_msvc = $c
$env:CXXFLAGS_x86_64_pc_windows_msvc = $c
# A release's own build, not a development one (src/build_info.rs).
$env:YAPFAST_RELEASE = '1'

# --- Build and package
Invoke-Checked 'The build' {
    cargo build --locked --release --target $target --no-default-features --features 'desktop,discord'
}
# webrtc-sys's build unpacked libwebrtc, whose license goes into the package.
if (-not $env:LK_CUSTOM_WEBRTC) {
    $webrtc = Get-Item "$root\target\release\build\scratch\*\out\livekit_webrtc\livekit\*\win-x64-release" |
        Where-Object { Test-Path "$($_.FullName)\LICENSE.md" } |
        Sort-Object LastWriteTime | Select-Object -Last 1
    if (-not $webrtc) { throw "libwebrtc's license isn't in target\release\build\scratch" }
    $env:LK_CUSTOM_WEBRTC = $webrtc.FullName
}
$env:PYTHONDONTWRITEBYTECODE = '1'
$env:PYTHONUTF8 = '1'
Invoke-Checked 'Packaging' { python scripts\package-windows.py --flavour discord }
