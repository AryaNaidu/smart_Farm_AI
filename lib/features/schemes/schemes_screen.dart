import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SchemeItem {
  final String title;
  final String category;
  final String description;
  final String benefit;
  final String eligibility;
  final String documents;
  final String deadline;
  final String website;
  final IconData icon;

  const SchemeItem({
    required this.title,
    required this.category,
    required this.description,
    required this.benefit,
    required this.eligibility,
    required this.documents,
    required this.deadline,
    required this.website,
    required this.icon,
  });
}

class SchemesScreen extends StatelessWidget {
  const SchemesScreen({super.key});

  static const List<SchemeItem> schemes = [
    SchemeItem(
      title: 'PM-KISAN Samman Nidhi',
      category: 'Central Government',
      description: 'Provides direct income support to eligible landholding farmer families across India.',
      benefit: '₹6,000 per year in three instalments',
      eligibility: 'Eligible landholding farmer families. Certain categories are excluded under scheme rules.',
      documents: 'Aadhaar card, bank account details, land records and other required documents.',
      deadline: 'Check the official portal for current registration status.',
      website: 'https://pmkisan.gov.in/',
      icon: Icons.account_balance_wallet,
    ),
    SchemeItem(
      title: 'Pradhan Mantri Fasal Bima Yojana',
      category: 'Central Government',
      description: 'Provides crop insurance protection against notified crop losses caused by natural calamities, pests and diseases.',
      benefit: 'Crop insurance coverage for eligible notified crops',
      eligibility: 'Farmers cultivating notified crops in notified areas who have an insurable interest in the crop.',
      documents: 'Aadhaar, bank passbook, land records or cultivation proof and crop details.',
      deadline: 'Season-specific deadlines. Check the current notification for your district and crop.',
      website: 'https://pmfby.gov.in/',
      icon: Icons.agriculture,
    ),
    SchemeItem(
      title: 'Kisan Credit Card (KCC)',
      category: 'Central Government',
      description: 'Provides farmers with access to institutional credit for crop cultivation and eligible allied agricultural activities.',
      benefit: 'Agricultural credit with applicable interest concessions',
      eligibility: 'Eligible farmers, including individual cultivators and joint borrowers, subject to KCC rules.',
      documents: 'Identity proof, address proof, land or cultivation details, photographs and bank documents.',
      deadline: 'Contact a participating bank to apply.',
      website: 'https://www.myscheme.gov.in/',
      icon: Icons.credit_card,
    ),
    SchemeItem(
      title: 'National Agriculture Market (e-NAM)',
      category: 'Agricultural Marketing',
      description: 'An electronic trading platform connecting participating agricultural markets across India.',
      benefit: 'Market access, transparent bidding and price discovery',
      eligibility: 'Farmers can register through the e-NAM portal or a participating mandi, subject to its registration process.',
      documents: 'Personal details, mobile number, bank details and accepted identity proof. Further requirements may apply.',
      deadline: 'Registration is available through the official portal.',
      website: 'https://enam.gov.in/web/',
      icon: Icons.storefront,
    ),
  ];

  Future<void> _openWebsite(BuildContext context, String website) async {
    final uri = Uri.parse(website);

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.platformDefault);

      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open the official website.')),
        );
      }
    } catch (e) {
      debugPrint('Website launch error: $e');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error opening website. Please try again.'),
          ),
        );
      }
    }
  }

  void _showDetails(BuildContext context, SchemeItem scheme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Icon(scheme.icon, color: Colors.green.shade700, size: 38),
                const SizedBox(height: 12),
                Text(
                  scheme.title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                _detailSection('About the scheme', scheme.description),
                _detailSection('Benefits', scheme.benefit),
                _detailSection('Eligibility', scheme.eligibility),
                _detailSection('Required documents', scheme.documents),
                _detailSection('Application deadline', scheme.deadline),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _openWebsite(context, scheme.website);
                    },
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Open Official Website'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailSection(String heading, String content) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            'Government Agriculture Schemes',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Central schemes and agricultural services for Indian farmers',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: schemes.length,
            itemBuilder: (context, index) {
              final scheme = schemes[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.green.shade50,
                            child: Icon(
                              scheme.icon,
                              color: Colors.green.shade700,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              scheme.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.verified,
                            color: Colors.blue.shade400,
                            size: 20,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          scheme.category,
                          style: TextStyle(
                            color: Colors.green.shade800,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        scheme.description,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'BENEFIT',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        scheme.benefit,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                _showDetails(context, scheme);
                              },
                              child: const Text('View Details'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                _openWebsite(context, scheme.website);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade700,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Apply / Visit'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
