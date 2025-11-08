# EASIEST WAYS TO GET SHA-1 (Gradle Panel Not Working)

## Method 1: Use Android Studio Terminal (EASIEST!)

1. **Open Android Studio**
2. **Open your project**: `C:\finalz_app`
3. **Open Terminal** (bottom of Android Studio, or View → Tool Windows → Terminal)
4. **Run this command**:
   ```bash
   cd android
   .\gradlew.bat signingReport
   ```
5. **Look for SHA1:** in the output (scroll up if needed)
6. **Copy the SHA-1 value** (looks like: `A1:B2:C3:D4:...`)

## Method 2: Sync Gradle First, Then Try Gradle Panel

If Gradle panel can't be clicked, try syncing first:

1. **File → Sync Project with Gradle Files**
2. Wait for sync to complete
3. **Try Gradle panel again**

## Method 3: Use Android Studio's Built-in JDK

Android Studio comes with its own Java. Try this:

1. **Open Android Studio Terminal** (bottom panel)
2. **Find Android Studio's JDK**:
   ```bash
   # Usually at:
   # C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe
   # OR
   # C:\Users\<YourName>\AppData\Local\Android\Sdk\...
   ```
3. **Run keytool** (replace path with your Android Studio JDK):
   ```bash
   "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
   ```

## Method 4: Use Flutter Command (If Gradle Works)

In Android Studio Terminal or regular PowerShell:
```bash
cd C:\finalz_app
flutter build apk --debug
```
Then check the output for SHA-1 information.

## Method 5: Manual Keystore Inspection

If nothing else works, you can try online tools, but this is less secure:
- Upload your keystore to an online SHA-1 generator
- **NOT RECOMMENDED** for production, but works for debug

## Quick Fix: Enable Gradle Panel

If Gradle panel is disabled:
1. **File → Settings** (or Android Studio → Preferences on Mac)
2. **Build, Execution, Deployment → Build Tools → Gradle**
3. Make sure **"Use Gradle from"** is set correctly
4. Click **Apply** and **OK**
5. **File → Sync Project with Gradle Files**
6. Try Gradle panel again

## Still Stuck?

Try this in Android Studio Terminal:
```bash
cd C:\finalz_app\android
.\gradlew.bat tasks --all | findstr signing
```

This will show if signingReport task exists.

