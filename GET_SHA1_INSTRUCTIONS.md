# How to Get SHA-1 Fingerprint - Multiple Methods

## Method 1: Using Android Studio (Detailed Steps)

1. **Open Android Studio**
2. **Open your project** (File → Open → select your `finalz_app` folder)
3. **Wait for Gradle sync** to complete (bottom status bar)
4. **Open the Gradle panel**:
   - Look at the **right side** of Android Studio window
   - If you don't see "Gradle" tab, go to: **View → Tool Windows → Gradle**
5. **Navigate to signingReport**:
   - Expand: `finalz_app` → `android` → `Tasks` → `android`
   - Double-click on **`signingReport`**
6. **Find SHA-1**:
   - Look at the **Run** or **Build** tab at the bottom
   - Search for `SHA1:` in the output
   - Copy the value (looks like: `A1:B2:C3:D4:E5:F6:...`)

## Method 2: Using Command Line (Easiest if Java is installed)

### Windows PowerShell:
```powershell
cd C:\finalz_app\android
.\gradlew signingReport
```

Look for `SHA1:` in the output under the `Variant: debug` section.

### If gradlew doesn't work, try finding Java first:
```powershell
# Find Java installation
where java

# Then use full path to keytool (usually in Java bin folder)
# Example:
"C:\Program Files\Java\jdk-17\bin\keytool.exe" -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

## Method 3: Using Flutter Command (If Gradle is configured)

```bash
cd android
flutter build apk --debug
```

Then check the build output for SHA-1 information.

## Method 4: Check if Keystore Exists First

```powershell
# Check if debug keystore exists
Test-Path "$env:USERPROFILE\.android\debug.keystore"

# If it doesn't exist, build the app first to create it
flutter build apk --debug
```

## Method 5: Using Online Tools (If you have the keystore file)

If you can locate your keystore file, you can use online SHA-1 generators, but this is less secure.

## Quick Test: Check Java Installation

```powershell
java -version
```

If Java is not installed, you'll need to:
1. Install Java JDK, OR
2. Use Android Studio method, OR  
3. Use the Gradle wrapper method

