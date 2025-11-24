import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/measurement.dart';
import '../models/reference_object.dart';
import '../services/image_processing_service.dart';
import 'result_screen.dart';

class ProcessingScreen extends StatefulWidget {
  final String imagePath;
  final ReferenceObject referenceObject;

  const ProcessingScreen({
    super.key,
    required this.imagePath,
    required this.referenceObject,
  });

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  String _backgroundType = 'white';
  bool _isProcessing = false;
  ProcessingResult? _result;

  @override
  void initState() {
    super.initState();
    // Auto-process with default settings
    _processImage();
  }

  Future<void> _processImage() async {
    setState(() {
      _isProcessing = true;
      _result = null;
    });

    final service = ImageProcessingService();

    try {
      final result = await service.processImage(
        imagePath: widget.imagePath,
        referenceObject: widget.referenceObject,
        backgroundType: _backgroundType,
      );

      setState(() {
        _result = result;
        _isProcessing = false;
      });

      if (result.errorMessage == null) {
        // Success - navigate to result screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              imagePath: widget.imagePath,
              result: result,
            ),
          ),
        );
      } else {
        // Show error
        _showErrorDialog(result.errorMessage!);
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      _showErrorDialog(e.toString());
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Processing Failed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 16),
            const Text(
              'Try adjusting the background type or retaking the photo.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _processImage();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Processing Image'),
      ),
      body: Column(
        children: [
          // Image preview
          Expanded(
            child: Container(
              color: Colors.black,
              child: Center(
                child: Image.file(
                  File(widget.imagePath),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          // Controls
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_isProcessing)
                  Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        'Processing image...',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Detecting leaf and reference object',
                        style: TextStyle(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Background Type',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'white',
                            label: Text('White'),
                            icon: Icon(Icons.circle, color: Colors.white),
                          ),
                          ButtonSegment(
                            value: 'black',
                            label: Text('Black'),
                            icon: Icon(Icons.circle, color: Colors.black),
                          ),
                          ButtonSegment(
                            value: 'auto',
                            label: Text('Auto'),
                            icon: Icon(Icons.auto_fix_high),
                          ),
                        ],
                        selected: {_backgroundType},
                        onSelectionChanged: (Set<String> selection) {
                          setState(() {
                            _backgroundType = selection.first;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _processImage,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                        child: const Text('Process Image'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

