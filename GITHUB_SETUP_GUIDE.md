# GitHub Repository Setup Guide

This guide will help you upload your Flutter project to GitHub for documentation and version control.

## ⚠️ Important Security Note
Your `.gitignore` has been updated to exclude sensitive files like `google-services.json`. **Never commit Firebase configuration files or API keys to GitHub.**

---

## Step 1: Install Git (if not installed)

### Option A: Download Git for Windows
1. Visit: https://git-scm.com/download/win
2. Download and run the installer
3. Use default settings (recommended)
4. Restart your terminal/PowerShell after installation

### Option B: Check if Git is already installed
Open a new PowerShell window and run:
```powershell
git --version
```
If you see a version number, Git is installed but may not be in your PATH.

---

## Step 2: Create a GitHub Account & Repository

1. **Create GitHub Account** (if you don't have one):
   - Go to: https://github.com
   - Sign up for a free account

2. **Create a New Repository**:
   - Click the **"+"** icon in the top right → **"New repository"**
   - Repository name: `finalz_app` (or your preferred name)
   - Description: "BorrowHub - Flutter app with Firebase Authentication"
   - Choose: **Public** (for documentation) or **Private** (for private projects)
   - **DO NOT** check "Initialize with README" (we'll do this manually)
   - Click **"Create repository"**

---

## Step 3: Initialize Git in Your Project

Open PowerShell in your project directory (`C:\finalz_app`) and run:

```powershell
# Initialize git repository
git init

# Configure your Git identity (replace with your name and email)
git config user.name "Your Name"
git config user.email "your.email@example.com"

# Add all files (respects .gitignore)
git add .

# Create initial commit
git commit -m "Initial commit: BorrowHub Flutter app with Firebase Auth"

# Add your GitHub repository as remote (replace YOUR_USERNAME with your GitHub username)
git remote add origin https://github.com/YOUR_USERNAME/finalz_app.git

# Rename default branch to main (if needed)
git branch -M main

# Push to GitHub
git push -u origin main
```

---

## Step 4: Create a README.md (Optional but Recommended)

Create a `README.md` file in your project root with project documentation:

```markdown
# BorrowHub - Finalz App

A Flutter application with Firebase Authentication and Google Sign-In.

## Features

- 🔐 Email/Password Authentication
- 🔑 Google Sign-In Integration
- 💾 SQLite Local Database
- 📱 Modern UI/UX Design

## Setup Instructions

1. Clone the repository
2. Install Flutter dependencies: `flutter pub get`
3. Add your `google-services.json` file to `android/app/`
4. Configure Firebase SHA-1 fingerprint
5. Run: `flutter run`

## Requirements

- Flutter SDK
- Firebase Project
- Android Studio / VS Code

## Note

This repository does not include sensitive Firebase configuration files. 
You need to add your own `google-services.json` file.
```

---

## Step 5: Future Updates

When you make changes and want to update GitHub:

```powershell
# Check what files changed
git status

# Add changed files
git add .

# Commit changes
git commit -m "Description of your changes"

# Push to GitHub
git push
```

---

## Troubleshooting

### "Git is not recognized"
- Install Git from https://git-scm.com/download/win
- Restart your terminal after installation

### "Authentication failed"
- Use GitHub Personal Access Token instead of password:
  1. GitHub → Settings → Developer settings → Personal access tokens
  2. Generate new token (classic)
  3. Select `repo` scope
  4. Use token as password when pushing

### "Remote origin already exists"
```powershell
git remote remove origin
git remote add origin https://github.com/YOUR_USERNAME/finalz_app.git
```

### "Permission denied"
- Make sure you're logged into GitHub
- Check repository permissions
- Use HTTPS URL instead of SSH

---

## Quick Command Reference

```powershell
# Check status
git status

# Add all changes
git add .

# Commit
git commit -m "Your commit message"

# Push to GitHub
git push

# Pull latest changes
git pull

# View commit history
git log
```

---

## Security Reminders

✅ **DO commit:**
- Source code (`.dart` files)
- `pubspec.yaml`
- UI assets (images, icons)
- Documentation files

❌ **DON'T commit:**
- `google-services.json` (Firebase config)
- `GoogleService-Info.plist` (iOS Firebase config)
- `.env` files (environment variables)
- Keystore files (`.jks`, `.keystore`)
- Build artifacts (`/build/`, `/android/app/debug/`)

---

**Need help?** Check GitHub documentation: https://docs.github.com

