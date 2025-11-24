# Getting Started with Leaf Area Measurement App

A step-by-step guide to get you up and running quickly.

## Prerequisites Check

Before starting, ensure you have:

- [ ] Computer with Windows/Mac/Linux
- [ ] Python 3.8+ installed (for prototype)
- [ ] Flutter SDK 3.0+ installed (for mobile app)
- [ ] Android Studio or Xcode (for mobile development)
- [ ] A smartphone with camera (Android 5.0+ or iOS 12.0+)
- [ ] White paper for background
- [ ] Red square (2cm x 2cm) for reference

## Part 1: Python Prototype (30 minutes)

This helps you understand the algorithms before using the mobile app.

### Step 1: Set Up Python Environment

```bash
# Navigate to prototype folder
cd python_prototype

# Install dependencies
pip install opencv-python numpy

# Or use requirements.txt
pip install -r requirements.txt
```

### Step 2: Prepare Your First Test Image

1. **Create Reference Object**:
   - Cut a 2cm x 2cm square from paper
   - Color it bright red
   - Verify size with a ruler

2. **Take Test Photo**:
   - Place a leaf on white paper
   - Place red square next to it
   - Take photo from directly overhead
   - Save as `sample_leaf.jpg` in `python_prototype/` folder

### Step 3: Run Your First Measurement

```bash
python leaf_area_calculator.py
```

Edit `leaf_area_calculator.py` to update the image path:
```python
image_path = "sample_leaf.jpg"  # Your image file
```

### Step 4: Interpret Results

You should see:
- ✅ Leaf area in cm²
- ✅ Confidence score (aim for > 0.7)
- ✅ Visualization with detected contours

**Troubleshooting:**
- If no detection: Check lighting and contrast
- If low confidence: Flatten leaf, improve lighting
- If wrong area: Verify reference object size

## Part 2: Flutter Mobile App (1-2 hours)

### Step 1: Set Up Flutter

```bash
# Check Flutter installation
flutter doctor

# Navigate to app folder
cd flutter_app

# Get dependencies
flutter pub get
```

### Step 2: Configure Permissions

**For Android Testing:**

The `AndroidManifest.xml` is already configured with:
- Camera permission
- Storage permission
- Location permission

**For iOS Testing:**

Edit `ios/Runner/Info.plist` and add:
```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to capture leaf images</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs photo library access</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access for metadata</string>
```

### Step 3: Connect Your Device

**Android:**
1. Enable Developer Options on your phone
2. Enable USB Debugging
3. Connect via USB
4. Run `flutter devices` to verify

**iOS:**
1. Connect iPhone via USB
2. Trust the computer
3. Open Xcode and sign the app
4. Run `flutter devices` to verify

### Step 4: Run the App

```bash
flutter run
```

The app will install and launch on your device!

## Part 3: Your First Mobile Measurement (10 minutes)

### Step 1: Create a Project

1. Open the app
2. Tap "Projects"
3. Tap the + button
4. Name it: "Test Project"
5. Add description: "Learning to use the app"
6. Tap "Create"

### Step 2: Take Your First Measurement

1. Return to home screen
2. Tap "New Measurement"
3. Select reference object: "2cm Square"
4. Position your phone overhead
5. Place leaf and red square on white paper
6. Frame both objects in view
7. Tap capture button

### Step 3: Review and Save

1. App processes the image automatically
2. Review the detected leaf area
3. Check confidence score
4. Add metadata:
   - Select "Test Project"
   - Enter plant ID: "Leaf-001"
   - Enter species name
   - Add notes: "First test measurement"
5. Tap "Save Measurement"

### Step 4: View Your Data

1. Go to "History"
2. See your measurement
3. Tap to view details
4. Go to "Projects"
5. Open "Test Project"
6. See statistics

### Step 5: Export Data

1. In History or Project detail
2. Tap export icon (📤)
3. Share CSV file
4. Open in Excel/Sheets

## Quick Tips for Success

### For Accurate Measurements:
✅ Use white paper background
✅ Keep camera perpendicular to leaf
✅ Ensure even lighting
✅ Flatten the leaf
✅ Keep reference object visible
✅ Take photo from 30-50cm distance

### Common Mistakes to Avoid:
❌ Shadows on leaf or reference
❌ Leaf and reference at different heights
❌ Blurry photos
❌ Reference object too small
❌ Leaf taking up entire frame

## Practice Exercise

Measure the same leaf 5 times:

1. Take 5 photos of the same leaf
2. Process each one
3. Compare results
4. Calculate average and standard deviation
5. Check repeatability (should be CV < 5%)

Expected results for good technique:
- Similar leaf areas (±2-3%)
- Confidence scores > 0.7
- Consistent reference detection

## Next Steps

Once comfortable with basic measurements:

1. **Field Testing**:
   - Take app to the field
   - Practice with different species
   - Try various leaf shapes and sizes

2. **Data Management**:
   - Create projects for different experiments
   - Practice exporting and analyzing data
   - Set up a consistent naming system

3. **Advanced Features**:
   - Try different reference objects
   - Use GPS tagging
   - Experiment with metadata fields
   - Test different background types

4. **Validation**:
   - Compare with manual measurements
   - Test against known-area objects
   - Document accuracy for your conditions

## Getting Help

If you encounter issues:

1. Check the troubleshooting section in READMEs
2. Verify all prerequisites are installed
3. Review error messages carefully
4. Test with the Python prototype first
5. Ensure permissions are granted

## Checklist: Ready for Production Use

Before using in actual research:

- [ ] Successfully measured 10+ test leaves
- [ ] Validated against manual measurements
- [ ] Achieved confidence scores > 0.7
- [ ] Tested data export workflow
- [ ] Established reference object protocol
- [ ] Documented measurement procedures
- [ ] Trained all team members
- [ ] Set up backup procedures

## Time Estimates

- **Setup**: 30-60 minutes
- **First measurement**: 5 minutes
- **Become proficient**: 2-3 hours of practice
- **Field deployment**: After 20-30 practice measurements

## Resources

- `README.md` - Complete project overview
- `python_prototype/README.md` - Algorithm details
- `flutter_app/README.md` - App documentation
- `test_images_guide.md` - Test image creation

## Success Metrics

You're ready when you can:
- ✅ Take a measurement in under 2 minutes
- ✅ Consistently get confidence scores > 0.7
- ✅ Results match manual measurements within 5%
- ✅ Export and analyze data in Excel
- ✅ Troubleshoot common issues independently

---

**Welcome to the world of digital leaf area measurement! Happy measuring! 🌿📏**

