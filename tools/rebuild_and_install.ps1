$ErrorActionPreference = "Stop"

$toolsDir = $PSScriptRoot
$projectRoot = Split-Path -Parent $toolsDir

# Find Android SDK
$localSdk = if ($env:LOCALAPPDATA) { Join-Path $env:LOCALAPPDATA "Android\Sdk" } else { "" }
$sdkPath = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } elseif ($env:ANDROID_SDK_ROOT) { $env:ANDROID_SDK_ROOT } elseif ($localSdk -and (Test-Path $localSdk)) { $localSdk } elseif (Test-Path "D:\Android\Sdk") { "D:\Android\Sdk" } else { "" }
$platformDirs = if ($sdkPath -and (Test-Path (Join-Path $sdkPath "platforms"))) { Get-ChildItem (Join-Path $sdkPath "platforms") | Sort-Object Name -Descending } else { @() }
$androidJar = if ($platformDirs.Count -gt 0) { Join-Path $platformDirs[0].FullName "android.jar" } else { "" }

$buildToolsDirs = if ($sdkPath -and (Test-Path (Join-Path $sdkPath "build-tools"))) { Get-ChildItem (Join-Path $sdkPath "build-tools") | Sort-Object Name -Descending } else { @() }
$d8 = if ($buildToolsDirs.Count -gt 0) { Join-Path $buildToolsDirs[0].FullName "d8.bat" } else { "d8" }
$apktool = Join-Path $toolsDir "apktool.jar"

Write-Host "=== 1. Cleaning build folders ==="
$buildClasses = Join-Path $projectRoot "build_classes"
$buildDex = Join-Path $projectRoot "build_dex"
if (Test-Path $buildClasses) { Remove-Item $buildClasses -Recurse -Force }
New-Item -ItemType Directory -Path $buildClasses -Force | Out-Null
if (Test-Path $buildDex) { Remove-Item $buildDex -Recurse -Force }
New-Item -ItemType Directory -Path $buildDex -Force | Out-Null

Write-Host "=== 2. Compiling Java sources ==="
$secretsFile = Join-Path $projectRoot "local_secrets.properties"
$botTok = ""; $botUsr = ""; $botChat = ""
if (Test-Path $secretsFile) {
    Get-Content $secretsFile | ForEach-Object {
        if ($_ -match "^BOT_TOKEN=(.*)$") { $botTok = $Matches[1].Trim() }
        elseif ($_ -match "^BOT_USERNAME=(.*)$") { $botUsr = $Matches[1].Trim() }
        elseif ($_ -match "^CHAT_ID=(.*)$") { $botChat = $Matches[1].Trim() }
    }
}
$botDefDir = Join-Path $projectRoot "src_backup\com\neuronova\audiobackup\crypto"
$botDefCode = "package com.neuronova.audiobackup.crypto;`n`nfinal class BotDefaults {`n    static final String BOT_TOKEN = `"$botTok`";`n    static final String BOT_USERNAME = `"$botUsr`";`n    static final String CHAT_ID = `"$botChat`";`n}`n"
[System.IO.File]::WriteAllText((Join-Path $botDefDir "BotDefaults.java"), $botDefCode, [System.Text.UTF8Encoding]::new($false))
$srcBackup = Join-Path $projectRoot "src_backup"
$srcStub = Join-Path $projectRoot "src_stub"
$javaFiles = @(Get-ChildItem -Path $srcBackup, $srcStub -Recurse -Filter "*.java" | Select-Object -ExpandProperty FullName)
Write-Host "Found $($javaFiles.Count) Java files to compile."

& javac -encoding UTF-8 -source 1.8 -target 1.8 -cp "$androidJar" -d "$buildClasses" $javaFiles
if ($LASTEXITCODE -ne 0) { throw "javac failed with code $LASTEXITCODE" }
Write-Host "Compilation succeeded."

Write-Host "=== 3. Converting to DEX ==="
$classesJar = Join-Path $projectRoot "build_classes.jar"; if (Test-Path $classesJar) { Remove-Item $classesJar -Force }; & jar cf "$classesJar" -C "$buildClasses" .; if ($LASTEXITCODE -ne 0) { throw "jar packaging failed" }
& "$d8" --output "$buildDex" --lib "$androidJar" "$classesJar"; if (Test-Path $classesJar) { Remove-Item $classesJar -Force }
if ($LASTEXITCODE -ne 0) { throw "d8 failed with code $LASTEXITCODE" }
Write-Host "DEX generated successfully."

Write-Host "=== 4. Disassembling DEX to smali ==="
$tempZip = Join-Path $projectRoot "temp_dex.zip"
$tempApk = Join-Path $projectRoot "temp_dex.apk"
$tempSmali = Join-Path $projectRoot "temp_smali"
if (Test-Path $tempZip) { Remove-Item $tempZip -Force }
if (Test-Path $tempApk) { Remove-Item $tempApk -Force }
Compress-Archive -Path (Join-Path $buildDex "classes.dex") -DestinationPath $tempZip -Force
Copy-Item $tempZip $tempApk -Force

if (Test-Path $tempSmali) { Remove-Item $tempSmali -Recurse -Force }
java -jar "$apktool" d "$tempApk" -o "$tempSmali" -f -r
if ($LASTEXITCODE -ne 0) { throw "apktool disassemble failed with code $LASTEXITCODE" }

Write-Host "=== 5. Applying Patches ==="
# Determine decompiled target folder
$decompiledDir = if (Test-Path "D:\Neuronova_AudioBackup\decompiled") { "D:\Neuronova_AudioBackup\decompiled" } else { Join-Path $projectRoot "decompiled" }

if (Test-Path $decompiledDir) {
    # Copy compiled audiobackup smali
    $srcAudioBackup = Join-Path $tempSmali "smali\com\neuronova\audiobackup"
    $dstAudioBackup = Join-Path $decompiledDir "smali\com\neuronova\audiobackup"
    if (Test-Path $srcAudioBackup) {
        if (-not (Test-Path $dstAudioBackup)) { New-Item -ItemType Directory -Path $dstAudioBackup -Force | Out-Null }
        Copy-Item "$srcAudioBackup\*" $dstAudioBackup -Recurse -Force
        Write-Host "Updated smali com\neuronova\audiobackup"
    }

    # Copy speech stubs
    $srcSpeech = Join-Path $tempSmali "smali\com\neuronova\speech"
    $dstSpeech = Join-Path $decompiledDir "smali\com\neuronova\speech"
    if (Test-Path $srcSpeech) {
        if (-not (Test-Path $dstSpeech)) { New-Item -ItemType Directory -Path $dstSpeech -Force | Out-Null }
        Copy-Item "$srcSpeech\*" $dstSpeech -Recurse -Force
        Write-Host "Updated smali com\neuronova\speech"
    }

    Write-Host "=== 6. Rebuilding APK ==="
    $buildOutputApk = Join-Path $projectRoot "build_output.apk"
    if (Test-Path $buildOutputApk) { Remove-Item $buildOutputApk -Force }
    java -jar "$apktool" b "$decompiledDir" -o "$buildOutputApk"
    if ($LASTEXITCODE -ne 0) { throw "apktool build failed with code $LASTEXITCODE" }

    Write-Host "=== 7. Signing APK ==="
    $finalApk = Join-Path $projectRoot "Neuronova_AudioBackup_v1.0.0.apk"
    powershell -ExecutionPolicy Bypass -File (Join-Path $toolsDir "sign_apk.ps1") -InputApk "$buildOutputApk" -OutputApk "$finalApk"
    if ($LASTEXITCODE -ne 0) { throw "Signing failed" }

    Write-Host "=== 8. Installing APK on device if connected ==="
    adb devices | Out-Null
    $devices = @(adb devices | Select-String "device$" | ForEach-Object { ($_ -split '\s+')[0] })
    if ($devices.Count -gt 0) {
        $dev = $devices[0]
        Write-Host "Installing on device $dev..."
        adb -s $dev install -g -r -d "$finalApk"
    } else {
        Write-Host "No device connected via ADB. Skipping install."
    }
} else {
    Write-Host "Decompiled folder not found at $decompiledDir. Classes & DEX compiled successfully."
}

Write-Host "=== BUILD PROCESS COMPLETED SUCCESSFULLY ==="
