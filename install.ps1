param(
    [switch]$Force
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$Source = Join-Path $RepoRoot "skill\banana-split"
$TargetSkillRoots = @(
    (Join-Path $env:USERPROFILE ".agents\skills"),
    (Join-Path $env:USERPROFILE ".claude\skills"),
    (Join-Path $env:USERPROFILE ".gemini\config\skills")
)

foreach ($root in $TargetSkillRoots) {
    if (-not (Test-Path $root)) {
        New-Item -ItemType Directory -Path $root -Force | Out-Null
    }
    $dst = Join-Path $root "banana-split"
    if (Test-Path $dst) {
        $item = Get-Item $dst -Force
        if ($item.LinkType) {
            Remove-Item $dst -Force
        } elseif ($Force) {
            Remove-Item $dst -Recurse -Force
        } else {
            Write-Warning "Skipping existing non-link directory (re-run with -Force to replace): $dst"
            continue
        }
    }
    New-Item -ItemType Junction -Path $dst -Target $Source | Out-Null
    Write-Host "Linked $dst -> $Source"
}
