# Farmlink one-time setup (Windows PowerShell).
# Needs the Flutter SDK on PATH: https://docs.flutter.dev/get-started/install/windows
# Generates the android/ios/web folders around the existing lib/ code,
# adds the permissions the app needs, and fetches packages.

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Host 'Flutter is not on PATH. Install it first: https://docs.flutter.dev/get-started/install/windows' -ForegroundColor Red
    exit 1
}

Write-Host '1/4  Creating platform folders (lib/ is left untouched)...'
flutter create . --project-name farmlink --org com.farmlink --platforms android,ios,web

Write-Host '2/4  Android: internet permission and minSdk 23 (needed by Firestore)...'
$manifest = 'android/app/src/main/AndroidManifest.xml'
if (Test-Path $manifest) {
    $xml = Get-Content $manifest -Raw
    if ($xml -notmatch 'android.permission.INTERNET') {
        $xml = $xml -replace '(<manifest[^>]*>)', "`$1`n    <uses-permission android:name=`"android.permission.INTERNET`"/>`n    <uses-permission android:name=`"android.permission.CAMERA`"/>"
        Set-Content $manifest $xml -Encoding utf8
    }
}
foreach ($gradle in @('android/app/build.gradle.kts', 'android/app/build.gradle')) {
    if (Test-Path $gradle) {
        $g = Get-Content $gradle -Raw
        $g = $g -replace 'minSdk\s*=\s*flutter\.minSdkVersion', 'minSdk = 23'
        $g = $g -replace 'minSdkVersion\s+flutter\.minSdkVersion', 'minSdkVersion 23'
        Set-Content $gradle $g -Encoding utf8
    }
}

Write-Host '3/4  iOS: camera and photo library descriptions...'
$plist = 'ios/Runner/Info.plist'
if ((Test-Path $plist) -and -not ((Get-Content $plist -Raw) -match 'NSCameraUsageDescription')) {
    $p = Get-Content $plist -Raw
    $keys = "`t<key>NSCameraUsageDescription</key>`n`t<string>Farmlink uses the camera to photograph your produce for listings and the AI quality check.</string>`n`t<key>NSPhotoLibraryUsageDescription</key>`n`t<string>Farmlink lets you pick a photo of your produce from the gallery.</string>`n</dict>`n</plist>"
    $p = $p -replace '</dict>\s*</plist>\s*$', $keys
    Set-Content $plist $p -Encoding utf8
}

Write-Host '4/4  Fetching packages...'
flutter pub get

Write-Host ''
Write-Host 'Done. Run the app:' -ForegroundColor Green
Write-Host '  flutter run -d chrome                     (quickest, in the browser)'
Write-Host '  flutter run                               (phone or emulator)'
Write-Host '  flutter run --dart-define=GEMINI_API_KEY=your_key   (with the AI built in)'
Write-Host 'Optional cloud mode: dart pub global activate flutterfire_cli; flutterfire configure'
