$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$text = Get-Content -Raw -Encoding UTF8 (Join-Path $root "app\lib\data\quiz_questions.dart")
$rx = [regex]"_q\('(?<id>[^']+)', '(?<d>[^']+)', '(?<tags>[^']+)'"
$items = @()
foreach ($m in $rx.Matches($text)) {
  $items += [pscustomobject]@{ id=$m.Groups['id'].Value; d=$m.Groups['d'].Value; tags=$m.Groups['tags'].Value.Split(',') }
}
"count=$($items.Count) unique=$(( $items.id | Select-Object -Unique ).Count)"
foreach ($scope in @('all','arab','europe','world')) {
  foreach ($level in @('all','easy','medium','hard')) {
    $n = @($items | Where-Object {
      ($level -eq 'all' -or $_.d -eq $level) -and ($scope -eq 'all' -or $_.tags -contains $scope)
    }).Count
    if ($n -lt 4) { Write-Host "SHORT $scope/$level = $n" }
  }
}
Write-Host "checked"
