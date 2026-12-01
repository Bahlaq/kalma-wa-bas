$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$playersPath = Join-Path $root "app\lib\data\players.dart"
$wikiPath = Join-Path $PSScriptRoot "wiki_players.tsv"

function Normalize-Name([string]$name) {
  $n = $name.Trim().ToLowerInvariant()
  $n = [regex]::Replace($n, "[\u064B-\u065F\u0670\u0640]", "")
  $alef = [char]0x0627
  $n = $n.Replace([char]0x0623, $alef).Replace([char]0x0625, $alef).Replace([char]0x0622, $alef)
  $n = [regex]::Replace($n, "\s+", " ")
  return $n
}

function Escape-Dart([string]$s) {
  return $s.Replace("\", "\\").Replace("'", "\'")
}

$rankName = @("easy", "medium", "hard")
$dart = [System.IO.File]::ReadAllText($playersPath)
$rx = [regex]"Player\(id: '(?<id>p\d+)', name: '(?<name>(?:\\'|[^'])*)', difficulty: '(?<diff>[^']+)', tags: \[(?<tags>[^\]]*)\]\)"
$byName = @{}
$maxId = 0
$ordered = New-Object System.Collections.Generic.List[object]
foreach ($m in $rx.Matches($dart)) {
  $id = $m.Groups["id"].Value
  $num = [int]$id.Substring(1)
  if ($num -gt $maxId) { $maxId = $num }
  $name = $m.Groups["name"].Value.Replace("\'", "'")
  $key = Normalize-Name $name
  $tags = New-Object System.Collections.Generic.List[string]
  if ($m.Groups["tags"].Value.Trim()) {
    foreach ($t in ($m.Groups["tags"].Value.Split(","))) {
      $clean = $t.Trim().Trim("'")
      if ($clean -and -not $tags.Contains($clean)) { $tags.Add($clean) }
    }
  }
  if ($byName.ContainsKey($key)) { continue }
  $entry = [pscustomobject]@{
    Id = $id
    Name = $name
    Diff = $m.Groups["diff"].Value
    Tags = $tags
    Existing = $true
  }
  $byName[$key] = $entry
  $ordered.Add($entry)
}

$added = 0
$merged = 0
foreach ($line in [System.IO.File]::ReadAllLines($wikiPath)) {
  if ([string]::IsNullOrWhiteSpace($line)) { continue }
  $p = $line.Split("`t")
  if ($p.Length -lt 3) { continue }
  $name = $p[0].Trim()
  if ($name.Length -lt 4 -or $name.Length -gt 48) { continue }
  if ($name -match "['\\]") { continue }
  if ($name -match "^\u0644\u0627\u0639\u0628|\u062d\u0633\u0628|\u0643\u0631\u0629 \u0627\u0644\u0642\u062f\u0645|\u0645\u0648\u0627\u0644\u064a\u062f") { continue }
  $key = Normalize-Name $name
  $rank = [int]$p[1]
  if ($rank -lt 0 -or $rank -gt 2) { $rank = 2 }
  $tags = @($p[2].Split(",") | Where-Object { $_ })
  if ($byName.ContainsKey($key)) {
    $entry = $byName[$key]
    foreach ($t in $tags) { if (-not $entry.Tags.Contains($t)) { $entry.Tags.Add($t) } }
    $merged++
    continue
  }
  $maxId++
  $entry = [pscustomobject]@{
    Id = ("p{0}" -f $maxId)
    Name = $name
    Diff = $rankName[$rank]
    Tags = [System.Collections.Generic.List[string]]::new()
    Existing = $false
  }
  foreach ($t in $tags) { if (-not $entry.Tags.Contains($t)) { $entry.Tags.Add($t) } }
  $byName[$key] = $entry
  $ordered.Add($entry)
  $added++
}

$marker = "final List<Player> builtinPlayers = ["
$idx = $dart.IndexOf($marker)
if ($idx -lt 0) { throw "players.dart missing builtinPlayers" }
$header = $dart.Substring(0, $idx)

$sb = New-Object System.Text.StringBuilder
[void]$sb.Append($header)
[void]$sb.AppendLine($marker)
foreach ($entry in $ordered) {
  $tagsLit = ($entry.Tags | ForEach-Object { "'" + (Escape-Dart $_) + "'" }) -join ", "
  $name = Escape-Dart $entry.Name
  [void]$sb.AppendLine("  Player(id: '$($entry.Id)', name: '$name', difficulty: '$($entry.Diff)', tags: [$tagsLit]),")
}
[void]$sb.AppendLine("];")
[System.IO.File]::WriteAllText($playersPath, $sb.ToString(), [System.Text.UTF8Encoding]::new($false))
Write-Host "merged=$merged added=$added total=$($ordered.Count) max=$maxId"
