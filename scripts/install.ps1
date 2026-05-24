# LiuAgent install script — Windows / PowerShell
# Symlinks custom skills into ~/.claude/skills/ and chains PaperOrchestra skills

$ErrorActionPreference = "Stop"

$SkillsDst = Join-Path $env:USERPROFILE ".claude\skills"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$LocalSkills = Join-Path $ProjectRoot "skills"

if (-not (Test-Path $SkillsDst)) {
    New-Item -ItemType Directory -Path $SkillsDst -Force | Out-Null
}

Write-Host "[1/3] Linking LiuAgent custom skills..." -ForegroundColor Cyan

$CustomSkills = @(
    "pdf-research-extractor",
    "experiment-designer",
    "bci-model-builder",
    "academic-language-sanitizer",
    "latex-paper-assembler",
    "auto-rebuttal"
)

foreach ($s in $CustomSkills) {
    $src = Join-Path $LocalSkills $s
    $dst = Join-Path $SkillsDst $s
    if (Test-Path $dst) {
        Write-Host "  - $s (exists, skipping)" -ForegroundColor DarkGray
        continue
    }
    try {
        New-Item -ItemType SymbolicLink -Path $dst -Target $src -ErrorAction Stop | Out-Null
        Write-Host "  + $s (symlink)" -ForegroundColor Green
    } catch {
        Write-Host "  ! symlink failed (need admin), falling back to copy: $s" -ForegroundColor Yellow
        Copy-Item -Recurse $src $dst
    }
}

Write-Host "[2/3] Linking PaperOrchestra upstream skills (if present)..." -ForegroundColor Cyan
$POroot = Join-Path $env:USERPROFILE "paper-orchestra\skills"
if (Test-Path $POroot) {
    $UpstreamSkills = @(
        "paper-orchestra","outline-agent","plotting-agent",
        "literature-review-agent","section-writing-agent",
        "content-refinement-agent","paper-writing-bench",
        "paper-autoraters","agent-research-aggregator"
    )
    foreach ($s in $UpstreamSkills) {
        $src = Join-Path $POroot $s
        $dst = Join-Path $SkillsDst $s
        if (-not (Test-Path $src)) { continue }
        if (Test-Path $dst) { continue }
        try {
            New-Item -ItemType SymbolicLink -Path $dst -Target $src | Out-Null
            Write-Host "  + $s" -ForegroundColor Green
        } catch {
            Copy-Item -Recurse $src $dst
            Write-Host "  + $s (copy)" -ForegroundColor Yellow
        }
    }
} else {
    Write-Host "  ! PaperOrchestra not found at $POroot — clone it:" -ForegroundColor Yellow
    Write-Host "    git clone https://github.com/Ar9av/PaperOrchestra `$env:USERPROFILE\paper-orchestra" -ForegroundColor Yellow
}

Write-Host "[3/3] Checking Python deps..." -ForegroundColor Cyan
$deps = @("marker-pdf","pymupdf","torch","torchmetrics","matplotlib","pyyaml")
foreach ($d in $deps) {
    $check = pip show $d 2>$null
    if (-not $check) {
        Write-Host "  ! missing: $d  (pip install $d)" -ForegroundColor Yellow
    } else {
        Write-Host "  ok $d" -ForegroundColor Green
    }
}

Write-Host "`nDone. Launch with: cd $ProjectRoot ; claude" -ForegroundColor Cyan
