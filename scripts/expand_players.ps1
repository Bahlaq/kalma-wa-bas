$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$playersPath = Join-Path $root "app\lib\data\players.dart"
$expansionPath = if ($args.Count -gt 0) { $args[0] } else { Join-Path $PSScriptRoot "players_expansion.json" }
if (-not [System.IO.Path]::IsPathRooted($expansionPath)) {
  $expansionPath = Join-Path $root $expansionPath
}

function Normalize-Name([string]$name) {
  $n = $name.Trim().ToLowerInvariant()
  $n = [regex]::Replace($n, "[\u064B-\u065F\u0670\u0640]", "")
  $n = $n.Replace("أ", "ا").Replace("إ", "ا").Replace("آ", "ا")
  return $n
}

$dart = Get-Content -Raw -Encoding UTF8 $playersPath
$existing = [regex]::Matches($dart, "name: '([^']+)'") | ForEach-Object { Normalize-Name $_.Groups[1].Value }
$seen = [System.Collections.Generic.HashSet[string]]::new([string[]]$existing)

$idMatches = [regex]::Matches($dart, "id: 'p(\d+)'")
$maxId = 0
foreach ($m in $idMatches) {
  $n = [int]$m.Groups[1].Value
  if ($n -gt $maxId) { $maxId = $n }
}

$expansion = Get-Content -Raw -Encoding UTF8 $expansionPath | ConvertFrom-Json
$added = @()
foreach ($p in $expansion) {
  $key = Normalize-Name $p.name
  if ([string]::IsNullOrWhiteSpace($key)) { continue }
  if (-not $seen.Add($key)) { continue }
  $maxId++
  $id = ("p{0:D3}" -f $maxId)
  $tags = ($p.tags | ForEach-Object { "'$_'" }) -join ", "
  $added += "  Player(id: '$id', name: '$($p.name)', difficulty: '$($p.difficulty)', tags: [$tags]),"
}

if ($added.Count -eq 0) {
  Write-Host "No new players to add."
  exit 0
}

if ($dart -notmatch "\];\s*$") {
  throw "players.dart does not end with ];"
}

$insert = ($added -join "`n") + "`n"
$updated = [regex]::Replace($dart, "\];\s*$", "$insert];`n")
Set-Content -Path $playersPath -Value $updated -Encoding UTF8 -NoNewline

$byDiff = $added | ForEach-Object {
  if ($_ -match "difficulty: '(easy|medium|hard)'") { $matches[1] }
} | Group-Object | ForEach-Object { "$($_.Name)=$($_.Count)" }

Write-Host ("Added {0} players (max id p{1:D3}). {2}" -f $added.Count, $maxId, ($byDiff -join ", "))
