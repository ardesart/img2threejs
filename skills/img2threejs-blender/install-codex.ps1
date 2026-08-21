[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$skillRoot = (Resolve-Path $PSScriptRoot).Path
$repoRoot = (Resolve-Path (Join-Path $skillRoot '..\..')).Path
$codexSkills = Join-Path $HOME '.codex\skills'

function Ensure-Directory {
    param([Parameter(Mandatory)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -ItemType Directory -Path $Path -Force | Out-Null
    }
}

function Ensure-Junction {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$Target
    )

    if (Test-Path -LiteralPath $Path) {
        $item = Get-Item -LiteralPath $Path -Force
        $resolvedTarget = $null
        try {
            if ($item.Target) {
                $resolvedTarget = (Resolve-Path -LiteralPath $item.Target).Path
            }
        } catch {}

        if ($item.LinkType -eq 'Junction' -and $resolvedTarget -eq (Resolve-Path -LiteralPath $Target).Path) {
            Write-Host "[OK] Already installed: $Path -> $Target"
            return
        }

        throw "Destination already exists and is not the expected junction: $Path`nMove or remove it manually, then run this installer again."
    }

    New-Item -ItemType Junction -Path $Path -Target $Target | Out-Null
    Write-Host "[OK] Installed: $Path -> $Target"
}

Ensure-Directory -Path $codexSkills

# Canonical upstream skill checkout. This keeps the full forge/grimoire tree available.
Ensure-Junction -Path (Join-Path $codexSkills 'img2threejs') -Target $repoRoot

# Blender-specific adapter skill.
Ensure-Junction -Path (Join-Path $codexSkills 'img2threejs-blender') -Target $skillRoot

Write-Host ''
Write-Host 'img2threejs + img2threejs-blender are installed for Codex.'
Write-Host 'Restart Codex if it was already running.'
Write-Host ''
Write-Host 'Example invocation:'
Write-Host '/img2threejs-blender Reconstruct this reference as an editable Blender 5.2 LTS model.'
