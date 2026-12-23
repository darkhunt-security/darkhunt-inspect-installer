# Downloads darkhunt-inspect.exe and checks it. It installs no service, changes
# no setting and needs no administrator rights.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # the progress bar makes old PowerShell very slow
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$repo = 'darkhunt-security/darkhunt-inspect-installer'
$asset = 'darkhunt-inspect-windows-amd64.exe'
$version = if ($env:DARKHUNT_INSPECT_VERSION) { $env:DARKHUNT_INSPECT_VERSION } else { 'latest' }
$dir = if ($env:INSTALL_DIR) { $env:INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA 'Programs\darkhunt-inspect' }

if (-not [Environment]::Is64BitOperatingSystem) { throw 'A 64-bit Windows is needed.' }
if ($version -eq 'latest') {
  $version = (Invoke-RestMethod -UseBasicParsing "https://api.github.com/repos/$repo/releases/latest").tag_name
  if (-not $version) { throw 'The latest release could not be found. Set DARKHUNT_INSPECT_VERSION.' }
}
$base = "https://github.com/$repo/releases/download/$version"
$tmp = Join-Path ([IO.Path]::GetTempPath()) ([IO.Path]::GetRandomFileName())
New-Item -ItemType Directory $tmp | Out-Null
try {
  Write-Host "Downloading $asset ($version)..."
  Invoke-WebRequest -UseBasicParsing "$base/$asset" -OutFile "$tmp\$asset"
  Invoke-WebRequest -UseBasicParsing "$base/SHA256SUMS" -OutFile "$tmp\SHA256SUMS"
  $line = Get-Content "$tmp\SHA256SUMS" | Where-Object { $_ -match "^([0-9a-fA-F]{64})\s+\*?$([regex]::Escape($asset))$" } | Select-Object -First 1
  if (-not $line) { throw "SHA256SUMS does not name $asset. Nothing was installed." }
  if ((Get-FileHash -Algorithm SHA256 "$tmp\$asset").Hash -ne $line.Substring(0, 64)) { throw "The checksum of $asset is wrong. Nothing was installed." }
  Write-Host 'Checksum verified.'
  New-Item -ItemType Directory -Force $dir | Out-Null
  $dest = Join-Path $dir 'darkhunt-inspect.exe'
  Move-Item -Force "$tmp\$asset" $dest
} finally {
  Remove-Item -Recurse -Force $tmp
}
Write-Host "`nReady: $dest`n`nNext, see which applications this server has:`n  & `"$dest`""
if (($env:Path -split ';') -notcontains $dir) {
  Write-Host "`nTo run it as just `"darkhunt-inspect`", enter this line once and open a new PowerShell:"
  Write-Host "  [Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path', 'User') + ';$dir', 'User')"
}
