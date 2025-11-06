# DarY Baseline Collector Script
# =========================

# 0) Setup output directory with timestamp
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$OUT = "_baseline\$stamp"
New-Item -ItemType Directory -Force -Path $OUT | Out-Null
Write-Host "Created directory: $OUT"

# 1) Environment info
Write-Host "Collecting environment info..."
flutter --version | Out-File "$OUT\flutter_version.txt" -Encoding UTF8
dart --version | Out-File "$OUT\dart_version.txt" -Encoding UTF8
flutter doctor -v | Out-File "$OUT\doctor.txt" -Encoding UTF8

# 2) Project structure and file sizes
Write-Host "Collecting project structure..."
tree /F > "$OUT\tree_full.txt" 2>&1

Get-ChildItem -Recurse assets,lib -ErrorAction SilentlyContinue | 
    Sort-Object Length -Descending | 
    Select-Object FullName, @{Name='SizeMB';Expression={[math]::Round($_.Length / 1MB,2)}} -First 200 | 
    Out-File "$OUT\top_sizes_assets_lib.txt" -Encoding UTF8

Get-ChildItem -Directory | 
    Select-Object Name,@{Name='SizeMB';Expression={[math]::Round((Get-ChildItem -Recurse $_.FullName -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum / 1MB,2)}} | 
    Out-File "$OUT\dirs_sizes.txt" -Encoding UTF8

# 3) Dependencies and static analysis
Write-Host "Analyzing dependencies..."
flutter pub get 2>&1 | Out-File "$OUT\pub_get.txt" -Encoding UTF8
flutter pub outdated 2>&1 | Out-File "$OUT\pub_outdated.txt" -Encoding UTF8
dart pub deps --tree 2>&1 | Out-File "$OUT\pub_deps_tree.txt" -Encoding UTF8
dart analyze 2>&1 | Out-File "$OUT\analyze_report.txt" -Encoding UTF8

# Optional: dart_code_metrics
try {
    dart run dart_code_metrics:metrics analyze lib 2>&1 | Out-File "$OUT\dcm_analyze.txt" -Encoding UTF8
    Write-Host "Dart Code Metrics collected"
} catch { 
    "DCM not installed." | Out-File "$OUT\dcm_analyze.txt" -Encoding UTF8
}

# 4) Runtime measurements from device
Write-Host "Collecting runtime measurements..."
$PKG = "com.dary.app"

# Check connection
adb devices | Out-File "$OUT\adb_devices.txt" -Encoding UTF8

# Cold start
adb shell am force-stop $PKG
Start-Sleep -Seconds 2
adb shell am start -n "$PKG/$PKG.MainActivity" | Out-Null
Start-Sleep -Seconds 8

# Initial measurements
Write-Host "Taking initial measurements..."
adb shell top -n 1 | Select-String $PKG | Out-File "$OUT\top_start.txt" -Encoding UTF8
adb shell dumpsys meminfo $PKG | Out-File "$OUT\meminfo_start.txt" -Encoding UTF8
adb shell dumpsys gfxinfo $PKG reset | Out-Null

Write-Host ""
Write-Host "Use the app now (Companies -> Compounds -> Open compound) for ~60 seconds, then press Enter to continue..."
Read-Host

# Measurements after usage
Write-Host "Taking measurements after usage..."
adb shell top -n 1 | Select-String $PKG | Out-File "$OUT\top_after.txt" -Encoding UTF8
adb shell dumpsys meminfo $PKG | Out-File "$OUT\meminfo_after.txt" -Encoding UTF8
adb shell dumpsys gfxinfo $PKG | Out-File "$OUT\gfxinfo_after.txt" -Encoding UTF8

# DevTools instructions
$devtoolsMsg = "Open: flutter run --profile then go to DevTools -> Memory and take Snapshot and save as heap_snapshot_1.json (before), then after browsing take another Snapshot heap_snapshot_2.json (after)."
$devtoolsMsg | Out-File "$OUT\devtools_instructions.txt" -Encoding UTF8

Write-Host ""
Write-Host "Baseline collected successfully"
Write-Host "All reports saved in: $OUT"
