$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$catalogPath = Join-Path $root "app\assets\l10n\catalog.json"
$fragPath = Join-Path $PSScriptRoot "party_l10n_fragment.json"
$cat = Get-Content -Raw -Encoding UTF8 $catalogPath
if ($cat -match '"kalmaRulesTitle"') { Write-Host "already"; exit 0 }
$langs = @("ar","en","es","fr","de","it","pt","tr","ru","zh","ja","ko","nl","pl")
$raw = Get-Content -Raw -Encoding UTF8 $fragPath
$obj = ("{`n" + $raw + "`n}") | ConvertFrom-Json
$sb = New-Object System.Text.StringBuilder
$first = $true
foreach ($prop in $obj.PSObject.Properties) {
  if (-not $first) { [void]$sb.AppendLine(",") }
  $first = $false
  $en = [string]$prop.Value.en
  $ar = [string]$prop.Value.ar
  [void]$sb.Append('"' + $prop.Name + '": {')
  $i = 0
  foreach ($lang in $langs) {
    if ($i -gt 0) { [void]$sb.Append(",") }
    $val = $en
    if ($lang -eq "ar") { $val = $ar }
    $val = $val.Replace("\", "\\").Replace('"', '\"')
    [void]$sb.Append('"' + $lang + '":"' + $val + '"')
    $i++
  }
  [void]$sb.Append("}")
}
$trimmed = $cat.TrimEnd()
$last = $trimmed.LastIndexOf("}")
$head = $trimmed.Substring(0, $last).TrimEnd()
$updated = $head + ",`n" + $sb.ToString() + "`n}`n"
[System.IO.File]::WriteAllText($catalogPath, $updated, [System.Text.UTF8Encoding]::new($false))
$null = $updated | ConvertFrom-Json
Write-Host "party l10n ok"
