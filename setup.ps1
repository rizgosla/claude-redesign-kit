<#
  Prepares a target repo for /redesign. Run from inside the repo you want to redesign.
  The plugin supplies the agents and commands; this only places the two project-level
  files a plugin cannot provide, then reports what is still missing.
#>

$kit    = Split-Path -Parent $MyInvocation.MyCommand.Path
$target = Get-Location

if ($kit -eq $target.Path) {
  Write-Host "Run this from inside the repo you want to redesign, not from the kit." -ForegroundColor Red
  exit 1
}

function Copy-IfMissing($src, $dst) {
  if (Test-Path $dst) { Write-Host "  skip (exists)  $(Split-Path -Leaf $dst)" }
  else { Copy-Item $src $dst; Write-Host "  added          $(Split-Path -Leaf $dst)" -ForegroundColor Green }
}

Write-Host "Preparing $target`n"
Copy-IfMissing "$kit\CLAUDE.md"          "$target\CLAUDE.md"
Copy-IfMissing "$kit\BRIEF.template.md"  "$target\BRIEF.md"

if (-not (Test-Path "$target\.gitignore") -or
    -not (Select-String -Path "$target\.gitignore" -Pattern '^\.redesign/$' -Quiet)) {
  Add-Content "$target\.gitignore" ".redesign/"
  Write-Host "  added          .redesign/ to .gitignore" -ForegroundColor Green
}

Write-Host "`n-- Preflight ------------------------------------------------"
$fail = 0
function Note($tag, $msg, $color) { Write-Host ("  {0,-4} {1}" -f $tag, $msg) -ForegroundColor $color }

if ($env:CLAUDE_CODE_SUBAGENT_MODEL) {
  Note "FAIL" "CLAUDE_CODE_SUBAGENT_MODEL is set to '$env:CLAUDE_CODE_SUBAGENT_MODEL'." Red
  Note ""     "It silently overrides every agent's model. Remove it." Red
  $fail = 1
} else { Note "ok" "CLAUDE_CODE_SUBAGENT_MODEL is unset" Green }

if (Select-String -Path "$target\CLAUDE.md" -Pattern '^\- \*\*Repo:\*\* `<' -Quiet) {
  Note "TODO" "CLAUDE.md Project block still has placeholders" Yellow; $fail = 1
} else { Note "ok" "CLAUDE.md Project block filled" Green }

if (Select-String -Path "$target\BRIEF.md" -Pattern '^# BRIEF . <Client' -Quiet) {
  Note "TODO" "BRIEF.md is still the template - your biggest lever on quality" Yellow; $fail = 1
} else { Note "ok" "BRIEF.md filled" Green }

if (Get-Command npx -ErrorAction SilentlyContinue) {
  Note "ok" "npx present (Playwright fetches on first use)" Green
} else {
  Note "FAIL" "npx not found - the browser auditors cannot run" Red; $fail = 1
}

Note "note" "Install the plugin inside Claude: /plugin marketplace add <owner>/claude-redesign-kit" Cyan
Write-Host "-------------------------------------------------------------"

if ($fail -eq 0) {
  Write-Host "`nReady:" -ForegroundColor Green
  Write-Host "  .\set-profile.ps1 balanced"
  Write-Host "  claude --model opus"
  Write-Host "  /redesign <brief keywords>"
} else {
  Write-Host "`nResolve the items above, then re-run this script." -ForegroundColor Yellow
}
