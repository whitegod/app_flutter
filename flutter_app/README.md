# Leaf Area Measurement App

A professional Flutter application for measuring leaf area in agricultural research using computer vision. This app combines camera functionality, image processing, and database management to provide researchers with a powerful field tool.

## Features

### Core Functionality
- **📷 Camera Integration**: Capture leaf images with real-time camera preview and guidance overlay
- **🔬 Image Processing**: Advanced computer vision algorithms for leaf segmentation and area calculation
- **📏 Reference Object Calibration**: Convert pixel measurements to real-world area (cm²) using reference objects
- **💾 Data Storage**: SQLite database for offline data management
- **📊 Project Management**: Organize measurements into research projects
- **📈 Statistics**: View measurement statistics and trends
- **📤 Data Export**: Export measurements to CSV for analysis in Excel or other tools

### Measurement Capabilities
- Multiple reference object support (2cm square, coins, credit card, custom)
- Color-based object detection (red, green, blue reference objects)
- Multiple background types (white, black, auto-detect)
- Confidence scoring for measurement quality
- Support for complex leaf shapes

### Metadata & Research Features
- Project/trial organization
- Plant ID tagging
- Species identification
- Health status tracking
- GPS location capture
- Custom notes
- Timestamp tracking

## Prerequisites

- Flutter SDK 3.0 or higher
- Android Studio / Xcode for mobile development
- Android 5.0 (API 21) or higher / iOS 12.0 or higher

## Installation

### 1. Clone the Repository

```bash
cd flutter_app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Permissions

**Android** (`android/app/src/main/AndroidManifest.xml`):
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to capture leaf images</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs photo library access to select leaf images</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access to tag measurements</string>
```

### 4. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                   # App entry point
├── models/                     # Data models
│   ├── measurement.dart        # Measurement model
│   ├── project.dart            # Project model
│   └── reference_object.dart   # Reference object definitions
├── providers/                  # State management
│   ├── measurement_provider.dart
│   └── project_provider.dart
├── screens/                    # UI screens
│   ├── home_screen.dart        # Home dashboard
│   ├── camera_screen.dart      # Camera capture
│   ├── processing_screen.dart  # Image processing
│   ├── result_screen.dart      # Measurement results
│   ├── history_screen.dart     # Measurement history
│   ├── projects_screen.dart    # Project management
│   ├── project_detail_screen.dart
│   └── measurement_detail_screen.dart
└── services/                   # Business logic
    ├── database_service.dart   # SQLite operations
    ├── image_processing_service.dart  # CV algorithms
    └── export_service.dart     # CSV export
```

## Usage Guide

### 1. Taking a Measurement

1. Tap **"New Measurement"** on the home screen
2. Select your reference object (default: 2cm red square)
3. Position the leaf flat on a contrasting background
4. Place the reference object next to the leaf
5. Ensure both are in the same plane and camera is overhead
6. Tap the camera button to capture

### 2. Processing the Image

1. The app will automatically detect the leaf and reference object
2. Adjust background type if needed (white/black/auto)
3. View the detected contours overlaid on your image

### 3. Saving Results

1. Review the calculated leaf area and confidence score
2. Add optional metadata:
   - Select a project
   - Enter plant ID
   - Specify species
   - Note health status
   - Add custom notes
3. Tap **"Save Measurement"**

### 4. Managing Projects

1. Go to **Projects** from the home screen
2. Create new projects with names and descriptions
3. View project statistics
4. Export project data to CSV

### 5. Viewing History

1. Tap **"History"** to see all measurements
2. Filter by species or sort by date/area/confidence
3. Tap any measurement to view details
4. Export all measurements to CSV

## Best Practices for Accurate Measurements

### Image Capture
- **Lighting**: Use even, natural lighting. Avoid harsh shadows
- **Background**: Use a solid, high-contrast background (white paper recommended)
- **Camera Position**: Hold camera directly overhead, parallel to the leaf
- **Focus**: Ensure both leaf and reference object are in focus
- **Distance**: Keep consistent distance for all measurements in a study

### Reference Objects
- **Consistency**: Use the same reference object throughout a study
- **Placement**: Keep reference object in the same plane as the leaf
- **Visibility**: Ensure reference object is fully visible and distinct
- **Recommended**: 2cm x 2cm red square printed on paper

### Leaf Preparation
- **Flatten**: Gently flatten leaves to show full area
- **Clean**: Remove dirt or water droplets
- **Damage**: Document any holes or damaged areas in notes
- **Multiple Leaves**: For multiple leaves, process separately for best accuracy

## Data Export & Analysis

The app exports data in CSV format with the following columns:
- Measurement ID
- Timestamp
- Leaf Area (cm²)
- Leaf Area (pixels)
- Reference Area (pixels)
- Calibration Factor
- Confidence Score
- Project ID
- Plant ID
- Species
- Health Status
- GPS Coordinates
- Notes

You can analyze this data in:
- Microsoft Excel
- Google Sheets
- R (for statistical analysis)
- Python (pandas, matplotlib, etc.)
- SPSS
- Any other data analysis software

## Troubleshooting

### Reference Object Not Detected
- Ensure the object has a distinct color (bright red recommended)
- Check that the object is fully visible in the image
- Try adjusting the lighting
- Make sure the object takes up at least 2% of the image

### Leaf Not Detected
- Use a higher contrast background
- Ensure the leaf is fully visible
- Try the "Auto" background detection mode
- Check that the leaf takes up 20-60% of the image

### Low Confidence Score
- Improve lighting to reduce shadows
- Use a flatter leaf
- Ensure leaf takes up appropriate portion of image (20-60%)
- Keep camera perpendicular to leaf surface

### Camera Not Working
- Check app permissions in device settings
- Restart the app
- Restart the device

## Development

### Running Tests
```bash
flutter test
```

### Building for Release

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

## Technology Stack

- **Framework**: Flutter 3.0+
- **Language**: Dart
- **Camera**: camera package
- **Image Processing**: image package (custom CV algorithms)
- **Database**: sqflite (SQLite)
- **State Management**: Provider
- **Location**: geolocator
- **File Sharing**: share_plus
- **Data Export**: csv package

## Roadmap

### Planned Features
- [ ] Machine learning-based segmentation for in-situ measurements
- [ ] Batch processing (multiple leaves in one image)
- [ ] Disease/damage area calculation
- [ ] Species detection using CNN
- [ ] Cloud sync across devices
- [ ] Web dashboard for data visualization
- [ ] Comparative analysis tools
- [ ] Field experiment templates

## Contributing

This is a research tool. Contributions are welcome! Areas for improvement:
- Enhanced CV algorithms
- ML model integration
- UI/UX improvements
- Additional reference objects
- Internationalization

## License

This project is designed for agricultural research and education.

## Citation

If you use this app in your research, please cite:
```
Leaf Area Measurement App
Version 1.0.0
Agricultural Research Computer Vision Tool
2024
```

## Support

For issues, questions, or feature requests, please create an issue in the repository.

## Acknowledgments

This app was designed based on best practices in agricultural research and computer vision, combining practical field experience with modern mobile development techniques.

