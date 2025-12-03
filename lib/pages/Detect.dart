import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class DiseaseDetectionPage extends StatefulWidget {
  const DiseaseDetectionPage({super.key});

  @override
  State<DiseaseDetectionPage> createState() => _DiseaseDetectionPageState();
}

class _DiseaseDetectionPageState extends State<DiseaseDetectionPage> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisResult;

  Interpreter? _interpreter;
  List<String>? _labels;
  int _inputSize = 224;

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      final labelsData =
          await DefaultAssetBundle.of(context).loadString('assets/labels.txt');
      _labels = labelsData.split('\n').map((label) => label.trim()).where((label) => label.isNotEmpty).toList();

      _interpreter = await Interpreter.fromAsset('assets/model.tflite');

      var inputTensor = _interpreter!.getInputTensor(0);
      _inputSize = inputTensor.shape[1];

      print('Model loaded successfully. Input size: $_inputSize, Labels: ${_labels?.length}');
    } catch (e) {
      print("Error loading model: $e");
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _analysisResult = null;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null || _interpreter == null || _labels == null) return;

    setState(() => _isAnalyzing = true);

    final imageBytes = await _selectedImage!.readAsBytes();
    img.Image? originalImage = img.decodeImage(imageBytes);
    if (originalImage == null) {
      setState(() => _isAnalyzing = false);
      return;
    }

    img.Image resizedImage =
        img.copyResize(originalImage, width: _inputSize, height: _inputSize);

    var resizedImageBytes = resizedImage.getBytes(order: img.ChannelOrder.rgb);
    // The model expects a Uint8List, not a normalized Float32List.
    var input = Uint8List.fromList(resizedImageBytes);

    var reshapedInput = input.reshape([1, _inputSize, _inputSize, 3]);
    // For a quantized model, the output buffer should be of type Uint8List.
    var output = Uint8List(_labels!.length).reshape([1, _labels!.length]);

    _interpreter!.run(reshapedInput, output);

    // Convert the integer scores (0-255) to double probabilities (0.0-1.0)
    // First, cast the dynamic list to a list of integers.
    List<int> intScores = List<int>.from(output[0]);
    List<double> outputScores = intScores.map((score) => score / 255.0).toList();

    double maxScore = 0;
    int maxScoreIndex = -1;
    for (int i = 0; i < outputScores.length; i++) {
      if (outputScores[i] > maxScore) {
        maxScore = outputScores[i];
        maxScoreIndex = i;
      }
    }

    // Using the result structure from your example
    setState(() {
      _analysisResult = {
        'disease': _labels![maxScoreIndex],
        'confidence': (maxScore * 100),
      };
      _isAnalyzing = false;
    });
  }

  @override
  void dispose() {
    _interpreter?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Disease Detection'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Upload Section
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                          color: Color(0xFFE8F5E8), shape: BoxShape.circle),
                      child: const Icon(Icons.camera_alt, size: 48, color: Color(0xFF2E7D32)),
                    ),
                    const SizedBox(height: 16),
                    const Text('Upload Plant Image',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                    ),
                    const SizedBox(height: 8),
                    const Text('For disease detection, please upload an image of the plant\'s leaf.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Camera'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Gallery'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2196F3),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Image Preview
            if (_selectedImage != null) ...[
              const SizedBox(height: 20),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('Selected Image',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_selectedImage!, height: 200, width: double.infinity, fit: BoxFit.cover),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isAnalyzing ? null : _analyzeImage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 4,
                          ),
                          child: _isAnalyzing
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(width: 20, height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                                    ),
                                    SizedBox(width: 12),
                                    Text('Analyzing Image...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  ],
                                )
                              : const Text('Analyze Image', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            // Analysis Results
            if (_analysisResult != null) ...[
              const SizedBox(height: 20),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Analysis Results',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                      ),
                      const SizedBox(height: 20),
                      _buildInfoCard('🦠 Disease Detected', _analysisResult!['disease'], Colors.red),
                      _buildInfoCard('📊 Confidence Level', '${(_analysisResult!['confidence'] as double).toStringAsFixed(2)}%', Colors.blue),
                    ],
                  ),
                ),
              ),
            ],
                  ],
                ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          Expanded(
            flex: 3,
            child: Text(value,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color),
              textAlign: TextAlign.right,
            ),
          ),
          
        ],
      ),
    );
  }
}