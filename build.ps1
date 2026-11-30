
# ============================================================
# Brick Breaker - Build Script
# NASM x86-64 + MinGW-w64
# ============================================================

$ErrorActionPreference = "Stop"

# Project directories
$ProjectDir = $PSScriptRoot
$SourceDir  = Join-Path $ProjectDir "src"
$BuildDir   = Join-Path $ProjectDir "build"

# Toolchain
$NASM = "nasm"
$GCC  = "gcc"

# Executable
$Executable = Join-Path $BuildDir "BrickBreaker.exe"

Write-Host ""
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "       BRICK BREAKER BUILD        " -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# ------------------------------------------------------------
# 1. Check tools
# ------------------------------------------------------------

if (-not (Get-Command $NASM -ErrorAction SilentlyContinue)) {
    Write-Host "[ERROR] NASM not found." -ForegroundColor Red
    exit 1
}

if (-not (Get-Command $GCC -ErrorAction SilentlyContinue)) {
    Write-Host "[ERROR] GCC not found." -ForegroundColor Red
    exit 1
}

# ------------------------------------------------------------
# 2. Check directories
# ------------------------------------------------------------

if (-not (Test-Path $SourceDir)) {
    Write-Host "[ERROR] Source directory not found." -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $BuildDir)) {
    New-Item -ItemType Directory -Path $BuildDir | Out-Null
}

# ------------------------------------------------------------
# 3. Find source files
# ------------------------------------------------------------

$AssemblyFiles = @(Get-ChildItem -Path $SourceDir -Filter "*.asm" -Recurse)

if ($AssemblyFiles.Count -eq 0) {
    Write-Host "[ERROR] No ASM files found." -ForegroundColor Red
    exit 1
}

Write-Host "[INFO] Found $($AssemblyFiles.Count) ASM files." -ForegroundColor Cyan
Write-Host ""

# ------------------------------------------------------------
# 4. Clean previous object files
# ------------------------------------------------------------

Get-ChildItem -Path $BuildDir -Filter "*.obj" -Recurse |
    Remove-Item -Force

# ------------------------------------------------------------
# 5. Assemble source files
# ------------------------------------------------------------

$ObjectFiles = @()

foreach ($File in $AssemblyFiles) {

    $RelativePath = $File.FullName.Substring($SourceDir.Length + 1)

    $ObjectName = [IO.Path]::ChangeExtension($RelativePath, ".obj")

    $ObjectPath = Join-Path $BuildDir $ObjectName

    $ObjectDirectory = Split-Path $ObjectPath -Parent

    if (-not (Test-Path $ObjectDirectory)) {
        New-Item -ItemType Directory -Path $ObjectDirectory -Force | Out-Null
    }

    Write-Host "[ASM] $RelativePath" -ForegroundColor Yellow

    & $NASM -f win64 $File.FullName -o $ObjectPath

    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Assembly failed: $RelativePath" -ForegroundColor Red
        exit 1
    }

    $ObjectFiles += $ObjectPath
}

Write-Host ""
Write-Host "[SUCCESS] All ASM files assembled." -ForegroundColor Green

# ------------------------------------------------------------
# 6. Link object files
# ------------------------------------------------------------

Write-Host ""
Write-Host "[LINK] Linking executable..." -ForegroundColor Yellow

& $GCC -mwindows $ObjectFiles -o $Executable -lkernel32 -luser32 -lgdi32

if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Linking failed." -ForegroundColor Red
    exit 1
}

# ------------------------------------------------------------
# 7. Build completed
# ------------------------------------------------------------

Write-Host ""
Write-Host "==================================" -ForegroundColor Green
Write-Host "       BUILD SUCCESSFUL           " -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Green

Write-Host ""
Write-Host "Executable: $Executable" -ForegroundColor Cyan
Write-Host ""