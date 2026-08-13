param(
  [string]$CacheDirectory = ".prepare",
  [string]$Version = "1.3.1"
)

$ErrorActionPreference = "Stop"
$expectedSha256 = "17E88863F3600672AB49182F217281B6FC4D3C762BDE361935E436A95214D05C"
$archive = Join-Path $CacheDirectory "zlib-$Version.tar.gz"
$source = Join-Path $CacheDirectory "zlib-$Version"
$destination = Join-Path $PSScriptRoot "..\native\gzip"
$url = "https://github.com/madler/zlib/archive/refs/tags/v$Version.tar.gz"

New-Item -ItemType Directory -Force -Path $CacheDirectory | Out-Null
New-Item -ItemType Directory -Force -Path $destination | Out-Null
if (!(Test-Path -LiteralPath $archive)) {
  Invoke-WebRequest -Uri $url -OutFile $archive
}
$actualSha256 = (Get-FileHash $archive -Algorithm SHA256).Hash
if ($actualSha256 -ne $expectedSha256) {
  throw "zlib archive SHA-256 mismatch: $actualSha256"
}
if (!(Test-Path -LiteralPath $source)) {
  tar -xzf $archive -C $CacheDirectory
}

$files = @(
  "LICENSE", "adler32.c", "compress.c", "crc32.c", "deflate.c", "gzclose.c",
  "gzlib.c", "gzread.c", "gzwrite.c", "infback.c", "inffast.c", "inflate.c",
  "inftrees.c", "trees.c", "uncompr.c", "zutil.c", "crc32.h", "deflate.h",
  "gzguts.h", "inffast.h", "inffixed.h", "inflate.h", "inftrees.h", "trees.h",
  "zconf.h", "zlib.h", "zutil.h"
)
foreach ($file in $files) {
  Copy-Item -LiteralPath (Join-Path $source $file) -Destination (Join-Path $destination $file) -Force
}
