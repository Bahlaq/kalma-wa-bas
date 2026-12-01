$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$root = $PSScriptRoot
$sourcesPath = Join-Path $root "wiki_sources.tsv"
$outPath = Join-Path $root "wiki_players.tsv"
$donePath = Join-Path $root "wiki_fetch_done.txt"
$headers = @{
  "User-Agent" = "KalmaWaBas/1.0 (football party game; https://github.com/Bahlaq/kalma-wa-bas)"
  "Accept" = "application/json"
}

function Normalize-Name([string]$name) {
  $n = $name.Trim().ToLowerInvariant()
  $n = [regex]::Replace($n, "[\u064B-\u065F\u0670\u0640]", "")
  $alef = [char]0x0627
  $n = $n.Replace([char]0x0623, $alef).Replace([char]0x0625, $alef).Replace([char]0x0622, $alef)
  $n = [regex]::Replace($n, "\s+", " ")
  return $n
}

function Clean-Title([string]$title) {
  $t = [regex]::Replace($title, "\s*\([^)]*\)", " ")
  $t = [regex]::Replace($t, "\s+", " ").Trim()
  return $t
}

$script:SkipRx = [regex]'\u0642\u0627\u0626\u0645\u0629|\u0645\u0646\u062a\u062e\u0628|\u0646\u0627\u062f\u064a |\u0645\u0648\u0633\u0645|\u062a\u0635\u0641\u064a\u0627\u062a|\u0643\u0623\u0633 |\u0628\u0637\u0648\u0644\u0629|\u0645\u0628\u0627\u0631\u064a\u0627\u062a|\u0647\u062f\u0627\u0641|\u0642\u0627\u0644\u0628|\u0645\u0644\u0641:|\u062a\u0635\u0646\u064a\u0641:|\u062f\u0648\u0631\u064a '

function Skip-Title([string]$title) {
  return $script:SkipRx.IsMatch($title)
}

$players = @{}
if (Test-Path $outPath) {
  foreach ($line in (Get-Content -Encoding UTF8 $outPath)) {
    if ([string]::IsNullOrWhiteSpace($line)) { continue }
    $p = $line.Split("`t")
    if ($p.Length -lt 3) { continue }
    $key = Normalize-Name $p[0]
    $players[$key] = [pscustomobject]@{
      Name = $p[0]
      Rank = [int]$p[1]
      Tags = [System.Collections.Generic.HashSet[string]]::new([string[]]($p[2].Split(",") | Where-Object { $_ }))
    }
  }
}
$done = @{}
if (Test-Path $donePath) {
  foreach ($line in (Get-Content -Encoding UTF8 $donePath)) {
    if ($line.Trim()) { $done[$line.Trim()] = $true }
  }
}

function Save-Players {
  $sb = New-Object System.Text.StringBuilder
  foreach ($entry in $players.Values) {
    $tags = (@($entry.Tags) | Sort-Object) -join ","
    [void]$sb.AppendLine("$($entry.Name)`t$($entry.Rank)`t$tags")
  }
  [System.IO.File]::WriteAllText($outPath, $sb.ToString(), [System.Text.UTF8Encoding]::new($false))
}

$sources = Get-Content -Encoding UTF8 $sourcesPath
foreach ($src in $sources) {
  if ([string]::IsNullOrWhiteSpace($src) -or $src.StartsWith("#")) { continue }
  $bits = $src.Split("`t")
  if ($bits.Length -lt 2) { continue }
  $title = $bits[0].Trim()
  $tags = @($bits[1].Split(",") | ForEach-Object { $_.Trim() } | Where-Object { $_ })
  if ($done.ContainsKey($title)) {
    Write-Host "skip $title"
    continue
  }
  Write-Host "fetch $title"
  $batch = New-Object System.Collections.Generic.List[object]
  $cont = $null
  $pages = 0
  $ok = $true
  do {
    $qs = "action=query&format=json&generator=categorymembers&gcmnamespace=0&gcmtype=page&gcmlimit=500&prop=info&gcmtitle=" + [uri]::EscapeDataString("تصنيف:$title")
    if ($cont) { $qs += "&gcmcontinue=" + [uri]::EscapeDataString($cont) }
    $uri = "https://ar.wikipedia.org/w/api.php?$qs"
    $resp = $null
    for ($try = 1; $try -le 4; $try++) {
      try {
        $resp = Invoke-RestMethod -Uri $uri -Headers $headers -TimeoutSec 60
        break
      } catch {
        Write-Host "  retry $try $($_.Exception.Message)"
        Start-Sleep -Seconds (2 * $try)
      }
    }
    if (-not $resp) { $ok = $false; break }
    if ($resp.error) {
      Write-Host "  api $($resp.error.code) $($resp.error.info)"
      $ok = $false
      break
    }
    if ($resp.query.pages) {
      foreach ($prop in $resp.query.pages.PSObject.Properties) {
        $page = $prop.Value
        if (-not $page.title) { continue }
        $batch.Add([pscustomobject]@{ Title = [string]$page.title; Length = [int]($page.length) })
      }
    }
    $pages++
    $cont = $null
    if ($resp.continue.gcmcontinue) { $cont = [string]$resp.continue.gcmcontinue }
    if ($pages -ge 80) { break }
    Start-Sleep -Milliseconds 120
  } while ($cont)

  if (-not $ok) { continue }
  if ($batch.Count -eq 0) {
    Write-Host "  empty"
    [System.IO.File]::AppendAllText($donePath, "$title`n", [System.Text.UTF8Encoding]::new($false))
    $done[$title] = $true
    continue
  }
  $sorted = $batch | Sort-Object Length -Descending
  $i = 0
  $added = 0
  foreach ($page in $sorted) {
    $i++
    if (Skip-Title $page.Title) { continue }
    $name = Clean-Title $page.Title
    if ($name.Length -lt 4) { continue }
    if ($name -notmatch "[\u0600-\u06FF]") { continue }
    $key = Normalize-Name $name
    if ([string]::IsNullOrWhiteSpace($key)) { continue }
    $pct = ($i - 1) / [double]$sorted.Count
    $rank = 2
    if ($pct -lt 0.18) { $rank = 0 } elseif ($pct -lt 0.55) { $rank = 1 }
    if (-not $players.ContainsKey($key)) {
      $players[$key] = [pscustomobject]@{
        Name = $name
        Rank = $rank
        Tags = [System.Collections.Generic.HashSet[string]]::new()
      }
      $added++
    } elseif ($rank -lt $players[$key].Rank) {
      $players[$key].Rank = $rank
    }
    foreach ($tag in $tags) { [void]$players[$key].Tags.Add($tag) }
  }
  Write-Host "  pages=$($batch.Count) new=$added total=$($players.Count)"
  Save-Players
  [System.IO.File]::AppendAllText($donePath, "$title`n", [System.Text.UTF8Encoding]::new($false))
  $done[$title] = $true
}

Save-Players
Write-Host "DONE $($players.Count)"
