# BorrowHub - Borrowed Items Tracker

A Flutter mobile application for tracking borrowed and lent items with Firebase Authentication and Google Sign-In integration.

## 📱 Features

- 🔐 **Email/Password Authentication** - Secure login and signup
- 🔑 **Google Sign-In** - Quick authentication with Google accounts
- 💾 **Local SQLite Database** - Offline-first data storage
- 🔥 **Firebase Integration** - Cloud authentication and user management
- 📝 **Item Tracking** - Track borrowed and lent items
- 👤 **User Profiles** - Manage user information and settings
- 🎨 **Modern UI/UX** - Premium, polished interface design

## 🛠️ Tech Stack

- **Framework**: Flutter 3.0+
- **Language**: Dart
- **Backend**: Firebase (Authentication, Firestore)
- **Local Database**: SQLite (sqflite)
- **State Management**: Flutter StatefulWidget
- **UI Components**: Material Design

## 📋 Prerequisites

Before running this project, make sure you have:

- Flutter SDK installed (>=3.0.0)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- Firebase project configured
- Google Sign-In configured in Firebase Console

## 🚀 Setup Instructions

### 1. Clone the Repository
```bash
git clone https://github.com/blesired/finalz_app.git
cd finalz_app
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Firebase Configuration

#### Android Setup:
1. Download `google-services.json` from Firebase Console
2. Place it in `android/app/` directory
3. Add your SHA-1 fingerprint to Firebase Console:
   - Get SHA-1: `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`
   - Add it in Firebase Console → Project Settings → Your Android App

#### iOS Setup (if applicable):
1. Download `GoogleService-Info.plist` from Firebase Console
2. Place it in `ios/Runner/` directory

### 4. Run the App
```bash
flutter run
```

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point
├── login_screen.dart         # Login and Google Sign-In
├── signup_screen.dart        # User registration
├── homepage_wrapper.dart     # Home screen wrapper
├── profile_screen.dart       # User profile management
├── sql_helper/
│   └── database_helper.dart  # SQLite database operations
└── firebase_options.dart     # Firebase configuration
```

## 🔒 Security Notes

⚠️ **Important**: This repository does NOT include:
- `google-services.json` (Firebase configuration)
- `GoogleService-Info.plist` (iOS Firebase configuration)
- Keystore files
- Environment variables

You must add these files locally after cloning the repository.

## 📦 Dependencies

Key packages used in this project:

- `firebase_core` - Firebase core functionality
- `firebase_auth` - Firebase Authentication
- `google_sign_in` - Google Sign-In integration
- `sqflite` - SQLite database
- `path_provider` - File system paths
- `awesome_dialog` - Beautiful dialogs

See `pubspec.yaml` for the complete list of dependencies.

## 🎯 Usage

1. **Sign Up**: Create an account with email/password or use Google Sign-In
2. **Login**: Sign in with your credentials
3. **Track Items**: Add and manage borrowed/lent items
4. **Profile**: Update your profile information

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License.

## 👤 Author

**Blesired**
- GitHub: [@blesired](https://github.com/blesired)

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for authentication services
- All open-source contributors

---

**Repository**: https://github.com/blesired/finalz_app
