class DiseaseModel {
  final String diseaseName;
  final String confidence;
  final String severity;
  final String quantumStateVector;

  final String pesticideName;
  final String dosage;
  final String applicationMethod;

  // Disease information
  final String cause;
  final List<String> symptoms;

  // Treatment information
  final List<String> organicManagement;
  final List<String> prevention;
  final String treatmentStatus;
  final String source;

  DiseaseModel({
    required this.diseaseName,
    required this.confidence,
    required this.severity,
    required this.quantumStateVector,
    required this.pesticideName,
    required this.dosage,
    required this.applicationMethod,
    this.cause = 'Not available',
    this.symptoms = const [],
    this.organicManagement = const [],
    this.prevention = const [],
    this.treatmentStatus = 'Not available',
    this.source = 'Not provided',
  });
}
