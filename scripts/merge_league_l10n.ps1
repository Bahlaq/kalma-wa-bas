$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$catalogPath = Join-Path $root "app\assets\l10n\catalog.json"
$fragPath = Join-Path $PSScriptRoot "league_l10n_fragment.json"
$cat = Get-Content -Raw -Encoding UTF8 $catalogPath
if ($cat -match '"leagueTitle"') {
  Write-Host "league keys already present"
  exit 0
}
$frag = (Get-Content -Raw -Encoding UTF8 $fragPath).Trim()
$trimmed = $cat.TrimEnd()
$last = $trimmed.LastIndexOf("}")
if ($last -lt 0) { throw "no closing brace" }
$head = $trimmed.Substring(0, $last).TrimEnd()
$updated = $head + ",`n" + $frag + "`n}`n"
Set-Content -Path $catalogPath -Value $updated -Encoding UTF8 -NoNewline
$null = $updated | ConvertFrom-Json
Write-Host "catalog json ok"
