param (
    [string]$InputApk = "",
    [string]$OutputApk = ""
)

$toolsDir = $PSScriptRoot
$projectRoot = Split-Path -Parent $toolsDir

if ([string]::IsNullOrEmpty($InputApk)) {
    $InputApk = Join-Path $projectRoot "build_output.apk"
}
if ([string]::IsNullOrEmpty($OutputApk)) {
    $OutputApk = Join-Path $projectRoot "Neuronova_AudioBackup_v1.0.0.apk"
}

# Find Android SDK tools
$localSdk = if ($env:LOCALAPPDATA) { Join-Path $env:LOCALAPPDATA "Android\Sdk" } else { "" }
$sdkPath = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } elseif ($env:ANDROID_SDK_ROOT) { $env:ANDROID_SDK_ROOT } elseif ($localSdk -and (Test-Path $localSdk)) { $localSdk } elseif (Test-Path "D:\Android\Sdk") { "D:\Android\Sdk" } else { "" }
$buildToolsDirs = if ($sdkPath -and (Test-Path (Join-Path $sdkPath "build-tools"))) { Get-ChildItem (Join-Path $sdkPath "build-tools") | Sort-Object Name -Descending } else { @() }
$buildToolDir = if ($buildToolsDirs.Count -gt 0) { $buildToolsDirs[0].FullName } else { "" }

$zipalign = if ($buildToolDir -and (Test-Path (Join-Path $buildToolDir "zipalign.exe"))) { Join-Path $buildToolDir "zipalign.exe" } else { "zipalign" }
$apksigner = if ($buildToolDir -and (Test-Path (Join-Path $buildToolDir "apksigner.bat"))) { Join-Path $buildToolDir "apksigner.bat" } else { "apksigner" }

$keystore = Join-Path $projectRoot "keystore\audiobackup.keystore"
$propFile = Join-Path $projectRoot "keystore\signing.properties"

if (-not (Test-Path $propFile)) {
    Write-Error "signing.properties not found at $propFile"
    exit 1
}

$props = @{}
Get-Content $propFile | ForEach-Object {
    if ($_ -match '^(.*?)=(.*)$') {
        $props[$matches[1].Trim()] = $matches[2].Trim()
    }
}

$tempAligned = Join-Path $projectRoot "aligned_temp.apk"
if (Test-Path $tempAligned) { Remove-Item $tempAligned -Force }
if (Test-Path $OutputApk) { Remove-Item $OutputApk -Force }

Write-Host "Running zipalign..."
& $zipalign -p -f 4 $InputApk $tempAligned
if ($LASTEXITCODE -ne 0) {
    Write-Error "zipalign failed with code $LASTEXITCODE"
    exit 1
}

Write-Host "Signing with apksigner..."
& $apksigner sign --ks $keystore --ks-key-alias $props["keyAlias"] --ks-pass "pass:$($props['storePassword'])" --key-pass "pass:$($props['keyPassword'])" --out $OutputApk $tempAligned
if ($LASTEXITCODE -ne 0) {
    Write-Error "apksigner failed with code $LASTEXITCODE"
    exit 1
}

if (Test-Path $tempAligned) { Remove-Item $tempAligned -Force }

Write-Host "Verifying signed APK..."
& $apksigner verify --verbose --print-certs $OutputApk
Write-Host "Signed APK created successfully: $OutputApk"
