# PowerShell script to help get SHA-1 fingerprint
# Run this script: .\get_sha1_helper.ps1

Write-Host "=== SHA-1 Fingerprint Helper ===" -ForegroundColor Cyan
Write-Host ""

# Method 1: Try to find Java
Write-Host "Method 1: Checking for Java installation..." -ForegroundColor Yellow
$javaPaths = @(
    "C:\Program Files\Java",
    "C:\Program Files (x86)\Java",
    "$env:ProgramFiles\Java",
    "$env:ProgramFiles(x86)\Java",
    "$env:LOCALAPPDATA\Android\Sdk"
)

$javaFound = $false
foreach ($path in $javaPaths) {
    if (Test-Path $path) {
        Write-Host "Found Java directory: $path" -ForegroundColor Green
        $javaFound = $true
        
        # Try to find keytool
        $keytoolPaths = Get-ChildItem -Path $path -Recurse -Filter "keytool.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($keytoolPaths) {
            Write-Host "Found keytool at: $($keytoolPaths.FullName)" -ForegroundColor Green
            Write-Host ""
            Write-Host "Running keytool to get SHA-1..." -ForegroundColor Cyan
            Write-Host ""
            
            $keystorePath = "$env:USERPROFILE\.android\debug.keystore"
            if (Test-Path $keystorePath) {
                & $keytoolPaths.FullName -list -v -keystore $keystorePath -alias androiddebugkey -storepass android -keypass android
                break
            } else {
                Write-Host "Debug keystore not found at: $keystorePath" -ForegroundColor Red
                Write-Host "You need to build your app first to create the keystore." -ForegroundColor Yellow
            }
        }
    }
}

if (-not $javaFound) {
    Write-Host "Java not found in common locations." -ForegroundColor Red
    Write-Host ""
}

Write-Host ""
Write-Host "=== Alternative Methods ===" -ForegroundColor Cyan
Write-Host ""

Write-Host "Method 2: Using Android Studio" -ForegroundColor Yellow
Write-Host "1. Open Android Studio" -ForegroundColor White
Write-Host "2. Open your project (File > Open > select finalz_app folder)" -ForegroundColor White
Write-Host "3. Wait for Gradle sync to finish" -ForegroundColor White
Write-Host "4. Look at the RIGHT side of Android Studio for 'Gradle' tab" -ForegroundColor White
Write-Host "   If you don't see it: View > Tool Windows > Gradle" -ForegroundColor White
Write-Host "5. In Gradle panel, expand: finalz_app > android > Tasks > android" -ForegroundColor White
Write-Host "6. Double-click on 'signingReport'" -ForegroundColor White
Write-Host "7. Look at the bottom panel (Run/Build tab) for 'SHA1:' value" -ForegroundColor White
Write-Host ""

Write-Host "Method 3: Check if keystore exists" -ForegroundColor Yellow
$keystorePath = "$env:USERPROFILE\.android\debug.keystore"
if (Test-Path $keystorePath) {
    Write-Host "✓ Debug keystore found at: $keystorePath" -ForegroundColor Green
} else {
    Write-Host "✗ Debug keystore NOT found. Build your app first:" -ForegroundColor Red
    Write-Host "  flutter build apk --debug" -ForegroundColor White
    Write-Host "  Then run this script again." -ForegroundColor White
}

Write-Host ""
Write-Host "=== Next Steps ===" -ForegroundColor Cyan
Write-Host "Once you have your SHA-1 fingerprint:" -ForegroundColor White
Write-Host "1. Go to Firebase Console: https://console.firebase.google.com" -ForegroundColor White
Write-Host "2. Select project: borrowhub-f6fd2" -ForegroundColor White
Write-Host "3. Project Settings > Your apps > Android app" -ForegroundColor White
Write-Host "4. Click 'Add fingerprint' and paste your SHA-1" -ForegroundColor White
Write-Host ""

