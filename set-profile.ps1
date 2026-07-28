<#
  Set the worker model profile across all agent files.
  Usage: .\set-profile.ps1 [budget|balanced|max]
  Run from the kit directory (or a repo containing agents/).
#>
param([ValidateSet('budget','balanced','max')][string]$Profile = 'balanced')

$dir = if (Test-Path "$PSScriptRoot\agents") { "$PSScriptRoot\agents" }
       elseif (Test-Path ".\agents")        { ".\agents" }
       else { Write-Host "No agents/ directory found." -ForegroundColor Red; exit 1 }

$map = switch ($Profile) {
  'budget'   { @{ 'design-researcher'='haiku';  'signature-builder'='sonnet'; 'ui-implementer'='sonnet'
                  'design-critic'='sonnet'; 'a11y-auditor'='sonnet'; 'seo-auditor'='sonnet'; 'token-auditor'='haiku' } }
  'balanced' { @{ 'design-researcher'='sonnet'; 'signature-builder'='opus';   'ui-implementer'='sonnet'
                  'design-critic'='opus';   'a11y-auditor'='sonnet'; 'seo-auditor'='sonnet'; 'token-auditor'='haiku' } }
  'max'      { @{ 'design-researcher'='opus';   'signature-builder'='fable';  'ui-implementer'='opus'
                  'design-critic'='opus';   'a11y-auditor'='sonnet'; 'seo-auditor'='sonnet'; 'token-auditor'='haiku' } }
}

Write-Host "Applying '$Profile' profile to $dir"
foreach ($name in $map.Keys | Sort-Object) {
  $file = Join-Path $dir "$name.md"
  if (-not (Test-Path $file)) { Write-Host "  missing  $name.md" -ForegroundColor Yellow; continue }
  $lines = Get-Content $file
  for ($i = 0; $i -lt [Math]::Min(20, $lines.Count); $i++) {
    if ($lines[$i] -match '^model:') { $lines[$i] = "model: $($map[$name])" }
  }
  Set-Content -Path $file -Value $lines -Encoding UTF8
  Write-Host ("  {0,-20} {1}" -f $name, $map[$name])
}

Write-Host "`nLead model is set at launch, not here:"
if ($Profile -eq 'max') { Write-Host "  claude --model fable" } else { Write-Host "  claude --model opus" }
Write-Host "Run /reload-plugins or restart Claude Code to pick up agent changes."
