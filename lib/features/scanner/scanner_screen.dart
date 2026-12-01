import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  static const String kApiBaseUrl = 'http://127.0.0.1:8000';

  final ImagePicker _picker = ImagePicker();

  Uint8List? _selectedImageBytes;
  String? _selectedImageName;

  bool _isLoading = false;

  Map<String, dynamic>? _predictionResult;
  String? _errorMessage;

  Future<void> _pickAndAnalyzeImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('Selected image is empty.');
      }

      if (!mounted) return;

      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = pickedFile.name;
        _isLoading = true;
        _predictionResult = null;
        _errorMessage = null;
      });

      await _uploadImageForPrediction(bytes, pickedFile.name);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Image selection failed: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _uploadImageForPrediction(
    Uint8List imageBytes,
    String fileName,
  ) async {
    try {
      final uri = Uri.parse('$kApiBaseUrl/predict');

      debugPrint('Uploading image to: $uri');

      final request = http.MultipartRequest('POST', uri);

      request.headers['Accept'] = 'application/json';

      request.files.add(
        http.MultipartFile.fromBytes('file', imageBytes, filename: fileName),
      );

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 90),
      );

      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        throw Exception(
          'Server error ${response.statusCode}: ${response.body}',
        );
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid response from server.');
      }

      if (decoded['success'] != true) {
        throw Exception('Backend prediction failed.');
      }

      final prediction = decoded['prediction'];

      if (prediction is! Map) {
        throw Exception('Invalid prediction data.');
      }

      final predictionData = Map<String, dynamic>.from(prediction);

      if (predictionData['predicted_disease'] == null ||
          predictionData['confidence'] == null) {
        throw Exception('Disease prediction fields are missing.');
      }

      if (!mounted) return;

      setState(() {
        _predictionResult = predictionData;
        _errorMessage = null;
      });
    } catch (e) {
      debugPrint('Prediction error: $e');

      if (!mounted) return;

      setState(() {
        _errorMessage = 'Prediction failed: $e';
        _predictionResult = null;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Map<String, dynamic> _toMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return {};
  }

  List<dynamic> _toList(dynamic value) {
    return value is List ? value : [];
  }

  String _getValue(
    Map<String, dynamic> data,
    String key, [
    String fallback = 'Not provided',
  ]) {
    final value = data[key];

    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  String _formatDiseaseName(String value) {
    return value.replaceAll('___', ' - ').replaceAll('_', ' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quantum Plant Disease Scanner'),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 260,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: _selectedImageBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _selectedImageBytes!,
                        fit: BoxFit.contain,
                        width: double.infinity,
                      ),
                    )
                  : const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.eco, size: 56, color: Colors.green),
                          SizedBox(height: 8),
                          Text('Capture or upload a leaf photo'),
                        ],
                      ),
                    ),
            ),

            const SizedBox(height: 10),

            if (_selectedImageName != null)
              Text(
                'Selected: $_selectedImageName',
                textAlign: TextAlign.center,
              ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading
                        ? null
                        : () => _pickAndAnalyzeImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isLoading
                        ? null
                        : () => _pickAndAnalyzeImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            if (_isLoading)
              const Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text(
                    'Analyzing plant leaf image...',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Please wait while the AI model processes your image.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),

            if (_errorMessage != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade900),
                  ),
                ),
              ),

            if (_predictionResult != null) _buildResultCard(_predictionResult!),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(Map<String, dynamic> data) {
    final disease = data['predicted_disease']?.toString() ?? 'Unknown';

    final confidence = (data['confidence'] as num?)?.toDouble() ?? 0.0;

    final classIndex = data['class_index']?.toString() ?? 'N/A';

    final features = _toList(data['quantum_features'])
        .whereType<num>()
        .map((e) => e.toDouble())
        .toList();

    final status = data['status']?.toString() ?? 'Prediction completed';

    final modelTrained = data['model_trained'] == true;

    final diseaseInfo = _toMap(data['disease_info']);

    final crop = _getValue(diseaseInfo, 'crop', 'Unknown crop');

    final diseaseName = _getValue(
      diseaseInfo,
      'disease',
      _formatDiseaseName(disease),
    );

    final isHealthy =
        diseaseInfo['is_healthy'] == true ||
        disease.toLowerCase().contains('healthy');

    final symptoms = _toList(diseaseInfo['symptoms']);
    final organicManagement = _toList(diseaseInfo['organic_management']);
    final chemicalManagement = _toList(diseaseInfo['chemical_management']);
    final prevention = _toList(diseaseInfo['prevention']);

    final cause = _getValue(diseaseInfo, 'cause');

    final treatmentStatus = _getValue(
      diseaseInfo,
      'chemical_recommendation_status',
      'No verified chemical recommendation available.',
    );

    final displayDisease = isHealthy
        ? '$crop - Healthy'
        : '$crop - $diseaseName';

    final resultColor = isHealthy ? Colors.green : Colors.orange.shade900;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(top: 8, bottom: 24),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isHealthy ? Icons.check_circle : Icons.biotech,
                  color: resultColor,
                  size: 28,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'AI Disease Prediction Result',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            _infoRow('Crop', crop),

            const SizedBox(height: 12),

            const Text(
              'Predicted Disease:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              displayDisease,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: resultColor,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Confidence: ${confidence.toStringAsFixed(2)}%',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            LinearProgressIndicator(
              value: (confidence / 100).clamp(0.0, 1.0),
              minHeight: 9,
              backgroundColor: Colors.grey.shade300,
              color: resultColor,
            ),

            const SizedBox(height: 16),

            _infoRow('Class Index', classIndex),

            const SizedBox(height: 12),

            _messageBox(
              isHealthy
                  ? 'Healthy leaf detected'
                  : 'Potential plant disease detected',
              isHealthy ? Colors.green : Colors.orange,
            ),

            if (!isHealthy) ...[
              const Divider(height: 28),

              _sectionTitle('Disease Symptoms', Icons.visibility),

              _bulletList(
                symptoms,
                emptyMessage: 'No symptom information available.',
              ),

              const SizedBox(height: 20),

              _sectionTitle('Disease Cause', Icons.science),

              Text(cause, style: const TextStyle(fontSize: 14, height: 1.5)),

              const SizedBox(height: 20),

              _sectionTitle('Organic Management', Icons.eco),

              _bulletList(
                organicManagement,
                emptyMessage:
                    'No verified organic management information available.',
              ),

              const SizedBox(height: 20),

              _sectionTitle('Chemical Management', Icons.medication),

              Text(
                treatmentStatus,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),

              const SizedBox(height: 10),

              if (chemicalManagement.isEmpty)
                _messageBox(
                  'No verified pesticide recommendation is available '
                  'for this disease. Do not apply an unverified pesticide.',
                  Colors.orange,
                )
              else
                ...chemicalManagement.map((item) {
                  if (item is! Map) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('• $item'),
                    );
                  }

                  final option = Map<String, dynamic>.from(item);

                  final ingredient = _getValue(
                    option,
                    'active_ingredient',
                    'Unknown active ingredient',
                  );

                  final formulation = _getValue(
                    option,
                    'formulation',
                    'Formulation not specified',
                  );

                  final dosage = _getValue(option, 'reference_dosage');

                  final water = _getValue(option, 'reference_water');

                  final method = _getValue(option, 'application_method');

                  final interval = _getValue(option, 'application_interval');

                  final maximumSprays = _getValue(option, 'maximum_sprays');

                  final phi = _getValue(option, 'pre_harvest_interval');

                  final reEntry = _getValue(option, 're_entry_period');

                  final source = _getValue(
                    option,
                    'source',
                    'Source not provided.',
                  );

                  final sourceUrl = option['source_url']?.toString();

                  return Card(
                    color: Colors.green.shade50,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$ingredient $formulation',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),

                          const Divider(height: 20),

                          _detailRow('Reference dosage', dosage),
                          _detailRow('Water volume', water),
                          _detailRow('Application method', method),
                          _detailRow('Application interval', interval),
                          _detailRow('Maximum sprays', maximumSprays),
                          _detailRow('Pre-harvest interval (PHI)', phi),
                          _detailRow('Re-entry period', reEntry),

                          const Divider(height: 20),

                          const Text(
                            'Reference Source',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),

                          const SizedBox(height: 5),

                          SelectableText(
                            source,
                            style: const TextStyle(fontSize: 13),
                          ),

                          if (sourceUrl != null &&
                              sourceUrl.startsWith('https://')) ...[
                            const SizedBox(height: 6),
                            SelectableText(
                              sourceUrl,
                              style: const TextStyle(
                                color: Colors.blue,
                                fontSize: 13,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 20),

              _sectionTitle('Prevention', Icons.shield),

              _bulletList(
                prevention,
                emptyMessage: 'Follow regular crop monitoring.',
              ),
            ],

            const Divider(height: 28),

            _sectionTitle('AI Model Status', Icons.memory),

            Text('Status: $status'),

            const SizedBox(height: 10),

            Row(
              children: [
                Icon(
                  modelTrained ? Icons.check_circle : Icons.warning,
                  color: modelTrained ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    modelTrained
                        ? 'Trained TensorFlow classifier active'
                        : 'Classifier not trained',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: modelTrained ? Colors.green : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 28),

            _sectionTitle('Quantum Features', Icons.bubble_chart),

            if (features.isEmpty) const Text('No quantum features returned.'),

            ...List.generate(features.length, (index) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Icon(Icons.memory, color: Colors.green, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      'Feature ${index + 1}: '
                      '${features[index].toStringAsFixed(6)}',
                    ),
                  ],
                ),
              );
            }),

            const Divider(height: 28),

            _messageBox(
              'Important: AI predictions are screening results, '
              'not a confirmed laboratory diagnosis. Verify the disease '
              'and current crop-specific pesticide label, registration, '
              'dosage and waiting period with an agricultural expert '
              'before applying chemicals.',
              Colors.blue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(
              '$title:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(height: 1.4))),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.green, size: 22),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 105,
          child: Text(
            '$title:',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(child: Text(value)),
      ],
    );
  }

  Widget _bulletList(List<dynamic> items, {required String emptyMessage}) {
    if (items.isEmpty) {
      return Text(emptyMessage, style: TextStyle(color: Colors.grey.shade700));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.toString(),
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _messageBox(String message, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
      ),
    );
  }
}
