param(
  [int]$Runs = 3,
  [string]$InputPath = '',
  [int]$Reads = 10000
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Set-Location $root
$benchmarkDir = Join-Path $root '_build\benchmark'
New-Item -ItemType Directory -Force -Path $benchmarkDir | Out-Null
if ([string]::IsNullOrEmpty($InputPath)) {
  $InputPath = '_build/benchmark/generated.fastq'
  $lines = [System.Collections.Generic.List[string]]::new()
  for ($index = 1; $index -le $Reads; $index++) {
    $sequence = if ($index % 3 -eq 0) { 'ACGTACGTNN' } elseif ($index % 2 -eq 0) { 'GGGGCCCCAA' } else { 'TTTTAAAACC' }
    $lines.Add("@benchmark-$index")
    $lines.Add($sequence)
    $lines.Add('+')
    $lines.Add('IIIIIIIIII')
  }
  Set-Content -LiteralPath $InputPath -Value $lines -Encoding ASCII
}
$bytes = (Get-Item -LiteralPath $InputPath).Length
$records = 0
for ($run = 1; $run -le $Runs; $run++) {
  $json = "_build/benchmark/report-$run.json"
  New-Item -ItemType Directory -Force -Path (Split-Path $json) | Out-Null
  $watch = [System.Diagnostics.Stopwatch]::StartNew()
  & moon run --target native cmd/fastq_qc -- $InputPath --phred-offset 33 --json $json | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "CLI failed with exit code $LASTEXITCODE" }
  $watch.Stop()
  $report = Get-Content -Raw -LiteralPath $json | ConvertFrom-Json
  $records = $report.metrics.total_reads
  $elapsed = [math]::Round($watch.Elapsed.TotalMilliseconds, 3)
  $rate = if ($elapsed -gt 0) { [math]::Round($records * 1000 / $elapsed, 3) } else { 0 }
  [pscustomobject]@{ run = $run; input = $InputPath; bytes = $bytes; reads = $records; elapsed_ms = $elapsed; reads_per_second = $rate }
}
