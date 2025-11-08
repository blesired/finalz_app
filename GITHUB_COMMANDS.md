# GitHub Upload Commands

## ⚠️ Important: Run these commands from your project directory!

You need to navigate to your project directory first.

## Step-by-Step Commands

### 1. Navigate to Project Directory
```bash
cd /c/finalz_app
```
*(In Git Bash, use `/c/finalz_app` instead of `C:\finalz_app`)*

### 2. Verify You're in the Right Directory
```bash
pwd
# Should show: /c/finalz_app

ls
# Should show your project files (lib, android, pubspec.yaml, etc.)
```

### 3. Check Git Status
```bash
git status
```
*(This should show your files, not "fatal: not a git repository")*

### 4. Add All Files
```bash
git add .
```

### 5. Check What Will Be Committed
```bash
git status
```
*(Verify that your files are staged)*

### 6. Commit All Files
```bash
git commit -m "Add complete Flutter project: BorrowHub with Firebase Authentication"
```

### 7. Push to GitHub
```bash
git push -u origin main
```

---

## Complete Command Sequence (Copy & Paste)

```bash
# Navigate to project directory
cd /c/finalz_app

# Verify you're in the right place
pwd

# Check git status
git status

# Add all files
git add .

# Commit
git commit -m "Add complete Flutter project: BorrowHub with Firebase Authentication"

# Push to GitHub
git push -u origin main
```

---

## Alternative: If Git Repository Was Not Initialized

If you get "not a git repository" error even in the project directory, run:

```bash
cd /c/finalz_app
git init
git remote add origin https://github.com/blesired/finalz_app.git
git branch -M main
git add .
git commit -m "Add complete Flutter project: BorrowHub with Firebase Authentication"
git push -u origin main
```

---

## Troubleshooting

### "Permission denied" or Authentication Error?
- Use GitHub Personal Access Token instead of password
- GitHub → Settings → Developer settings → Personal access tokens → Generate new token

### "Everything up-to-date" but files are missing?
- Make sure you ran `git add .` 
- Check `git status` to see what files are staged

### Still having issues?
- Verify you're in the correct directory: `pwd`
- Check if `.git` folder exists: `ls -la`
- Verify remote is set: `git remote -v`

