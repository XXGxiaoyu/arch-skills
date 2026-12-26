<#
.SYNOPSIS
  Install arch-skills locally or directly from GitHub on Windows PowerShell.
.EXAMPLE
  irm https://raw.githubusercontent.com/XXGxiaoyu/arch-skills/main/install.ps1 | iex
  .\install.ps1 -Skill project-blueprint -Target project -Dir .
#>
[CmdletBinding()]
param(
  [switch]$All,
  [string[]]$Skill = @(),
  [ValidateSet("global", "project")]
  [string]$Target = "global",
  [string]$Dir = "",
  [switch]$List
)

$ErrorActionPreference = "Stop"
$RepoZipUrl = "https://github.com/XXGxiaoyu/arch-skills/archive/refs/heads/main.zip"

$InstallAll = $All.IsPresent -or ($Skill.Count -eq 0)

if ($Target -eq "global") {
  $DestRoot = Join-Path $HOME ".agents\skills"
} else {
  $BaseDir = if ([string]::IsNullOrWhiteSpace($Dir)) { (Get-Location).Path } else { $Dir }
  $DestRoot = Join-Path $BaseDir ".agents\skills"
}

$TempDir = $null
try {
  $SrcSkillsDir = $null
  if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot "skills"))) {
    $SrcSkillsDir = Join-Path $PSScriptRoot "skills"
  } else {
    $TempDir = Join-Path $env:TEMP ("arch-skills-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Force -Path $TempDir | Out-Null
    $ZipPath = Join-Path $TempDir "arch-skills.zip"
    Write-Host "Downloading arch-skills archive..."
    Invoke-WebRequest -Uri $RepoZipUrl -OutFile $ZipPath -UseBasicParsing
    Expand-Archive -Path $ZipPath -DestinationPath $TempDir -Force
    $Found = Get-ChildItem -Path $TempDir -Directory -Recurse -Filter "skills" |
      Where-Object { $_.Parent.Parent.FullName -eq $TempDir } |
      Select-Object -First 1
    if (-not $Found) {
      throw "Could not locate skills/ inside downloaded archive."
    }
    $SrcSkillsDir = $Found.FullName
  }

  $Available = Get-ChildItem -Path $SrcSkillsDir -Directory |
    Where-Object { Test-Path (Join-Path $_.FullName "SKILL.md") } |
    Select-Object -ExpandProperty Name |
    Sort-Object

  if ($List.IsPresent) {
    Write-Host "Available skills:"
    foreach ($s in $Available) {
      Write-Host "  - $s"
    }
    return
  }

  $ToInstall = if ($InstallAll) { $Available } else { $Skill }
  if (-not $ToInstall -or $ToInstall.Count -eq 0) {
    throw "No skills selected for installation."
  }

  New-Item -ItemType Directory -Force -Path $DestRoot | Out-Null

  foreach ($s in $ToInstall) {
    $SrcPath = Join-Path $SrcSkillsDir $s
    if (-not (Test-Path (Join-Path $SrcPath "SKILL.md"))) {
      throw "Unknown skill: $s. Available: $($Available -join ', ')"
    }
    $DestPath = Join-Path $DestRoot $s
    if (Test-Path $DestPath) {
      Remove-Item -Path $DestPath -Recurse -Force
    }
    Copy-Item -Path $SrcPath -Destination $DestPath -Recurse -Force
    Write-Host "[OK] Installed '$s' -> $DestPath"
  }

  Write-Host "Done. Installed $($ToInstall.Count) skill(s) into $DestRoot"
} finally {
  if ($TempDir -and (Test-Path $TempDir)) {
    Remove-Item -Path $TempDir -Recurse -Force -ErrorAction SilentlyContinue
  }
}
