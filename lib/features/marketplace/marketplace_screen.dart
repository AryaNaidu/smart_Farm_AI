import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MarketplaceScreen extends StatelessWidget {
  const MarketplaceScreen({super.key});

  static const List<Map<String, dynamic>> stores = [
    {
      'name': 'BigHaat',
      'description': 'Agricultural products and farming inputs.',
      'url': 'https://www.bighaat.com/',
      'categories': ['Seeds', 'Pesticides', 'Fertilizers'],
      'icon': Icons.agriculture,
      'color': Colors.green,
    },
    {
      'name': 'KisanShop',
      'description': 'Online agricultural shopping platform.',
      'url': 'https://www.kisanshop.in/',
      'categories': ['Seeds', 'Crop Protection', 'Tools'],
      'icon': Icons.storefront,
      'color': Colors.orange,
    },
    {
      'name': 'KrishiMART',
      'description': 'Agro-inputs from agricultural brands.',
      'url': 'https://krishimart.in/',
      'categories': ['Seeds', 'Fungicides', 'Insecticides'],
      'icon': Icons.shopping_basket,
      'color': Colors.teal,
    },
    {
      'name': 'KrishiDukan',
      'description': 'Agricultural products from retailers.',
      'url': 'https://krishidukan.com/',
      'categories': ['Seeds', 'Pesticides', 'Fertilizers'],
      'icon': Icons.grass,
      'color': Colors.brown,
    },
    {
      'name': 'One Agro',
      'description': 'Online farming products and crop inputs.',
      'url': 'https://oneagro.in/',
      'categories': ['Seeds', 'Pesticides', 'Organic'],
      'icon': Icons.eco,
      'color': Colors.green,
    },
    {
      'name': 'GreenyOne',
      'description': 'Seeds and crop-care products.',
      'url': 'https://greenyone.com/',
      'categories': ['Seeds', 'Fungicides', 'Crop Care'],
      'icon': Icons.nature,
      'color': Colors.lightGreen,
    },
    {
      'name': 'OneKisan',
      'description': 'Online agricultural products for farmers.',
      'url': 'https://onekisan.in/',
      'categories': ['Seeds', 'Insecticides', 'Fertilizers'],
      'icon': Icons.agriculture_outlined,
      'color': Colors.blue,
    },
    {
      'name': 'KhetiShop',
      'description': 'Agricultural inputs and farming equipment.',
      'url': 'https://www.khetishop.com/',
      'categories': ['Seeds', 'Crop Protection', 'Equipment'],
      'icon': Icons.shopping_cart,
      'color': Colors.deepOrange,
    },
  ];

  Future<void> _openWebsite(BuildContext context, String url) async {
    try {
      final uri = Uri.parse(url);

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open shopping website.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Something went wrong.')));
      }
    }
  }

  Widget _storeCard(BuildContext context, Map<String, dynamic> store) {
    final Color color = store['color'] as Color;
    final List<String> categories = List<String>.from(store['categories']);

    return Card(
      elevation: 3,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 27,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(store['icon'] as IconData, color: color, size: 29),
            ),
            const SizedBox(height: 13),
            Text(
              store['name'] as String,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 7),
            Text(
              store['description'] as String,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 5,
              children: categories.map((category) {
                return Chip(
                  label: Text(category),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: color.withValues(alpha: 0.08),
                  side: BorderSide.none,
                );
              }).toList(),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openWebsite(context, store['url'] as String),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Visit Store & Order'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F4),
      appBar: AppBar(
        title: const Text(
          'Agriculture Marketplace',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth > 750;
          final double cardWidth = isWide
              ? (constraints.maxWidth - 58) / 2
              : constraints.maxWidth;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green.shade800, Colors.green.shade500],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.shopping_basket,
                        color: Colors.white,
                        size: 42,
                      ),
                      SizedBox(height: 14),
                      Text(
                        'Shop for Your Farm',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Explore seeds, pesticides, fertilizers '
                        'and farming equipment from online stores.',
                        style: TextStyle(color: Colors.white, fontSize: 15),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Agricultural Shopping Websites',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                Wrap(
                  spacing: 18,
                  runSpacing: 18,
                  children: stores.map((store) {
                    return SizedBox(
                      width: cardWidth,
                      height: 275,
                      child: _storeCard(context, store),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Orders, payments, product availability '
                          'and delivery are handled by the respective '
                          'retailer websites. Always check product '
                          'labels and applicable safety requirements.',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
