# One-shot driver — invokes Claude with a fixed kick-off message.
# Manual control via `claude` REPL is also fine; this is just a convenience.

param(
    [string]$Workspace = "workspace"
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

$kickoff = @"
Read CLAUDE.md and docs/PIPELINE.md, then execute the 7-stage pipeline on $Workspace.
At each Codex step, write a status line BEFORE calling codex exec, and verify the
JSON result after. Stop and ask me if any verification check fails.
"@

claude --print $kickoff
