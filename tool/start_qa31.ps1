# Reuse the lightweight QA device without changing the default phone or wiping its data.
param(
    [uri]$ApiBaseUrl = 'http://127.0.0.1:8934',
    [switch]$Headless
)
$ErrorActionPreference = 'Stop'
$serial = 'emulator-5564'
$avd = 'Pernit_QA31'
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { "$env:LOCALAPPDATA\Android\Sdk" }
$emulator = Join-Path $sdk 'emulator\emulator.exe'
if ($avd -notin (& $emulator -list-avds)) { throw "Missing local Android 12 x86_64 AVD: $avd" }
if (!(adb.exe devices | Select-String "^$serial\s")) {
    $options = @('-avd',$avd,'-port','5564','-no-audio','-no-boot-anim','-no-snapshot','-gpu','host',
        '-feature','-Vulkan','-cores','2','-camera-back','none','-camera-front','none')
    if ($Headless) { $options += '-no-window' }
    Start-Process -FilePath $emulator -ArgumentList $options -WindowStyle Hidden
}
$deadline = (Get-Date).AddMinutes(8)
while ((adb.exe -s $serial shell getprop sys.boot_completed 2>$null) -ne '1') {
    if ((Get-Date) -gt $deadline) { throw 'Emulator did not finish booting.' }
    Start-Sleep 4
}
if ((adb.exe -s $serial emu avd name | Select-Object -First 1) -ne $avd) { throw "Port 5564 is occupied by another device." }
& "$PSScriptRoot/run_android_x64.ps1" -Serial $serial -ApiBaseUrl $ApiBaseUrl
