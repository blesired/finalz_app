# Fix Google Sign-In Error (ApiException: 10)

## Problem
Error: `PlatformException(sign_in_failed, com.google.android.gms.common.api.ApiException: 10)`

This error occurs because the SHA-1 fingerprint is not registered in Firebase Console.

## Solution: Add SHA-1 Fingerprint to Firebase

### Step 1: Get Your SHA-1 Fingerprint

**Option A: Using Android Studio**
1. Open Android Studio
2. Open your project
3. Click on `Gradle` tab (right side)
4. Navigate to: `YourApp > Tasks > android > signingReport`
5. Double-click `signingReport`
6. Look for `SHA1:` in the output (it will look like: `XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX`)

**Option B: Using Command Line (if Java is installed)**
```bash
# Windows (PowerShell)
keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android

# Mac/Linux
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

Look for the line that says `SHA1:` and copy the value.

**Option C: Using Flutter (if Gradle is configured)**
```bash
cd android
./gradlew signingReport
```
Look for `SHA1:` in the output under `Variant: debug`.

### Step 2: Add SHA-1 to Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **borrowhub-f6fd2**
3. Click the gear icon ⚙️ next to "Project Overview"
4. Select **Project settings**
5. Scroll down to **Your apps** section
6. Find your Android app (package: `com.example.finalz_app`)
7. Click **Add fingerprint** button
8. Paste your SHA-1 fingerprint
9. Click **Save**

### Step 3: Download Updated google-services.json (Optional)

After adding the SHA-1 fingerprint:
1. In Firebase Console, click **Download google-services.json**
2. Replace the file at `android/app/google-services.json` with the new one

### Step 4: Rebuild and Test

```bash
flutter clean
flutter run
```

## Important Notes

- **Debug keystore**: The default debug keystore is located at:
  - Windows: `C:\Users\<YourUsername>\.android\debug.keystore`
  - Mac/Linux: `~/.android/debug.keystore`

- **Release builds**: If you're building a release APK, you'll need to add the SHA-1 from your release keystore as well.

- **Multiple fingerprints**: You can add multiple SHA-1 fingerprints (one for debug, one for release, etc.)

## Verification

After adding the SHA-1 fingerprint, wait a few minutes for Firebase to update, then try Google Sign-In again. The error should be resolved.

