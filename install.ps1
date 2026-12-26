# Downloads darkhunt-inspect.exe, and checks that it is the released file. It installs no
# service, changes no setting and needs no administrator rights.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # the progress bar makes old PowerShell very slow
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$repo = 'darkhunt-security/darkhunt-inspect-installer'
$asset = 'darkhunt-inspect-windows-amd64.exe'
$version = if ($env:DARKHUNT_INSPECT_VERSION) { $env:DARKHUNT_INSPECT_VERSION } else { 'latest' }
$dir = if ($env:INSTALL_DIR) { $env:INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA 'Programs\darkhunt-inspect' }

# Every release since 0.16.0 is signed. This is the public half of the key.
$key = 'wmH+z2kvptk4m9eseVrK+ptZJFvYEc8Lv1GE5BRuf3cmMOMIQ9SAVsIweqqNrLsbYoVRkpJWR2JhroZqfHFwrCC6rFLIbTmQE07YwBhO3HYeeD2n6WF3EqIY5K4lJHLPC3if7wr/nyqmwO/PQWgqm6EZr1CYU3bMzmcadVbYEvHzYiHuUJqZKNnlmB2bI7zq5FksZBZ3heu7VOp9F9W765E8KM2h2xGyOz4py7LU6th3l1VyUq/aC7W06TC5vpHo76mp0wh+5q0dVZRJsLMO38grI4dw4IGqDLNZ5j+XetesALPh+3gSChskWRySAh7v37w8BBx3OuioNtup0E8XoivZ4xYxCn0U/tIpM/dhmhBY7L2eo8gGjSe8x2j5dOpwIxjwJWsEBYxMZiodw++c2eWaNK2RwFBjQWDTza62pJp8gtH7EV+1mZU1vFN9762bWrbgRnEQigg7QyGjXumkotH4rqQb6nzDGCMd8o0Wg72gF+wcMzT9pJDnMmrLSpHvMcTiQliK7cUXqvIzDidQjMl6wX7qWUUrSecysSjepkGS+I/NWBeLIvEOVX1sJZI8svfDJNfXMuBG4sra2mfjNrsh/8FK4s8I69eq3uycJ9NbgcHTC05hGAeXwdY8jScIaHANjTW/+A6xxBQlZ93ekcO89ZCeLjng0nrB/mqI0hU='

if (-not [Environment]::Is64BitOperatingSystem) { throw 'A 64-bit Windows is needed.' }
if ($version -eq 'latest') {
  $version = (Invoke-RestMethod -UseBasicParsing "https://api.github.com/repos/$repo/releases/latest").tag_name
  if (-not $version) { throw 'The latest release could not be found. Set DARKHUNT_INSPECT_VERSION.' }
}
$signed = $env:DARKHUNT_INSPECT_VERSION -notmatch '^v0\.([0-9]|1[0-5])\.'   # nobody signed the releases before 0.16.0
$named = $env:DARKHUNT_INSPECT_VERSION -notmatch '^v0\.([0-9]|1[0-9]|2[01])\.'   # since 0.22.0 the signed list says which release it belongs to
$base = "https://github.com/$repo/releases/download/$version"
$tmp = Join-Path ([IO.Path]::GetTempPath()) ([IO.Path]::GetRandomFileName())
New-Item -ItemType Directory $tmp | Out-Null
try {
  Write-Host "Downloading $asset ($version)..."
  Invoke-WebRequest -UseBasicParsing "$base/$asset" -OutFile "$tmp\$asset"
  Invoke-WebRequest -UseBasicParsing "$base/SHA256SUMS" -OutFile "$tmp\SHA256SUMS"
  if ($signed) {
    try { Invoke-WebRequest -UseBasicParsing "$base/SHA256SUMS.sig" -OutFile "$tmp\SHA256SUMS.sig" } catch { throw "The signature of $version is missing. Nothing was installed." }
    $rsa = New-Object Security.Cryptography.RSACryptoServiceProvider
    $rsa.FromXmlString("<RSAKeyValue><Modulus>$key</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>")
    if (-not $rsa.VerifyData([IO.File]::ReadAllBytes("$tmp\SHA256SUMS"), 'SHA256', [IO.File]::ReadAllBytes("$tmp\SHA256SUMS.sig"))) { throw "The signature of $version is wrong. Nothing was installed." }
    Write-Host 'Signature verified.'
  } else { Write-Host "$version is older than 0.16.0 and has no signature. Only its checksum is checked." }
  # An old release has a good signature too. It must not be passed off as the one that was asked for.
  if ($named -and (Get-Content "$tmp\SHA256SUMS" -TotalCount 1) -cne "# version: $version") { throw "The list of checksums is not the one of $version. Nothing was installed." }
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
