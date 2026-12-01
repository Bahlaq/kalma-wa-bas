$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$playersText = [IO.File]::ReadAllText((Join-Path $root "app\lib\data\players.dart"))
$profText = [IO.File]::ReadAllText((Join-Path $root "app\lib\data\player_profiles.dart"))
$players = @{}
$rxP = [regex]"Player\(id: '([^']+)', name: '((?:\\'|[^'])*)', difficulty: '([^']+)', tags: \[([^\]]*)\]\)"
foreach ($m in $rxP.Matches($playersText)) {
  $tags = @()
  foreach ($part in $m.Groups[4].Value.Split(",")) {
    $t = $part.Trim().Trim("'")
    if ($t) { $tags += $t }
  }
  $players[$m.Groups[1].Value] = @{ d = $m.Groups[3].Value; tags = $tags; name = $m.Groups[2].Value }
}
$rxF = [regex]"'(?<id>p\d+)': PlayerProfile\(countryCode: '[^']*', countryName: '(?<country>(?:\\'|[^'])*)', clubs: \[(?<clubs>[^\]]*)\]\)"
$people = @()
foreach ($m in $rxF.Matches($profText)) {
  $id = $m.Groups["id"].Value
  if (-not $players.ContainsKey($id)) { continue }
  $clubs = @()
  foreach ($part in $m.Groups["clubs"].Value.Split(",")) {
    $c = $part.Trim().Trim("'")
    if ($c) { $clubs += $c }
  }
  if ($clubs.Count -eq 0) { continue }
  $people += [pscustomobject]@{
    id = $id
    name = $players[$id].name
    d = $players[$id].d
    tags = $players[$id].tags
    country = $m.Groups["country"].Value
    clubs = $clubs
  }
}
function Common($four) {
  $set = New-Object System.Collections.Generic.HashSet[string]
  foreach ($c in $four[0].clubs) { [void]$set.Add($c) }
  foreach ($p in $four | Select-Object -Skip 1) {
    $next = New-Object System.Collections.Generic.HashSet[string]
    foreach ($c in $p.clubs) { if ($set.Contains($c)) { [void]$next.Add($c) } }
    $set = $next
  }
  return $set.Count
}
function Count-Link($list, $level) {
  $countries = 0
  $groups = $list | Group-Object country
  foreach ($g in $groups) {
    if ($g.Count -lt 4) { continue }
    $arr = @($g.Group)
    for ($i = 0; $i + 4 -le $arr.Count -and $i -lt 12; $i += 4) {
      $four = $arr[$i..($i+3)]
      $countries++
    }
  }
  $clubs = 0
  $byClub = @{}
  foreach ($p in $list) {
    foreach ($c in ($p.clubs | Select-Object -Unique)) {
      if (-not $byClub.ContainsKey($c)) { $byClub[$c] = @() }
      $byClub[$c] += $p
    }
  }
  foreach ($c in $byClub.Keys) {
    $source = @($byClub[$c])
    if ($level -eq "hard") { $source = @($source | Where-Object { $_.clubs.Count -ge 3 }) }
    if ($source.Count -lt 4) { continue }
    for ($i = 0; $i + 4 -le $source.Count -and $i -lt 8; $i += 4) {
      $four = $source[$i..($i+3)]
      if ((Common $four) -eq 1) { $clubs++ }
    }
  }
  $main = switch ($level) {
    "easy" { $countries }
    "hard" { $clubs }
    default { $countries + $clubs }
  }
  if ($main -ge 4) { return $main }
  return ($countries + $clubs)
}
"profiles=$($people.Count)"
foreach ($scope in @("all","arab","europe","world")) {
  foreach ($level in @("all","easy","medium","hard")) {
    $list = @($people | Where-Object {
      ($level -eq "all" -or $_.d -eq $level) -and ($scope -eq "all" -or ($_.tags -contains $scope))
    })
    if ($level -ne "all" -and $list.Count -lt 8) {
      $list = @($people | Where-Object { $scope -eq "all" -or ($_.tags -contains $scope) })
    }
    $career = @($list | Where-Object { $_.clubs.Count -ge 1 }).Count
    $link = Count-Link $list $level
    $flag = ""
    if ($link -lt 4 -or $career -lt 4) { $flag = " SHORT" }
    Write-Host "$scope/$level people=$($list.Count) link=$link career=$career$flag"
  }
}
