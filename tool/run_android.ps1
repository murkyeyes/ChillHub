[CmdletBinding()]
param(
    [string]$DeviceId,
    [string]$AndroidSdkPath,
    [switch]$StartEmulator,
    [switch]$CheckOnly
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $projectRoot
try {
    $flutterPath = Join-Path $projectRoot '.tools\flutter\bin\flutter.bat'
    $dartPath = Join-Path $projectRoot '.tools\flutter\bin\cache\dart-sdk\bin\dart.exe'
    if (!(Test-Path -LiteralPath $flutterPath)) {
        throw 'Flutter SDK is missing. Install an approved SDK or restore .tools/flutter.'
    }
    # Configure this process only. Do not alter machine PATH or Windows policy.
    $propertiesPath = Join-Path $projectRoot 'android\local.properties'
    $configuredAndroid = if (Test-Path -LiteralPath $propertiesPath) {
        Get-Content -LiteralPath $propertiesPath | Where-Object { $_ -match '^sdk.dir=' } | Select-Object -First 1
    }
    $androidPath = if ($AndroidSdkPath) { $AndroidSdkPath }
        elseif ($env:ANDROID_HOME) { $env:ANDROID_HOME }
        elseif ($configuredAndroid) { $configuredAndroid.Substring(8).Replace('/', '\') }
        else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
    if (!(Test-Path -LiteralPath $androidPath)) { throw "Android SDK not found: $androidPath" }
    $env:ANDROID_HOME = $androidPath
    $env:ANDROID_SDK_ROOT = $androidPath
    $studioJava = 'C:\Program Files\Android\Android Studio\jbr'
    if (!$env:JAVA_HOME -and (Test-Path -LiteralPath "$studioJava\bin\java.exe")) { $env:JAVA_HOME = $studioJava }
    $env:Path = "$(Split-Path $flutterPath);$androidPath\platform-tools;$androidPath\emulator;$env:Path"
    if ($env:JAVA_HOME) { $env:Path = "$env:JAVA_HOME\bin;$env:Path" }
    Write-Host "Project: $projectRoot"
    Write-Host "Android SDK: $androidPath"
    Write-Host "Java: $env:JAVA_HOME"
    # Probe once and stop immediately if Windows blocks Dart.
    & $dartPath --version
    if ($LASTEXITCODE -ne 0) { throw "Dart could not run (exit $LASTEXITCODE)." }
    & $flutterPath doctor -v
    if ($LASTEXITCODE -ne 0) { throw 'Flutter doctor failed. Fix the reported environment errors first.' }
    if ($CheckOnly) { return }
    & $flutterPath pub get
    if ($LASTEXITCODE -ne 0) { throw 'Dependency resolution failed.' }
    & $flutterPath analyze
    if ($LASTEXITCODE -ne 0) { throw 'Analyzer reported errors. App was not launched.' }
    & $flutterPath test
    if ($LASTEXITCODE -ne 0) { throw 'Tests failed. App was not launched.' }
    if ($StartEmulator) {
        $emulatorPath = Join-Path $androidPath 'emulator\emulator.exe'
        $avds = @(& $emulatorPath -list-avds)
        if ($LASTEXITCODE -ne 0 -or $avds.Count -eq 0) { throw 'No Android emulator is available. Create one in Android Studio Device Manager.' }
        # The emulator is an interactive window the user requested to see.
        Start-Process -FilePath $emulatorPath -ArgumentList @('-avd', $avds[0])
        Write-Host 'Wait for the emulator to finish booting, then select it when Flutter asks.'
    }
    & $flutterPath devices
    if ($LASTEXITCODE -ne 0) { throw 'Device discovery failed.' }
    if ($DeviceId) { & $flutterPath run -d $DeviceId } else { & $flutterPath run }
    if ($LASTEXITCODE -ne 0) { throw 'Flutter could not launch the app.' }
}
catch {
    Write-Host "Setup/launch stopped: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'If Application Control / Device Guard blocked an executable, an administrator must approve the tool. This script does not disable or bypass that policy.'
    throw
}
finally { Pop-Location }
