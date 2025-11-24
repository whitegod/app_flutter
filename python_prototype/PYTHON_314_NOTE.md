# Python 3.14 Compatibility Note

## What Happened

You successfully installed the dependencies on **Python 3.14** (alpha/beta), but encountered an issue where NumPy tried to build from source instead of using a pre-built wheel.

## The Problem

The error you saw:
```
fatal error C1083: Cannot open include file: 'stdalign.h': No such file or directory
```

This happens because:
1. Python 3.14 is very new (alpha/beta release)
2. NumPy doesn't have pre-built wheels for Python 3.14 yet
3. Building from source requires specific C11 compiler features

## The Solution

We fixed it by installing OpenCV with the `--only-binary` flag:
```bash
python -m pip install opencv-python --only-binary :all:
```

This forced pip to:
- Use only pre-built wheels (no source compilation)
- Find compatible versions
- Install NumPy 2.3.5 (which works with Python 3.14)

## For Production Use

**Recommended:** Use Python 3.12 or 3.13 for better stability and package compatibility.

To check your Python version:
```bash
python --version
```

To download a stable Python version:
- https://www.python.org/downloads/

## Current Status

✅ **Your installation works!** You can use the leaf area calculator with:
- Python 3.14
- OpenCV 4.11.0
- NumPy 2.3.5

## If You Have Issues

If you encounter other compatibility issues with Python 3.14:

1. **Option 1:** Continue using Python 3.14 (you're already set up!)
2. **Option 2:** Install Python 3.12 or 3.13 for better package support
3. **Option 3:** Use a virtual environment:
   ```bash
   python -m venv leaf_env
   # On Windows:
   leaf_env\Scripts\activate
   # On Mac/Linux:
   source leaf_env/bin/activate
   
   pip install opencv-python
   ```

## Why Python 3.14 Works Now

The key packages (OpenCV and NumPy) have updated to support Python 3.14:
- NumPy 2.3.5 includes Python 3.14 support
- OpenCV 4.11.0 is compatible with modern NumPy versions

You're good to go! 🎉

