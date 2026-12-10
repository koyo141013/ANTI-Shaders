$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$version = (Get-Content (Join-Path $repoRoot 'VERSION') -Raw).Trim()
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid VERSION' }
$downloads = Join-Path $repoRoot 'docs\downloads'
New-Item -ItemType Directory -Force $downloads | Out-Null
$target = Join-Path $downloads "ANTI-v$version.zip"
$files = @((Join-Path $repoRoot 'shaders'), (Join-Path $repoRoot 'LICENSE'), (Join-Path $repoRoot 'CHANGELOG.md'), (Join-Path $repoRoot 'README.md'), (Join-Path $repoRoot 'validation\REPORT.md'))
if (Test-Path (Join-Path $repoRoot '읽어주세요.txt')) { $files += (Join-Path $repoRoot '읽어주세요.txt') }
Compress-Archive -Path $files -DestinationPath $target -Force
$hashes = Get-ChildItem $downloads -Filter '*.zip' | Sort-Object Name | ForEach-Object { $digest=Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256; "$($digest.Hash.ToLower())  $($_.Name)" }
$hashes | Set-Content -Encoding ascii (Join-Path $downloads 'SHA256SUMS.txt')
Write-Output $target
