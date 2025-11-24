import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '../models/measurement.dart';
import '../models/reference_object.dart';

class ProcessingResult {
  final double leafAreaCm2;
  final int leafAreaPixels;
  final int referenceAreaPixels;
  final double calibrationFactor;
  final double confidenceScore;
  final Uint8List? visualizedImage;
  final String? errorMessage;

  ProcessingResult({
    required this.leafAreaCm2,
    required this.leafAreaPixels,
    required this.referenceAreaPixels,
    required this.calibrationFactor,
    required this.confidenceScore,
    this.visualizedImage,
    this.errorMessage,
  });
}

class ImageProcessingService {
  // HSV color ranges for different colors
  static const Map<ReferenceColor, Map<String, List<int>>> colorRanges = {
    ReferenceColor.red: {
      'lower1': [0, 100, 100],
      'upper1': [10, 255, 255],
      'lower2': [160, 100, 100],
      'upper2': [180, 255, 255],
    },
    ReferenceColor.green: {
      'lower': [40, 40, 40],
      'upper': [80, 255, 255],
    },
    ReferenceColor.blue: {
      'lower': [100, 100, 100],
      'upper': [130, 255, 255],
    },
  };

  Future<ProcessingResult> processImage({
    required String imagePath,
    required ReferenceObject referenceObject,
    required String backgroundType, // 'white', 'black', or 'auto'
  }) async {
    try {
      // Load image
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw Exception('Image file not found');
      }

      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('Failed to decode image');
      }

      // Step 1: Preprocess
      final blurred = _gaussianBlur(image, 5);

      // Step 2: Detect reference object
      final refResult = _detectReferenceObject(blurred, referenceObject.color);
      
      if (refResult['area'] == 0) {
        throw Exception('Reference object not detected. Please ensure it is visible and has the correct color.');
      }

      final refAreaPixels = refResult['area'] as int;

      // Step 3: Calculate calibration factor
      final calibrationFactor = referenceObject.areaCm2 / refAreaPixels;

      // Step 4: Detect leaf
      final leafResult = _detectLeaf(blurred, backgroundType);

      if (leafResult['area'] == 0) {
        throw Exception('Leaf not detected. Please ensure the leaf is on a contrasting background.');
      }

      final leafAreaPixels = leafResult['area'] as int;

      // Step 5: Calculate leaf area in cm²
      final leafAreaCm2 = leafAreaPixels * calibrationFactor;

      // Step 6: Calculate confidence score
      final confidence = _calculateConfidence(
        leafAreaPixels,
        image.width * image.height,
      );

      // Step 7: Create visualization
      final visualized = _visualizeResults(
        image,
        leafResult['contour'] as List<Point>,
        refResult['contour'] as List<Point>,
      );

      return ProcessingResult(
        leafAreaCm2: leafAreaCm2,
        leafAreaPixels: leafAreaPixels,
        referenceAreaPixels: refAreaPixels,
        calibrationFactor: calibrationFactor,
        confidenceScore: confidence,
        visualizedImage: img.encodePng(visualized),
      );
    } catch (e) {
      return ProcessingResult(
        leafAreaCm2: 0,
        leafAreaPixels: 0,
        referenceAreaPixels: 0,
        calibrationFactor: 0,
        confidenceScore: 0,
        errorMessage: e.toString(),
      );
    }
  }

  img.Image _gaussianBlur(img.Image image, int radius) {
    return img.gaussianBlur(image, radius: radius);
  }

  Map<String, dynamic> _detectReferenceObject(
    img.Image image,
    ReferenceColor color,
  ) {
    // Convert to HSV and apply color threshold
    final mask = _createColorMask(image, color);

    // Find contours and get the largest one
    final contours = _findContours(mask);

    if (contours.isEmpty) {
      return {'area': 0, 'contour': <Point>[]};
    }

    // Get largest contour
    final largest = contours.reduce((a, b) => a.length > b.length ? a : b);
    final area = _calculateContourArea(largest);

    return {'area': area, 'contour': largest};
  }

  Map<String, dynamic> _detectLeaf(img.Image image, String backgroundType) {
    img.Image mask;

    if (backgroundType == 'white') {
      // Detect non-white pixels
      mask = _createInverseMask(image, isWhite: true);
    } else if (backgroundType == 'black') {
      // Detect non-black pixels
      mask = _createInverseMask(image, isWhite: false);
    } else {
      // Auto-detect: assume green leaf
      mask = _createGreenMask(image);
    }

    // Find contours
    final contours = _findContours(mask);

    if (contours.isEmpty) {
      return {'area': 0, 'contour': <Point>[]};
    }

    // Get largest contour
    final largest = contours.reduce((a, b) => a.length > b.length ? a : b);
    final area = _calculateContourArea(largest);

    return {'area': area, 'contour': largest};
  }

  img.Image _createColorMask(img.Image image, ReferenceColor color) {
    final mask = img.Image(width: image.width, height: image.height);

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();

        final hsv = _rgbToHsv(r, g, b);

        bool inRange = false;

        if (color == ReferenceColor.red) {
          // Red has two ranges in HSV
          inRange = (hsv[0] >= 0 && hsv[0] <= 10 && hsv[1] >= 100 && hsv[2] >= 100) ||
                   (hsv[0] >= 160 && hsv[0] <= 180 && hsv[1] >= 100 && hsv[2] >= 100);
        } else if (color == ReferenceColor.green) {
          inRange = hsv[0] >= 40 && hsv[0] <= 80 && hsv[1] >= 40 && hsv[2] >= 40;
        } else if (color == ReferenceColor.blue) {
          inRange = hsv[0] >= 100 && hsv[0] <= 130 && hsv[1] >= 100 && hsv[2] >= 100;
        }

        mask.setPixel(x, y, inRange ? img.ColorRgb8(255, 255, 255) : img.ColorRgb8(0, 0, 0));
      }
    }

    return mask;
  }

  img.Image _createInverseMask(img.Image image, {required bool isWhite}) {
    final mask = img.Image(width: image.width, height: image.height);

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();

        bool isBackground;
        if (isWhite) {
          // Consider white if all channels > 200
          isBackground = r > 200 && g > 200 && b > 200;
        } else {
          // Consider black if all channels < 50
          isBackground = r < 50 && g < 50 && b < 50;
        }

        mask.setPixel(x, y, !isBackground ? img.ColorRgb8(255, 255, 255) : img.ColorRgb8(0, 0, 0));
      }
    }

    return mask;
  }

  img.Image _createGreenMask(img.Image image) {
    final mask = img.Image(width: image.width, height: image.height);

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();

        final hsv = _rgbToHsv(r, g, b);

        // Green leaf range
        final isGreen = hsv[0] >= 25 && hsv[0] <= 85 && hsv[1] >= 40 && hsv[2] >= 40;

        mask.setPixel(x, y, isGreen ? img.ColorRgb8(255, 255, 255) : img.ColorRgb8(0, 0, 0));
      }
    }

    return mask;
  }

  List<int> _rgbToHsv(int r, int g, int b) {
    final rNorm = r / 255.0;
    final gNorm = g / 255.0;
    final bNorm = b / 255.0;

    final max = [rNorm, gNorm, bNorm].reduce((a, b) => a > b ? a : b);
    final min = [rNorm, gNorm, bNorm].reduce((a, b) => a < b ? a : b);
    final diff = max - min;

    double h = 0;
    if (diff != 0) {
      if (max == rNorm) {
        h = 60 * (((gNorm - bNorm) / diff) % 6);
      } else if (max == gNorm) {
        h = 60 * (((bNorm - rNorm) / diff) + 2);
      } else {
        h = 60 * (((rNorm - gNorm) / diff) + 4);
      }
    }
    if (h < 0) h += 360;

    final s = max == 0 ? 0 : (diff / max) * 255;
    final v = max * 255;

    return [h.toInt(), s.toInt(), v.toInt()];
  }

  List<List<Point>> _findContours(img.Image mask) {
    // Simplified contour detection using edge following
    final contours = <List<Point>>[];
    final visited = List.generate(
      mask.height,
      (_) => List.filled(mask.width, false),
    );

    for (int y = 1; y < mask.height - 1; y++) {
      for (int x = 1; x < mask.width - 1; x++) {
        final pixel = mask.getPixel(x, y);
        if (pixel.r > 128 && !visited[y][x]) {
          final contour = _traceContour(mask, x, y, visited);
          if (contour.length > 50) {
            // Minimum contour size
            contours.add(contour);
          }
        }
      }
    }

    return contours;
  }

  List<Point> _traceContour(img.Image mask, int startX, int startY, List<List<bool>> visited) {
    final contour = <Point>[];
    final queue = <Point>[Point(startX, startY)];

    while (queue.isNotEmpty) {
      final point = queue.removeAt(0);
      final x = point.x;
      final y = point.y;

      if (x < 0 || x >= mask.width || y < 0 || y >= mask.height) continue;
      if (visited[y][x]) continue;

      final pixel = mask.getPixel(x, y);
      if (pixel.r < 128) continue;

      visited[y][x] = true;
      contour.add(point);

      // Add neighbors (8-connectivity)
      for (int dy = -1; dy <= 1; dy++) {
        for (int dx = -1; dx <= 1; dx++) {
          if (dx == 0 && dy == 0) continue;
          queue.add(Point(x + dx, y + dy));
        }
      }
    }

    return contour;
  }

  int _calculateContourArea(List<Point> contour) {
    if (contour.length < 3) return 0;

    // Use the shoelace formula
    double area = 0;
    for (int i = 0; i < contour.length; i++) {
      final j = (i + 1) % contour.length;
      area += contour[i].x * contour[j].y;
      area -= contour[j].x * contour[i].y;
    }

    return (area.abs() / 2).toInt();
  }

  double _calculateConfidence(int leafArea, int imageArea) {
    final areaRatio = leafArea / imageArea;

    // Ideal: leaf takes up 20-60% of image
    double sizeScore;
    if (areaRatio >= 0.2 && areaRatio <= 0.6) {
      sizeScore = 1.0;
    } else if (areaRatio >= 0.1 && areaRatio < 0.2 || areaRatio > 0.6 && areaRatio <= 0.7) {
      sizeScore = 0.7;
    } else {
      sizeScore = 0.4;
    }

    return sizeScore;
  }

  img.Image _visualizeResults(
    img.Image image,
    List<Point> leafContour,
    List<Point> refContour,
  ) {
    final output = img.Image.from(image);

    // Draw leaf contour in green
    for (final point in leafContour) {
      if (point.x >= 0 && point.x < output.width &&
          point.y >= 0 && point.y < output.height) {
        output.setPixel(point.x, point.y, img.ColorRgb8(0, 255, 0));
      }
    }

    // Draw reference contour in red
    for (final point in refContour) {
      if (point.x >= 0 && point.x < output.width &&
          point.y >= 0 && point.y < output.height) {
        output.setPixel(point.x, point.y, img.ColorRgb8(255, 0, 0));
      }
    }

    return output;
  }
}

class Point {
  final int x;
  final int y;

  Point(this.x, this.y);
}

