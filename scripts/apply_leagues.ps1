$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$playersPath = Join-Path $root "app\lib\data\players.dart"
$retagPath = Join-Path $PSScriptRoot "league_retag.txt"
$squadPath = Join-Path $PSScriptRoot "league_squads.txt"

function Normalize-Name([string]$name) {
  $n = $name.Trim().ToLowerInvariant()
  $n = [regex]::Replace($n, "[\u064B-\u065F\u0670\u0640]", "")
  $n = $n.Replace("أ", "ا").Replace("إ", "ا").Replace("آ", "ا")
  return $n
}

$euro = [System.Collections.Generic.HashSet[string]]::new([string[]]@(
  "epl","laliga","seriea","bund","ligue1","ered","ligapt","superlig","bel","sco"
))
$arab = [System.Collections.Generic.HashSet[string]]::new([string[]]@(
  "jor","spl","egy","botola","tun","alg","uae","qsl","irq","kwt","leb","syr","omn"
))

function Tags-ForLeague([string]$league) {
  $tags = New-Object System.Collections.Generic.List[string]
  $tags.Add("lg:$league")
  if ($euro.Contains($league)) {
    $tags.Add("europe")
    $tags.Add("world")
  } elseif ($arab.Contains($league)) {
    $tags.Add("arab")
  } else {
    $tags.Add("world")
  }
  return $tags
}

$dart = Get-Content -Raw -Encoding UTF8 $playersPath
$rx = [regex]"Player\(id: '(?<id>p\d+)', name: '(?<name>[^']+)', difficulty: '(?<diff>[^']+)', tags: \[(?<tags>[^\]]*)\]\)"
$matches = $rx.Matches($dart)

$byName = @{}
$maxId = 0
foreach ($m in $matches) {
  $idNum = [int]($m.Groups["id"].Value.Substring(1))
  if ($idNum -gt $maxId) { $maxId = $idNum }
  $key = Normalize-Name $m.Groups["name"].Value
  if (-not $byName.ContainsKey($key)) {
    $tagList = @()
    if ($m.Groups["tags"].Value.Trim().Length -gt 0) {
      $tagList = $m.Groups["tags"].Value.Split(",") | ForEach-Object { $_.Trim().Trim("'") } | Where-Object { $_ }
    }
    $byName[$key] = [pscustomobject]@{
      Id = $m.Groups["id"].Value
      Name = $m.Groups["name"].Value
      Diff = $m.Groups["diff"].Value
      Tags = [System.Collections.Generic.List[string]]::new()
      Full = $m.Value
    }
    foreach ($t in $tagList) { [void]$byName[$key].Tags.Add($t) }
  }
}

function Add-Tag($entry, [string]$tag) {
  if (-not $entry.Tags.Contains($tag)) { [void]$entry.Tags.Add($tag) }
}

$retagLines = Get-Content -Encoding UTF8 $retagPath
foreach ($line in $retagLines) {
  if ([string]::IsNullOrWhiteSpace($line) -or $line.StartsWith("#")) { continue }
  $parts = $line.Split("|")
  if ($parts.Length -lt 2) { continue }
  $key = Normalize-Name $parts[0]
  if (-not $byName.ContainsKey($key)) { continue }
  foreach ($league in $parts[1..($parts.Length - 1)]) {
    foreach ($tag in (Tags-ForLeague $league.Trim())) { Add-Tag $byName[$key] $tag }
  }
}

$added = 0
$merged = 0
$topupPath = Join-Path $PSScriptRoot "league_topup.txt"
$squadLines = @(Get-Content -Encoding UTF8 $squadPath)
if (Test-Path $topupPath) { $squadLines += Get-Content -Encoding UTF8 $topupPath }
foreach ($line in $squadLines) {
  if ([string]::IsNullOrWhiteSpace($line) -or $line.StartsWith("#")) { continue }
  $parts = $line.Split("|")
  if ($parts.Length -lt 3) { continue }
  $name = $parts[0].Trim()
  $diff = $parts[1].Trim()
  $league = $parts[2].Trim()
  if ($name -match "[A-Za-z]") { continue }
  $key = Normalize-Name $name
  $extra = Tags-ForLeague $league
  if ($byName.ContainsKey($key)) {
    foreach ($tag in $extra) { Add-Tag $byName[$key] $tag }
    $merged++
    continue
  }
  $maxId++
  $id = ("p{0:D3}" -f $maxId)
  $entry = [pscustomobject]@{
    Id = $id
    Name = $name
    Diff = $diff
    Tags = [System.Collections.Generic.List[string]]::new()
    Full = $null
  }
  foreach ($tag in $extra) { [void]$entry.Tags.Add($tag) }
  $byName[$key] = $entry
  $added++
}

foreach ($entry in $byName.Values) {
  $hasEuroLeague = $false
  foreach ($tag in @($entry.Tags)) {
    if ($tag.StartsWith("lg:") -and $euro.Contains($tag.Substring(3))) { $hasEuroLeague = $true }
  }
  if (-not $hasEuroLeague) {
    $entry.Tags.Remove("europe") | Out-Null
  }
}

$updated = $dart
foreach ($entry in $byName.Values) {
  if ($null -eq $entry.Full) { continue }
  $tagsLit = ($entry.Tags | ForEach-Object { "'$_'" }) -join ", "
  $newLine = "Player(id: '$($entry.Id)', name: '$($entry.Name)', difficulty: '$($entry.Diff)', tags: [$tagsLit])"
  if ($newLine -ne $entry.Full) {
    $updated = $updated.Replace($entry.Full, $newLine)
  }
}

$newLines = New-Object System.Collections.Generic.List[string]
foreach ($entry in $byName.Values) {
  if ($null -ne $entry.Full) { continue }
  $tagsLit = ($entry.Tags | ForEach-Object { "'$_'" }) -join ", "
  $newLines.Add("  Player(id: '$($entry.Id)', name: '$($entry.Name)', difficulty: '$($entry.Diff)', tags: [$tagsLit]),")
}
if ($newLines.Count -gt 0) {
  $insert = ($newLines -join "`n") + "`n"
  $updated = [regex]::Replace($updated, "\];\s*$", "$insert];`n")
}

Set-Content -Path $playersPath -Value $updated -Encoding UTF8 -NoNewline
Write-Host "Retag/merge touches=$merged new=$added maxId=p$maxId"
