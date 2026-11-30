# Ensures every key in catalog.json has every supported language.
# Missing values are filled from English so new strings appear in all langs.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$catalogPath = Join-Path $root "app\assets\l10n\catalog.json"
$langs = @("ar","en","es","fr","de","it","pt","tr","ru","zh","ja","ko","nl","pl")

$raw = Get-Content -Raw -Encoding UTF8 $catalogPath
$catalog = $raw | ConvertFrom-Json

$added = 0
$keys = @($catalog.PSObject.Properties.Name)
foreach ($key in $keys) {
  $entry = $catalog.$key
  $enVal = $entry.en
  if (-not $enVal) { $enVal = $key }
  foreach ($lang in $langs) {
    $prop = $entry.PSObject.Properties[$lang]
    if (-not $prop -or [string]::IsNullOrEmpty([string]$prop.Value)) {
      $entry | Add-Member -NotePropertyName $lang -NotePropertyValue $enVal -Force
      $added++
      Write-Host "Filled $key.$lang <- en"
    }
  }
}

$json = $catalog | ConvertTo-Json -Depth 6
[System.IO.File]::WriteAllText($catalogPath, $json, [System.Text.UTF8Encoding]::new($false))
Write-Host "Sync done. Auto-filled $added missing entries. Keys: $($keys.Count)"
