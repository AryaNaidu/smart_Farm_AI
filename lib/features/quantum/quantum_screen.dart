import 'package:flutter/material.dart';

class CropYieldData {
  final String name;
  final double yieldPerAcre;
  final String season;
  final String unit;
  final IconData icon;

  const CropYieldData({
    required this.name,
    required this.yieldPerAcre,
    required this.season,
    required this.unit,
    required this.icon,
  });
}

class QuantumScreen extends StatefulWidget {
  const QuantumScreen({super.key});

  @override
  State<QuantumScreen> createState() => _QuantumScreenState();
}

class _QuantumScreenState extends State<QuantumScreen> {
  final TextEditingController _areaController = TextEditingController(
    text: '1',
  );

  final TextEditingController _priceController = TextEditingController(
    text: '2500',
  );

  final TextEditingController _yieldController = TextEditingController();

  final List<CropYieldData> crops = const [
    CropYieldData(
      name: 'Paddy',
      yieldPerAcre: 20,
      season: 'Kharif / Rabi',
      unit: 'quintals',
      icon: Icons.grass,
    ),
    CropYieldData(
      name: 'Maize',
      yieldPerAcre: 25,
      season: 'Kharif / Rabi',
      unit: 'quintals',
      icon: Icons.grain,
    ),
    CropYieldData(
      name: 'Ragi',
      yieldPerAcre: 8,
      season: 'Kharif',
      unit: 'quintals',
      icon: Icons.grass,
    ),
    CropYieldData(
      name: 'Jowar',
      yieldPerAcre: 10,
      season: 'Kharif / Rabi',
      unit: 'quintals',
      icon: Icons.grain,
    ),
    CropYieldData(
      name: 'Wheat',
      yieldPerAcre: 15,
      season: 'Rabi',
      unit: 'quintals',
      icon: Icons.grass,
    ),
    CropYieldData(
      name: 'Groundnut',
      yieldPerAcre: 8,
      season: 'Kharif / Rabi',
      unit: 'quintals',
      icon: Icons.spa,
    ),
    CropYieldData(
      name: 'Cotton',
      yieldPerAcre: 8,
      season: 'Kharif',
      unit: 'quintals',
      icon: Icons.eco,
    ),
    CropYieldData(
      name: 'Tomato',
      yieldPerAcre: 100,
      season: 'Year-round (varies)',
      unit: 'quintals',
      icon: Icons.local_florist,
    ),
    CropYieldData(
      name: 'Potato',
      yieldPerAcre: 80,
      season: 'Rabi',
      unit: 'quintals',
      icon: Icons.eco,
    ),
    CropYieldData(
      name: 'Onion',
      yieldPerAcre: 60,
      season: 'Rabi / Kharif',
      unit: 'quintals',
      icon: Icons.spa,
    ),
  ];

  final Map<String, Map<String, String>> growingGuides = {
    'Paddy': {
      'temperature': '20–35°C',
      'soil': 'Clayey and alluvial soil',
      'ph': '5.5–7.0',
      'water': 'High water requirement',
      'sunlight': '6–8 hours daily',
      'season': 'Kharif and Rabi',
      'fertilizer': 'Nitrogen, phosphorus and potassium based on soil testing.',
      'suggestion': 'Maintain suitable water levels, use healthy seedlings and avoid excessive nitrogen.',
      'prevention': 'Monitor for blast and bacterial leaf blight. Use healthy seeds and maintain field hygiene.',
    },
    'Maize': {
      'temperature': '18–32°C',
      'soil': 'Well-drained loamy soil',
      'ph': '5.5–7.5',
      'water': 'Moderate; critical during flowering',
      'sunlight': '6–8 hours daily',
      'season': 'Kharif and Rabi',
      'fertilizer': 'Balanced NPK based on soil testing.',
      'suggestion': 'Avoid waterlogging and provide adequate moisture during flowering and grain filling.',
      'prevention': 'Monitor fall armyworm regularly. Remove heavily affected plant parts and seek local agricultural advice.',
    },
    'Ragi': {
      'temperature': '20–30°C',
      'soil': 'Red and well-drained loamy soil',
      'ph': '5.0–7.5',
      'water': 'Low to moderate',
      'sunlight': 'Full sunlight',
      'season': 'Mainly Kharif',
      'fertilizer':
          'Use organic manure and recommended NPK based on soil testing.',
      'suggestion': 'Suitable for relatively dry areas. Avoid waterlogging and use locally recommended varieties.',
      'prevention':
          'Monitor for blast disease and maintain suitable plant spacing.',
    },
    'Jowar': {
      'temperature': '25–32°C',
      'soil': 'Black and well-drained soil',
      'ph': '5.5–8.0',
      'water': 'Low to moderate',
      'sunlight': 'Full sunlight',
      'season': 'Kharif and Rabi',
      'fertilizer': 'Balanced NPK according to soil test.',
      'suggestion':
          'Use suitable drought-tolerant varieties where rainfall is low.',
      'prevention': 'Monitor shoot fly and stem borer. Remove crop residues after harvest.',
    },
    'Wheat': {
      'temperature': '10–25°C',
      'soil': 'Fertile loamy soil',
      'ph': '6.0–7.5',
      'water': 'Moderate',
      'sunlight': 'Full sunlight',
      'season': 'Rabi',
      'fertilizer': 'Nitrogen and phosphorus based on soil testing.',
      'suggestion': 'Sow at the recommended time and provide irrigation at critical growth stages.',
      'prevention': 'Monitor for rust diseases and use resistant varieties recommended for your region.',
    },
    'Groundnut': {
      'temperature': '20–30°C',
      'soil': 'Sandy loam and well-drained soil',
      'ph': '5.5–7.0',
      'water': 'Moderate',
      'sunlight': 'Full sunlight',
      'season': 'Kharif and Rabi',
      'fertilizer':
          'Phosphorus, potassium and calcium as recommended by soil testing.',
      'suggestion': 'Avoid waterlogging and maintain suitable soil moisture during pegging.',
      'prevention': 'Use healthy seeds and monitor leaf spots and stem rot.',
    },
    'Cotton': {
      'temperature': '21–30°C',
      'soil': 'Deep black cotton soil',
      'ph': '5.8–8.0',
      'water': 'Moderate',
      'sunlight': 'Full sunlight',
      'season': 'Kharif',
      'fertilizer': 'Balanced NPK based on soil testing.',
      'suggestion': 'Maintain appropriate plant spacing and avoid excessive nitrogen application.',
      'prevention': 'Monitor bollworms and sucking pests regularly. Use integrated pest management.',
    },
    'Tomato': {
      'temperature': '18–30°C',
      'soil': 'Well-drained loamy soil',
      'ph': '6.0–7.0',
      'water': 'Regular and consistent moisture',
      'sunlight': '6–8 hours daily',
      'season': 'Depends on region and variety',
      'fertilizer': 'Balanced NPK with adequate calcium based on soil testing.',
      'suggestion': 'Use staking where needed, maintain spacing and avoid irregular watering.',
      'prevention': 'Monitor early and late blight, fruit borer and whiteflies. Remove infected plant material.',
    },
    'Potato': {
      'temperature': '15–25°C',
      'soil': 'Loose, well-drained sandy loam',
      'ph': '5.0–6.5',
      'water': 'Moderate and consistent',
      'sunlight': 'Full sunlight',
      'season': 'Mainly Rabi in many Indian regions',
      'fertilizer': 'Balanced NPK based on soil testing.',
      'suggestion': 'Earth up plants and maintain consistent soil moisture.',
      'prevention': 'Monitor late blight symptoms and use certified disease-free seed tubers.',
    },
    'Onion': {
      'temperature': '13–25°C',
      'soil': 'Well-drained sandy loam',
      'ph': '6.0–7.0',
      'water': 'Regular irrigation; reduce near maturity',
      'sunlight': 'Full sunlight',
      'season': 'Kharif, Rabi and other regional seasons',
      'fertilizer': 'Balanced NPK and sulphur as recommended by soil testing.',
      'suggestion':
          'Maintain proper spacing and avoid excess irrigation near harvest.',
      'prevention':
          'Monitor thrips and purple blotch. Maintain field sanitation.',
    },
  };

  late CropYieldData selectedCrop;

  String selectedSoil = 'Red Soil';
  String selectedIrrigation = 'Rainfed';

  double totalYield = 0;
  double expectedRevenue = 0;
  bool calculated = false;

  @override
  void initState() {
    super.initState();

    selectedCrop = crops.first;

    _yieldController.text = selectedCrop.yieldPerAcre.toStringAsFixed(1);
  }

  @override
  void dispose() {
    _areaController.dispose();
    _priceController.dispose();
    _yieldController.dispose();
    super.dispose();
  }

  void _changeCrop(CropYieldData? crop) {
    if (crop == null) return;

    setState(() {
      selectedCrop = crop;

      _yieldController.text = crop.yieldPerAcre.toStringAsFixed(1);

      calculated = false;
    });
  }

  void _calculateYield() {
    final area = double.tryParse(_areaController.text);
    final yieldPerAcre = double.tryParse(_yieldController.text);
    final price = double.tryParse(_priceController.text);

    if (area == null ||
        yieldPerAcre == null ||
        price == null ||
        area <= 0 ||
        yieldPerAcre <= 0 ||
        price < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid positive values.')),
      );
      return;
    }

    setState(() {
      totalYield = area * yieldPerAcre;
      expectedRevenue = totalYield * price;
      calculated = true;
    });
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.green.shade800),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField({
    required String label,
    required TextEditingController controller,
    required String suffix,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T) getLabel,
    required ValueChanged<T?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        items: items.map((item) {
          return DropdownMenuItem<T>(value: item, child: Text(getLabel(item)));
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _guideRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(flex: 3, child: Text(value)),
        ],
      ),
    );
  }

  Widget _guideInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green.shade800, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _growingGuideCard() {
    final guide = growingGuides[selectedCrop.name];

    if (guide == null) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.eco, color: Colors.green.shade800, size: 26),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Crop Growing Conditions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            _guideRow('Temperature', guide['temperature']!),
            _guideRow('Suitable Soil', guide['soil']!),
            _guideRow('Soil pH', guide['ph']!),
            _guideRow('Water', guide['water']!),
            _guideRow('Sunlight', guide['sunlight']!),
            _guideRow('Growing Season', guide['season']!),

            const Divider(height: 24),

            _guideInfoCard(
              icon: Icons.science,
              title: 'Fertilizer Suggestions',
              description: guide['fertilizer']!,
            ),

            _guideInfoCard(
              icon: Icons.lightbulb,
              title: 'Farmer Suggestions',
              description: guide['suggestion']!,
            ),

            _guideInfoCard(
              icon: Icons.health_and_safety,
              title: 'Pest and Disease Prevention',
              description: guide['prevention']!,
            ),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Tip: Test your soil before choosing fertilizers. '
                'Follow local agricultural department guidance '
                'for pesticide selection and dosage.',
                style: TextStyle(fontSize: 12, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.green.shade50,
              child: Icon(icon, color: Colors.green.shade800),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scenarioRow(String title, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(radius: 5, backgroundColor: color),
              const SizedBox(width: 9),
              Text(title),
            ],
          ),
          Text(
            '${value.toStringAsFixed(2)} quintals',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _yieldScenarios() {
    final lowYield = totalYield * 0.8;
    final highYield = totalYield * 1.2;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Yield Scenarios',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),

            _scenarioRow('Low estimate', lowYield, Colors.orange),

            _scenarioRow('Expected estimate', totalYield, Colors.green),

            _scenarioRow('High estimate', highYield, Colors.blue),

            const SizedBox(height: 8),

            const Text(
              'Scenario values are illustrative ranges, '
              'not statistical predictions.',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _optimizationLog() {
    final logs = [
      'Crop selected: ${selectedCrop.name}',
      'Land area: ${_areaController.text} acres',
      'Soil type: $selectedSoil',
      'Irrigation: $selectedIrrigation',
      'Expected yield per acre: '
          '${_yieldController.text} quintals',
      'Estimated total production: '
          '${totalYield.toStringAsFixed(2)} quintals',
      'Calculation completed successfully.',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: logs.map((log) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '> $log',
              style: const TextStyle(
                color: Colors.greenAccent,
                fontSize: 12,
                fontFamily: 'monospace',
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quantum Yield Analytics'),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Smart Crop Yield Estimator',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            const Text(
              'Estimate crop production, growing conditions '
              'and potential farm revenue.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),

            const SizedBox(height: 24),

            _sectionTitle('Crop Selection', Icons.agriculture),

            _dropdown<CropYieldData>(
              label: 'Select Crop',
              value: selectedCrop,
              items: crops,
              getLabel: (crop) => crop.name,
              onChanged: _changeCrop,
            ),

            Text(
              'Growing season: ${selectedCrop.season}',
              style: TextStyle(
                color: Colors.green.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 10),

            _growingGuideCard(),

            const SizedBox(height: 16),

            _sectionTitle('Farm Information', Icons.landscape),

            _inputField(
              label: 'Land Area',
              controller: _areaController,
              suffix: 'Acres',
              icon: Icons.crop_square,
            ),

            _inputField(
              label: 'Expected Yield Per Acre',
              controller: _yieldController,
              suffix: 'Quintals',
              icon: Icons.grass,
            ),

            _inputField(
              label: 'Selling Price Per Quintal',
              controller: _priceController,
              suffix: '₹',
              icon: Icons.currency_rupee,
            ),

            _dropdown<String>(
              label: 'Soil Type',
              value: selectedSoil,
              items: const [
                'Red Soil',
                'Black Soil',
                'Alluvial Soil',
                'Laterite Soil',
                'Sandy Soil',
              ],
              getLabel: (value) => value,
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedSoil = value;
                  });
                }
              },
            ),

            _dropdown<String>(
              label: 'Irrigation Method',
              value: selectedIrrigation,
              items: const [
                'Rainfed',
                'Drip Irrigation',
                'Sprinkler Irrigation',
                'Canal Irrigation',
                'Borewell Irrigation',
              ],
              getLabel: (value) => value,
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedIrrigation = value;
                  });
                }
              },
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _calculateYield,
                icon: const Icon(Icons.analytics),
                label: const Text(
                  'Calculate Crop Yield',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade800,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            if (calculated) ...[
              const SizedBox(height: 28),

              _sectionTitle('Yield Analysis Results', Icons.bar_chart),

              _resultCard(
                title: 'Estimated Total Production',
                value: '${totalYield.toStringAsFixed(2)} Quintals',
                subtitle:
                    'For ${_areaController.text} acres of '
                    '${selectedCrop.name}',
                icon: Icons.agriculture,
              ),

              _resultCard(
                title: 'Estimated Gross Revenue',
                value: '₹${expectedRevenue.toStringAsFixed(2)}',
                subtitle: 'Before expenses, transport and other deductions',
                icon: Icons.currency_rupee,
              ),

              const SizedBox(height: 16),

              _yieldScenarios(),

              const SizedBox(height: 24),

              _sectionTitle('Optimization Log', Icons.terminal),

              _optimizationLog(),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Note: Yield values are approximate planning '
                  'estimates, not guaranteed harvest predictions. '
                  'Actual production depends on variety, weather, '
                  'soil conditions and crop management. Verify '
                  'local agricultural recommendations before '
                  'making farming decisions.',
                  style: TextStyle(fontSize: 12, height: 1.5),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
