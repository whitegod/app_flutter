# Flutter Setup Guide for Windows

## Quick Installation Steps

### Step 1: Download Flutter

1. Go to: https://docs.flutter.dev/get-started/install/windows
2. Download the Flutter SDK (latest stable version)
3. Or use this direct link: https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.24.5-stable.zip

### Step 2: Extract Flutter

1. Extract the zip file to a location like:
   - `C:\src\flutter`
   - OR `C:\Users\Administrator\flutter`
   - **Important:** Don't put it in `C:\Program Files\` (requires admin)

### Step 3: Add Flutter to PATH

**Method A: Using System Settings (Recommended)**

1. Search for "Environment Variables" in Windows Start menu
2. Click "Edit the system environment variables"
3. Click "Environment Variables" button
4. Under "User variables", find "Path" and click "Edit"
5. Click "New" and add: `C:\src\flutter\bin` (or wherever you extracted it)
6. Click "OK" on all windows
7. **Restart your terminal** or open a new PowerShell window

**Method B: Using PowerShell (Temporary)**

```powershell
# Add Flutter to PATH for current session only
$env:Path += ";C:\src\flutter\bin"

# Test it
flutter doctor
```

**Method C: Using PowerShell Profile (Permanent)**

```powershell
# Open your PowerShell profile
notepad $PROFILE

# Add this line:
$env:Path += ";C:\src\flutter\bin"

# Save and close, then reload:
. $PROFILE
```

### Step 4: Run Flutter Doctor

```bash
flutter doctor
```

This will check what's missing and guide you through the rest.

### Step 5: Accept Android Licenses (if needed)

```bash
flutter doctor --android-licenses
```

Press 'y' to accept all licenses.

## What You'll See

Flutter Doctor will check for:
- ✓ Flutter SDK
- ✓ Windows Version
- ✗ Android toolchain (you'll need Android Studio)
- ✗ Chrome (for web development - optional)
- ✗ Visual Studio (for Windows desktop apps - optional)
- ✗ Android Studio (needed for Android development)
- ✗ VS Code or other IDE (optional)
- ✗ Connected devices

## For Android Development (Our Leaf Area App)

You'll need:

1. **Android Studio** (Download from: https://developer.android.com/studio)
   - During installation, make sure to install:
     - Android SDK
     - Android SDK Platform
     - Android Virtual Device (AVD)

2. After installing Android Studio:
   ```bash
   flutter doctor --android-licenses
   flutter doctor
   ```

## Quick Test After Installation

```bash
# Check Flutter version
flutter --version

# Check what's installed
flutter doctor -v

# Create a test app (optional)
flutter create test_app
cd test_app
flutter run
```

## Common Issues

### Issue: "flutter" not recognized
**Solution:** Restart your terminal after adding to PATH

### Issue: Android licenses not accepted
**Solution:** Run `flutter doctor --android-licenses` and accept all

### Issue: No devices found
**Solution:** 
- Connect Android phone via USB (enable USB debugging)
- OR start Android emulator from Android Studio
- OR use Chrome for web development

## For Our Leaf Area App

Once Flutter is installed:

```bash
cd C:\Users\Administrator\Videos\app\flutter_app
flutter pub get
flutter doctor
flutter run
```

## Time Estimate

- Flutter SDK download: 5 minutes
- Installation & PATH setup: 5 minutes
- Android Studio download: 10-15 minutes
- Android Studio installation: 10 minutes
- Total: ~35-45 minutes

## Alternative: Test Python Prototype First

While Flutter installs, you can test the Python prototype:

```bash
cd python_prototype
python test_installation.py
python example_usage.py
```

This lets you validate the computer vision algorithms work before building the mobile app!

## Need Help?

If you run into issues:
1. Check Flutter's official troubleshooting: https://docs.flutter.dev/get-started/install/windows#troubleshooting
2. Make sure you restarted your terminal
3. Check that Flutter is in your PATH: `echo $env:Path`

