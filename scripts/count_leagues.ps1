$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$path = Join-Path $root "app\lib\data\players.dart"
$rx = [regex]"difficulty: '(?<d>[^']+)', tags: \[(?<t>[^\]]*)\]"
$buckets = @{}
foreach ($m in $rx.Matches((Get-Content -Raw -Encoding UTF8 $path))) {
  $diff = $m.Groups["d"].Value
  $tags = $m.Groups["t"].Value
  foreach ($tag in ($tags -split ",")) {
    $tag = $tag.Trim().Trim("'")
    if (-not $tag.StartsWith("lg:")) { continue }
    $k = "$tag|$diff"
    if (-not $buckets.ContainsKey($k)) { $buckets[$k] = 0 }
    $buckets[$k]++
  }
}
$leagues = @("jor","spl","egy","botola","tun","alg","uae","qsl","irq","kwt","leb","syr","omn","epl","laliga","seriea","bund","ligue1","ered","ligapt","superlig","bel","sco","bra","arg","ligamx","mls","jleague","kleague","csl","psl","npfl","aleague")
$short = @()
foreach ($lg in $leagues) {
  foreach ($d in @("easy","medium","hard")) {
    $k = "lg:${lg}|$d"
    $n = 0
    if ($buckets.ContainsKey($k)) { $n = $buckets[$k] }
    if ($n -lt 4) { $short += "$lg $d = $n" }
  }
}
if ($short.Count -eq 0) { Write-Host "all leagues have >= 4 per level" }
else { $short | ForEach-Object { Write-Host $_ } }
$text = Get-Content -Raw -Encoding UTF8 $path
$eu = ([regex]::Matches($text, "'europe'")).Count
$players = ([regex]::Matches($text, "Player\(id:")).Count
Write-Host "europeTagHits=$eu players=$players"
