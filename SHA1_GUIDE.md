# How to Get SHA-1 Fingerprint - Step by Step Guide

## EASIEST METHOD: Android Studio (Visual Guide)

### Step-by-Step Instructions:

1. **Open Android Studio**
   - If you don't have it: Download from https://developer.android.com/studio

2. **Open Your Project**
   - File → Open
   - Navigate to: `C:\finalz_app`
   - Click OK
   - Wait for Gradle sync to finish (watch bottom status bar)

3. **Find the Gradle Panel**
   - Look at the **RIGHT SIDE** of Android Studio window
   - You should see tabs like: "Project", "Structure", "Gradle"
   - Click on **"Gradle"** tab
   
   **If you don't see Gradle tab:**
   - Go to menu: **View → Tool Windows → Gradle**
   - Or press: **Alt + 1** (then click Gradle)

4. **Navigate to signingReport**
   - In the Gradle panel, you'll see a tree structure
   - Expand: `finalz_app` (or your project name)
   - Expand: `android`
   - Expand: `Tasks`
   - Expand: `android`
   - You should see: `signingReport` (with a green play icon ▶️)
   - **Double-click** on `signingReport`

5. **Get the SHA-1 Value**
   - Look at the **BOTTOM** of Android Studio (Run/Build panel)
   - You'll see output text scrolling
   - Look for a line that says: `SHA1: A1:B2:C3:D4:E5:F6:...` (20 pairs of hex values)
   - **Copy the entire SHA-1 value** (everything after "SHA1: ")

## ALTERNATIVE: If Android Studio is Too Complex

### Option 1: Check if Keystore Exists
The debug keystore should be at:
```
C:\Users\<YourUsername>\.android\debug.keystore
```

If it doesn't exist, build your app first:
```bash
flutter build apk --debug
```

### Option 2: Install Java and Use Command Line
1. Install Java JDK (if not installed)
2. Add Java to PATH
3. Run:
```bash
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

### Option 3: Use Visual Studio Code Extension
If you use VS Code:
- Install "Flutter" extension
- It may show SHA-1 in the output when building

## What the SHA-1 Looks Like
It will be a string like this:
```
A1:B2:C3:D4:E5:F6:12:34:56:78:90:AB:CD:EF:12:34:56:78:90:AB
```
(20 pairs of hexadecimal characters separated by colons)

## After Getting SHA-1

1. Go to: https://console.firebase.google.com
2. Select project: **borrowhub-f6fd2**
3. Click gear icon ⚙️ → **Project settings**
4. Scroll to **Your apps** → Find Android app
5. Click **"Add fingerprint"**
6. Paste your SHA-1
7. Click **Save**
8. Wait 2-3 minutes
9. Try Google Sign-In again!

