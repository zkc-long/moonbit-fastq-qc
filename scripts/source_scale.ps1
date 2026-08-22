$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$files = Get-ChildItem -Path $root -Recurse -File -Include *.mbt,*.c,*.h |
  Where-Object { $_.FullName -notmatch '\\(_build|\.worktrees)\\' }
$groups = [ordered]@{
  production_moonbit = 0
  test_moonbit = 0
  project_native = 0
  third_party_native = 0
}
foreach ($file in $files) {
  $lines = (Get-Content -LiteralPath $file.FullName | Where-Object { $_.Trim().Length -gt 0 }).Count
  $relative = $file.FullName.Substring($root.Length + 1)
  if ($relative -like 'native\gzip\*') {
    $groups.third_party_native += $lines
  } elseif ($file.Extension -in '.c','.h') {
    $groups.project_native += $lines
  } elseif ($file.Name -match 'test|wbtest|blackbox') {
    $groups.test_moonbit += $lines
  } else {
    $groups.production_moonbit += $lines
  }
}
$groups.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }
"moonbit_total=$($groups.production_moonbit + $groups.test_moonbit)"
"project_owned_total=$($groups.production_moonbit + $groups.test_moonbit + $groups.project_native)"
