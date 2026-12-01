import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'disease_model.dart';

class AnalysisService {
  static const String _baseUrl = 'http://127.0.0.1:8000';

  static const Duration _timeout = Duration(seconds: 90);

  Future<DiseaseModel> analyzeCropImage(Uint8List bytes) async {
    try {
      if (bytes.isEmpty) {
        throw Exception('No image selected.');
      }

      final uri = Uri.parse('$_baseUrl/predict');

      final request = http.MultipartRequest('POST', uri);

      request.headers['Accept'] = 'application/json';

      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: 'crop_scan.jpg'),
      );

      final streamedResponse = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        throw Exception(
          'Server error ${response.statusCode}: ${response.body}',
        );
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (data['success'] != true) {
        throw Exception('Disease prediction was unsuccessful.');
      }

      final Map<String, dynamic> prediction = Map<String, dynamic>.from(
        data['prediction'] ?? {},
      );

      final Map<String, dynamic> diseaseInfo = Map<String, dynamic>.from(
        prediction['disease_info'] ?? {},
      );

      final String predictedDisease =
          prediction['predicted_disease']?.toString() ?? 'Unknown disease';

      final String crop = diseaseInfo['crop']?.toString() ?? '';

      final String disease =
          diseaseInfo['disease']?.toString() ?? predictedDisease;

      final bool isHealthy = diseaseInfo['is_healthy'] == true;

      final dynamic confidenceValue = prediction['confidence'];

      String confidence = 'Not available';

      if (confidenceValue is num) {
        final double percentage =
            (confidenceValue <= 1 ? confidenceValue * 100 : confidenceValue)
                .toDouble();

        confidence = '${percentage.toStringAsFixed(2)}%';
      }

      final List<dynamic> chemicalOptions =
          diseaseInfo['chemical_management'] is List
          ? diseaseInfo['chemical_management']
          : [];

      String pesticideName = 'No verified pesticide recommendation';
      String dosage = 'Not available';

      String chemicalDetails = '';

      if (chemicalOptions.isNotEmpty) {
        final Map<String, dynamic> firstOption = Map<String, dynamic>.from(
          chemicalOptions.first,
        );

        final String activeIngredient =
            firstOption['active_ingredient']?.toString() ?? '';

        final String formulation = firstOption['formulation']?.toString() ?? '';

        pesticideName = '$activeIngredient $formulation'.trim();

        final String referenceDosage =
            firstOption['reference_dosage']?.toString() ?? 'Not specified';

        final String referenceWater =
            firstOption['reference_water']?.toString() ?? '';

        dosage = referenceWater.isEmpty
            ? referenceDosage
            : '$referenceDosage in $referenceWater';

        final String applicationMethod =
            firstOption['application_method']?.toString() ?? 'Not specified';

        final String applicationInterval =
            firstOption['application_interval']?.toString() ?? 'Not specified';

        final String maximumSprays =
            firstOption['maximum_sprays']?.toString() ?? 'Not specified';

        final String preHarvestInterval =
            firstOption['pre_harvest_interval']?.toString() ?? 'Not specified';

        final String reEntryPeriod =
            firstOption['re_entry_period']?.toString() ?? 'Not specified';

        final String source =
            firstOption['source']?.toString() ?? 'Source not provided';

        chemicalDetails =
            '''
Active ingredient: $activeIngredient
Formulation: $formulation
Reference dosage: $referenceDosage
Water volume: $referenceWater
Application method: $applicationMethod
Application interval: $applicationInterval
Maximum sprays: $maximumSprays
Pre-harvest interval: $preHarvestInterval
Re-entry period: $reEntryPeriod
Source: $source
''';
      }

      final List<dynamic> organicOptions =
          diseaseInfo['organic_management'] is List
          ? diseaseInfo['organic_management']
          : [];

      final String organicManagement = organicOptions.isEmpty
          ? 'No verified organic management information available.'
          : organicOptions.map((item) => '• $item').join('\n');

      final List<dynamic> preventionOptions = diseaseInfo['prevention'] is List
          ? diseaseInfo['prevention']
          : [];

      final String prevention = preventionOptions.isEmpty
          ? 'Follow regular crop monitoring.'
          : preventionOptions.map((item) => '• $item').join('\n');

      final String treatmentStatus =
          diseaseInfo['chemical_recommendation_status']?.toString() ??
          'No verified chemical recommendation available.';

      final List<dynamic> symptoms = diseaseInfo['symptoms'] is List
          ? diseaseInfo['symptoms']
          : [];

      final String symptomText = symptoms.isEmpty
          ? 'No symptom information available.'
          : symptoms.map((item) => '• $item').join('\n');

      final String cause = diseaseInfo['cause']?.toString() ?? 'Not available';

      final List<dynamic> features = prediction['quantum_features'] ?? [];

      final String featureText = features
          .whereType<num>()
          .map((value) => value.toStringAsFixed(6))
          .join(', ');

      final String status =
          prediction['status']?.toString() ?? 'Prediction completed';

      final String applicationInformation = isHealthy
          ? 'No disease detected. Continue regular crop monitoring.'
          : '''
Disease Symptoms:
$symptomText

Disease Cause:
$cause

Organic Management:
$organicManagement

Chemical Recommendation Status:
$treatmentStatus

Chemical Management:
${chemicalOptions.isEmpty ? 'No verified pesticide recommendation is available. Do not apply an unverified pesticide.' : chemicalDetails}

Prevention:
$prevention

Important: Verify current product registration, crop label,
recommended dose, waiting period and local agricultural guidance
before applying any pesticide.
''';

      return DiseaseModel(
        diseaseName: isHealthy ? '$crop - Healthy' : '$crop - $disease',
        confidence: confidence,
        severity: isHealthy
            ? 'Healthy'
            : 'Disease detected - verify with an agricultural expert',
        quantumStateVector: featureText.isEmpty
            ? status
            : 'Quantum Features: $featureText',
        pesticideName: isHealthy ? 'No pesticide required' : pesticideName,
        dosage: isHealthy ? 'Not required' : dosage,
        applicationMethod: applicationInformation,
      );
    } catch (e, stackTrace) {
      debugPrint('Prediction error: $e');
      debugPrintStack(stackTrace: stackTrace);

      return DiseaseModel(
        diseaseName: 'Connection Error',
        confidence: '0.0',
        severity: 'Unknown',
        quantumStateVector: 'Prediction failed',
        pesticideName: 'Not Available',
        dosage: 'N/A',
        applicationMethod: e.toString(),
      );
    }
  }

  Future<bool> checkBackendConnection() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/health'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'] == 'connected';
      }

      return false;
    } catch (e) {
      debugPrint('Backend connection failed: $e');
      return false;
    }
  }
}
