# Install only the x86_64 debug engine. Keep user data across upgrades.
param(
    [Parameter(Mandatory)][ValidatePattern('^emulator-\d+$')][string]$Serial,
    [uri]$ApiBaseUrl = 'http://127.0.0.1:8933',
    [switch]$SkipBuild
)
$ErrorActionPreference = 'Stop'
$package = 'com.example.flutter_pernit'
function Invoke-EmulatorAdb {
    & adb.exe -s $Serial @args
    if ($LASTEXITCODE -ne 0) { throw "adb failed: $args" }
}
Push-Location (Join-Path $PSScriptRoot '..')
try {
    if ((Invoke-EmulatorAdb shell getprop ro.product.cpu.abi).Trim() -ne 'x86_64') {
        throw 'Requires an x86_64 emulator.'
    }
    if (!$SkipBuild) {
        & flutter.bat build apk --debug --target-platform android-x64 "--dart-define=API_BASE_URL=$($ApiBaseUrl.OriginalString)" --dart-define=ENABLE_LOGGING=false
        if ($LASTEXITCODE -ne 0) { throw 'Build failed.' }
    }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $apk = (Resolve-Path 'build/app/outputs/flutter-apk/app-debug.apk').Path
    $zip = [IO.Compression.ZipFile]::OpenRead($apk)
    try {
        $engines = @($zip.Entries | Where-Object FullName -like 'lib/*/libflutter.so')
        if ($engines.Count -ne 1 -or $engines[0].FullName -ne 'lib/x86_64/libflutter.so') {
            throw 'Rebuild the debug APK with --target-platform android-x64.'
        }
        $reader = [IO.BinaryReader]::new($engines[0].Open())
        try {
            $header = $reader.ReadBytes(20)
            if ($header.Length -ne 20 -or [BitConverter]::ToUInt16($header,18) -ne 62) {
                throw 'Unexpected Flutter ELF machine.'
            }
        } finally { $reader.Dispose() }
    } finally { $zip.Dispose() }
    $current = & adb.exe -s $Serial shell pm path $package
    $same = $false
    if ($current -and @($current).Count -eq 1 -and $current -match '^package:(/data/app/[^ ]+/base.apk)$') {
        $installedHash = (Invoke-EmulatorAdb shell sha256sum $Matches[1]).Split(' ')[0]
        $same = $installedHash -eq (Get-FileHash -LiteralPath $apk -Algorithm SHA256).Hash
    }
    if (!$same) { Invoke-EmulatorAdb install -r $apk }
    Invoke-EmulatorAdb shell am force-stop $package
    # ReLinker can retain an old ARM64 engine after an in-place APK replacement.
    $cached = Invoke-EmulatorAdb shell "run-as $package sh -c 'if test -f app_lib/libflutter.so; then od -An -tu1 -j18 -N2 app_lib/libflutter.so; fi'"
    if ($cached -match '^\s*183\s+0\s*$') {
        $backup = "cache/libflutter-arm64-$([Guid]::NewGuid()).so.bak"
        Invoke-EmulatorAdb shell run-as $package mv app_lib/libflutter.so $backup
        Write-Output "Preserved incompatible engine at $backup"
    }
    if ($ApiBaseUrl.IsLoopback) {
        $port = "tcp:$($ApiBaseUrl.Port)"
        Invoke-EmulatorAdb reverse $port $port
    }
    Invoke-EmulatorAdb shell am start -W -n "$package/.MainActivity"
} finally { Pop-Location }
