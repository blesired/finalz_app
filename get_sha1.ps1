# PowerShell script to get SHA-1 fingerprint for Firebase
# Run this script in PowerShell: .\get_sha1.ps1

Write-Host "Getting SHA-1 fingerprint for Firebase configuration..." -ForegroundColor Cyan
Write-Host ""

# Method 1: Using keytool (if Java is in PATH)
$debugKeystore = "$env:USERPROFILE\.android\debug.keystore"

if (Test-Path $debugKeystore) {
    Write-Host "Found debug keystore at: $debugKeystore" -ForegroundColor Green
    Write-Host ""
    Write-Host "To get SHA-1 fingerprint, run one of these commands:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Method 1 (Using keytool):" -ForegroundColor Cyan
    Write-Host "keytool -list -v -keystore `"$env:USERPROFILE\.android\debug.keystore`" -alias androiddebugkey -storepass android -keypass android" -ForegroundColor White
    Write-Host ""
    Write-Host "Method 2 (Using Gradle):" -ForegroundColor Cyan
    Write-Host "cd android" -ForegroundColor White
    Write-Host ".\gradlew signingReport" -ForegroundColor White
    Write-Host ""
    Write-Host "Method 3 (Using Flutter):" -ForegroundColor Cyan
    Write-Host "flutter build apk --debug" -ForegroundColor White
    Write-Host "Then check the output for SHA-1" -ForegroundColor White
    Write-Host ""
    Write-Host "After running one of the above commands, look for 'SHA1:' in the output." -ForegroundColor Yellow
    Write-Host "Copy the SHA-1 value (it looks like: XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX)" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Then add it to Firebase Console:" -ForegroundColor Green
    Write-Host "1. Go to Firebase Console (https://console.firebase.google.com)" -ForegroundColor White
    Write-Host "2. Select your project: borrowhub-f6fd2" -ForegroundColor White
    Write-Host "3. Go to Project Settings > Your apps > Android app" -ForegroundColor White
    Write-Host "4. Click 'Add fingerprint' and paste your SHA-1" -ForegroundColor White
    Write-Host ""
} else {
    Write-Host "Debug keystore not found at: $debugKeystore" -ForegroundColor Red
    Write-Host "The keystore will be created automatically when you build your app for the first time." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "To generate the keystore and get SHA-1:" -ForegroundColor Cyan
    Write-Host "1. Build your app: flutter build apk --debug" -ForegroundColor White
    Write-Host "2. Then run this script again, or use Method 2 above" -ForegroundColor White
}

Write-Host ""
Write-Host "Package Name: com.example.finalz_app" -ForegroundColor Green
Write-Host ""

