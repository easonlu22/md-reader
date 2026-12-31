<#
.SYNOPSIS
    Download the latest Markdown Reader CRX from the Chrome Web Store update
    service, strip the CRX3 header, unzip it into a versioned directory and
    report the manifest version.

.DESCRIPTION
    Works on Windows PowerShell 5.1 and PowerShell 7 (pwsh).
    Read-only with respect to the user's Chrome profile: the CRX and extracted
    files are written only under -OutputDirectory.

    HTTP strategy:
      1. Try PowerShell's native Invoke-WebRequest.
      2. If native TLS fails (e.g. SChannel credential errors inside a restricted
         sandbox), fall back to a small Node.js (https/http module) downloader.
         Node.js is available in this repo's toolchain; no npm packages needed.

.PARAMETER OutputDirectory
    Destination directory. Default: <system temp>\md-reader-latest
    (Join-Path ([IO.Path]::GetTempPath()) 'md-reader-latest').

.PARAMETER ExtensionId
    Chrome extension id. Default: medapdbncneneejhbgcjceippjlfkmkg

.PARAMETER ProdVersion
    Value sent as prodversion to the update service. Default: 131.0.0.0
    (the update service ignores client-version-specific differences for this
    extension; any modern Chromium version works).

.PARAMETER UpdateBaseUrl
    Chrome CRX update endpoint. Default: https://clients2.google.com/service/update2/crx

.PARAMETER BaselineVersion
    Version to compare against (for reporting only). Default: 3.6.34

.PARAMETER ForceDownload
    Re-download the CRX even if a cached copy with the expected SHA-256 exists.

.EXAMPLE
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\fetch-latest-md-reader.ps1
    pwsh -NoProfile -File .\tools\fetch-latest-md-reader.ps1 -OutputDirectory "$env:TEMP\md-reader-latest"

.NOTES
    CRX3 layout: "Cr24" | uint32 version=3 | uint32 header_size | protobuf header | ZIP
    ZIP starts at 12 + header_size. CRX2 layout is also handled
    ("Cr24" | uint32 version=2 | uint32 key_len | uint32 sig_len | key | sig | ZIP).
#>
[CmdletBinding()]
param(
    [string]$OutputDirectory = (Join-Path ([IO.Path]::GetTempPath()) 'md-reader-latest'),
    [string]$ExtensionId = 'medapdbncneneejhbgcjceippjlfkmkg',
    [string]$ProdVersion = '131.0.0.0',
    [string]$UpdateBaseUrl = 'https://clients2.google.com/service/update2/crx',
    [string]$BaselineVersion = '3.6.34',
    [switch]$ForceDownload
)

$ErrorActionPreference = 'Stop'

# Node.js downloader used only when native PowerShell HTTPS fails.
# Kept as a single-quoted here-string (no PowerShell interpolation).
$script:NodeDownloadHelper = @'
'use strict';
const fs = require('fs');
const http = require('http');
const https = require('https');
const url = process.env.MDR_URL;
const out = process.env.MDR_OUT;
if (!url || !out) { console.error('MDR_URL/MDR_OUT required'); process.exit(4); }
function fail(msg, code) { console.error(msg); process.exit(code); }
function fetchTo(u, depth) {
  let parsed;
  try { parsed = new URL(u); } catch (e) { return fail('bad url: ' + u, 4); }
  const mod = parsed.protocol === 'http:' ? http : https;
  const req = mod.get(u, {
    headers: {
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
      'Accept': '*/*'
    }
  }, function (res) {
    if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location && depth < 10) {
      res.resume();
      const next = new URL(res.headers.location, u).toString();
      return fetchTo(next, depth + 1);
    }
    if (res.statusCode !== 200) {
      let body = '';
      res.setEncoding('utf8');
      res.on('data', function (c) { if (body.length < 300) { body += c; } });
      res.on('end', function () { fail('HTTP ' + res.statusCode + ' ' + body.slice(0, 200).replace(/\s+/g, ' '), 2); });
      return;
    }
    const file = fs.createWriteStream(out);
    res.pipe(file);
    file.on('finish', function () {
      file.close(function () {
        console.log('status=' + res.statusCode + ' url=' + u.slice(0, 200));
      });
    });
    file.on('error', function (e) { fail('write error: ' + e.message, 3); });
  });
  req.on('error', function (e) { fail('request error: ' + e.message, 3); });
  req.setTimeout(120000, function () { req.destroy(new Error('timeout')); });
}
fetchTo(url, 0);
'@

function Write-Info {
    param([string]$Message)
    Write-Host "[fetch-latest] $Message"
}

function Invoke-DownloadFile {
    param(
        [Parameter(Mandatory = $true)][string]$Url,
        [Parameter(Mandatory = $true)][string]$OutFile
    )

    $nativeError = $null
    if (Test-Path -LiteralPath $OutFile) {
        Remove-Item -LiteralPath $OutFile -Force -ErrorAction SilentlyContinue
    }
    try {
        Invoke-WebRequest -Uri $Url -OutFile $OutFile -UseBasicParsing -TimeoutSec 120 -ErrorAction Stop
        if ((Test-Path -LiteralPath $OutFile) -and ((Get-Item -LiteralPath $OutFile).Length -gt 0)) {
            return 'powershell-native'
        }
        $nativeError = 'native download produced no file'
    } catch {
        $nativeError = $_.Exception.Message
    }

    Write-Host "[fetch-latest] native HTTPS failed ($nativeError); falling back to Node.js downloader"
    if (Test-Path -LiteralPath $OutFile) {
        Remove-Item -LiteralPath $OutFile -Force -ErrorAction SilentlyContinue
    }

    $nodeCmd = Get-Command node.exe -ErrorAction SilentlyContinue
    if (-not $nodeCmd) { $nodeCmd = Get-Command node -ErrorAction SilentlyContinue }
    if (-not $nodeCmd) {
        throw "Download failed: $nativeError; Node.js was not found for the fallback transport."
    }
    $nodePath = $nodeCmd.Source
    if ([string]::IsNullOrWhiteSpace($nodePath)) { $nodePath = $nodeCmd.Path }

    $helperPath = Join-Path $OutputDirectory '_http-get.cjs'
    Set-Content -LiteralPath $helperPath -Value $script:NodeDownloadHelper -Encoding ASCII

    $oldUrl = $env:MDR_URL
    $oldOut = $env:MDR_OUT
    $exitCode = 1
    $nodeOutput = ''
    try {
        $env:MDR_URL = $Url
        $env:MDR_OUT = $OutFile
        $nodeOutput = (& $nodePath $helperPath 2>&1 | Out-String).Trim()
        $exitCode = $LASTEXITCODE
    } finally {
        if ($null -eq $oldUrl) { Remove-Item Env:MDR_URL -ErrorAction SilentlyContinue } else { $env:MDR_URL = $oldUrl }
        if ($null -eq $oldOut) { Remove-Item Env:MDR_OUT -ErrorAction SilentlyContinue } else { $env:MDR_OUT = $oldOut }
    }

    if ($exitCode -ne 0 -or -not (Test-Path -LiteralPath $OutFile) -or ((Get-Item -LiteralPath $OutFile).Length -eq 0)) {
        throw "Download failed via Node.js fallback (exit code $exitCode): $Url; $nodeOutput"
    }
    return 'node-http'
}

try {
    # Windows PowerShell 5.1 defaults may not enable TLS 1.2.
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    } catch {
        Write-Verbose "Could not adjust ServicePointManager.SecurityProtocol: $($_.Exception.Message)"
    }

    Write-Info "PowerShell $($PSVersionTable.PSVersion); output: $OutputDirectory"
    if (-not (Test-Path -LiteralPath $OutputDirectory)) {
        New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
    }
    $OutputDirectory = (Resolve-Path -LiteralPath $OutputDirectory).Path

    $x = [uri]::EscapeDataString("id=$ExtensionId&uc")
    $commonQuery = "prodversion=$([uri]::EscapeDataString($ProdVersion))&acceptformat=crx2,crx3&x=$x"
    $checkUrl = "$UpdateBaseUrl`?response=updatecheck&$commonQuery"
    $redirectUrl = "$UpdateBaseUrl`?response=redirect&$commonQuery"
    Write-Info "updatecheck: $checkUrl"

    # 1) Query the update service for the latest version metadata.
    $xmlPath = Join-Path $OutputDirectory 'updatecheck.xml'
    $xmlTransport = Invoke-DownloadFile -Url $checkUrl -OutFile $xmlPath
    Write-Info "updatecheck downloaded via $xmlTransport"

    [xml]$doc = Get-Content -LiteralPath $xmlPath -Raw -Encoding UTF8
    $app = $doc.gupdate.app
    if ($null -eq $app) {
        throw "Unexpected updatecheck response: no <app> element in $xmlPath"
    }
    $uc = $app.updatecheck
    if ($null -eq $uc -or [string]::IsNullOrWhiteSpace([string]$uc.version)) {
        throw "No update available (status=$($app.status)): see $xmlPath"
    }
    if ($app.status -and ([string]$app.status -ne 'ok')) {
        throw "Update service returned app status '$($app.status)': see $xmlPath"
    }

    $latestVersion = [string]$uc.version
    $expectedSha = [string]$uc.hash_sha256
    if (-not [string]::IsNullOrWhiteSpace($expectedSha)) {
        $expectedSha = $expectedSha.ToLowerInvariant()
    }
    $expectedSize = 0L
    if ($uc.size) { $expectedSize = [int64]$uc.size }
    Write-Info "update service reports version $latestVersion (size=$expectedSize, sha256=$expectedSha)"

    # 2) Download the CRX via the redirect endpoint.
    $crxPath = Join-Path $OutputDirectory ("md-reader-{0}.crx" -f $latestVersion)
    $transport = 'reused-cache'
    $needDownload = $true
    if (-not $ForceDownload -and (Test-Path -LiteralPath $crxPath)) {
        if (-not [string]::IsNullOrWhiteSpace($expectedSha)) {
            $existingHash = (Get-FileHash -LiteralPath $crxPath -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($existingHash -eq $expectedSha) { $needDownload = $false }
        } elseif ($expectedSize -gt 0 -and ((Get-Item -LiteralPath $crxPath).Length -eq $expectedSize)) {
            $needDownload = $false
        }
    }
    if ($needDownload) {
        Write-Info "downloading CRX: $redirectUrl"
        $transport = Invoke-DownloadFile -Url $redirectUrl -OutFile $crxPath
        Write-Info "CRX downloaded via $transport"
    } else {
        Write-Info "reusing cached CRX (SHA-256 matches update service): $crxPath"
    }

    $crxSize = (Get-Item -LiteralPath $crxPath).Length
    $actualHash = (Get-FileHash -LiteralPath $crxPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if (-not [string]::IsNullOrWhiteSpace($expectedSha) -and ($actualHash -ne $expectedSha)) {
        throw "CRX SHA-256 mismatch: expected $expectedSha, got $actualHash"
    }
    if ($expectedSize -gt 0 -and ($crxSize -ne $expectedSize)) {
        throw "CRX size mismatch: expected $expectedSize, got $crxSize"
    }

    # 3) Parse the CRX header and strip it to obtain the ZIP payload.
    $crxVersion = 0
    $zipOffset = 0L
    $zipPath = Join-Path $OutputDirectory ("md-reader-{0}.zip" -f $latestVersion)
    $inFs = [System.IO.File]::OpenRead($crxPath)
    try {
        $head = New-Object byte[] 16
        $read = $inFs.Read($head, 0, 16)
        if ($read -lt 16) { throw "CRX file too small: $crxPath" }
        $magic = [System.Text.Encoding]::ASCII.GetString($head, 0, 4)
        if ($magic -ne 'Cr24') { throw "Not a CRX file (magic='$magic'): $crxPath" }
        $crxVersion = [BitConverter]::ToUInt32($head, 4)
        if ($crxVersion -eq 3) {
            $headerSize = [BitConverter]::ToUInt32($head, 8)
            $zipOffset = [int64]12 + [int64]$headerSize
        } elseif ($crxVersion -eq 2) {
            $keyLen = [BitConverter]::ToUInt32($head, 8)
            $sigLen = [BitConverter]::ToUInt32($head, 12)
            $headerSize = 0
            $zipOffset = [int64]16 + [int64]$keyLen + [int64]$sigLen
        } else {
            throw "Unsupported CRX version: $crxVersion"
        }
        if ($zipOffset -ge $crxSize) {
            throw "CRX header size ($zipOffset) is not smaller than file size ($crxSize)"
        }
        $inFs.Position = $zipOffset
        $sig = New-Object byte[] 4
        $null = $inFs.Read($sig, 0, 4)
        if (-not ($sig[0] -eq 0x50 -and $sig[1] -eq 0x4B -and $sig[2] -eq 0x03 -and $sig[3] -eq 0x04)) {
            throw ("ZIP signature PK\x03\x04 not found at offset {0} (got {1:X2} {2:X2} {3:X2} {4:X2})" -f $zipOffset, $sig[0], $sig[1], $sig[2], $sig[3])
        }
        $inFs.Position = $zipOffset
        $outFs = [System.IO.File]::Create($zipPath)
        try {
            $inFs.CopyTo($outFs)
        } finally {
            $outFs.Dispose()
        }
    } finally {
        $inFs.Dispose()
    }
    Write-Info "CRX v$crxVersion header stripped: headerSize=$headerSize, zipOffset=$zipOffset -> $zipPath"

    # 4) Extract into a versioned directory and read manifest.json.
    Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction SilentlyContinue
    $extractDir = Join-Path $OutputDirectory ("ext-{0}" -f $latestVersion)
    $manifestPath = Join-Path $extractDir 'manifest.json'

    $reuseExtract = $false
    if (Test-Path -LiteralPath $manifestPath) {
        try {
            $existingManifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ([string]$existingManifest.version -eq $latestVersion) { $reuseExtract = $true }
        } catch {
            $reuseExtract = $false
        }
    }
    if (-not $reuseExtract) {
        if (Test-Path -LiteralPath $extractDir) {
            Write-Info "removing stale extraction directory: $extractDir"
            Remove-Item -LiteralPath $extractDir -Recurse -Force
        }
        Write-Info "extracting to: $extractDir"
        Expand-Archive -LiteralPath $zipPath -DestinationPath $extractDir -Force
    } else {
        Write-Info "reusing existing extraction: $extractDir"
    }

    if (-not (Test-Path -LiteralPath $manifestPath)) {
        throw "manifest.json not found after extraction: $manifestPath"
    }
    $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $manifestVersion = [string]$manifest.version
    if ($manifestVersion -ne $latestVersion) {
        throw "manifest.version '$manifestVersion' does not match update service version '$latestVersion'"
    }

    $files = @(Get-ChildItem -LiteralPath $extractDir -Recurse -File)
    $fileCount = $files.Count
    $totalBytes = 0L
    if ($fileCount -gt 0) {
        $totalBytes = [int64](($files | Measure-Object -Property Length -Sum).Sum)
    }

    $baselineNote = 'same as baseline'
    if ($latestVersion -ne $BaselineVersion) {
        $baselineNote = "DIFFERS from baseline $BaselineVersion -> update needed"
    }

    $result = [ordered]@{
        fetchedAt            = (Get-Date).ToString('o')
        channel              = 'Chrome Web Store (CRX update service)'
        extensionId          = $ExtensionId
        prodVersion          = $ProdVersion
        updateCheckUrl       = $checkUrl
        redirectUrl          = $redirectUrl
        codebase             = [string]$uc.codebase
        latestVersion        = $latestVersion
        baselineVersion      = $BaselineVersion
        baselineNote         = $baselineNote
        crxFormatVersion     = $crxVersion
        crxHeaderSize        = $headerSize
        crxZipOffset         = $zipOffset
        crxSize              = $crxSize
        crxSha256            = $actualHash
        expectedSha256       = $expectedSha
        transport            = $transport
        manifestVersion      = $manifestVersion
        manifestVersionName  = [string]$manifest.version_name
        manifestUpdateUrl    = [string]$manifest.update_url
        fileCount            = $fileCount
        totalBytes           = $totalBytes
        crxPath              = $crxPath
        zipPath              = $zipPath
        extractDir           = $extractDir
    }
    $resultPath = Join-Path $OutputDirectory 'latest-release.json'
    $result | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $resultPath -Encoding UTF8

    Write-Host ''
    Write-Host '================ fetch-latest-md-reader ================'
    Write-Host ("Channel           : Chrome Web Store update service")
    Write-Host ("Extension ID      : {0}" -f $ExtensionId)
    Write-Host ("Latest version    : {0}  ({1})" -f $latestVersion, $baselineNote)
    Write-Host ("CRX               : {0} bytes, sha256 {1}" -f $crxSize, $actualHash)
    Write-Host ("CRX format        : Cr24 v{0}, header={1} bytes, zip offset={2}" -f $crxVersion, $headerSize, $zipOffset)
    Write-Host ("manifest.version  : {0}" -f $manifestVersion)
    Write-Host ("manifest sources  : {0}" -f (Join-Path $extractDir 'manifest.json'))
    Write-Host ("Update URL        : {0}" -f [string]$manifest.update_url)
    Write-Host ("Files extracted   : {0} files, {1} bytes" -f $fileCount, $totalBytes)
    Write-Host ("Extract dir       : {0}" -f $extractDir)
    Write-Host ("CRX path          : {0}" -f $crxPath)
    Write-Host ("ZIP path          : {0}" -f $zipPath)
    Write-Host ("Result JSON       : {0}" -f $resultPath)
    Write-Host '========================================================'
} finally {
    $helperPath = Join-Path $OutputDirectory '_http-get.cjs'
    if (Test-Path -LiteralPath $helperPath) {
        Remove-Item -LiteralPath $helperPath -Force -ErrorAction SilentlyContinue
    }
}
