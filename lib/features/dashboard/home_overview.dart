
import 'package:flutter/material.dart';

class HomeOverview extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const HomeOverview({
    super.key,
    required this.onNavigate,
  });

  @override
  State<HomeOverview> createState() => _HomeOverviewState();
}

class _HomeOverviewState extends State<HomeOverview> {
  static const green = Color(0xFF176B3A);
  static const darkGreen = Color(0xFF084B2A);
  static const background = Color(0xFFF5F8F5);

  Widget heading(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF183B29),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget metric({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: color.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 36, color: color),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 23,
                    color: color,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget weatherCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF087443), Color(0xFF16A05C)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.wb_sunny, color: Colors.yellow, size: 28),
              SizedBox(width: 10),
              Text(
                'Weather Overview',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              Text(
                '30°C',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 43,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sunny',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Karnataka, India',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
              Spacer(),
              Icon(Icons.wb_sunny, color: Colors.yellow, size: 48),
            ],
          ),
          const Divider(color: Colors.white38, height: 28),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _WeatherItem(
                icon: Icons.water_drop,
                title: 'Humidity',
                value: '62%',
              ),
              _WeatherItem(
                icon: Icons.air,
                title: 'Wind',
                value: '12 km/h',
              ),
              _WeatherItem(
                icon: Icons.umbrella,
                title: 'Rainfall',
                value: '40%',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget cropHealthCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.eco, color: green, size: 25),
              SizedBox(width: 9),
              Text(
                'Crop Health',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 112,
                height: 112,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: 0.82,
                        strokeWidth: 11,
                        backgroundColor: Color(0xFFE1F1E5),
                        valueColor: AlwaysStoppedAnimation(green),
                      ),
                    ),
                    const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '82%',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('Healthy', style: TextStyle(fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Healthy',
                      style: TextStyle(
                        color: green,
                        fontWeight: FontWeight.bold,
                        fontSize: 23,
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Illustrative crop health indicator. '
                      'Scan a leaf to check its condition.',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => widget.onNavigate(2),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Scan Crop'),
              style: OutlinedButton.styleFrom(
                foregroundColor: green,
                side: const BorderSide(color: green),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget equipmentCard({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 25),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                const Row(
                  children: [
                    Icon(
                      Icons.cancel_outlined,
                      color: Colors.red,
                      size: 15,
                    ),
                    SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Not connected to physical equipment',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.power_settings_new,
            color: Colors.grey,
            size: 24,
          ),
        ],
      ),
    );
  }

  Widget quickAction({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    required int page,
  }) {
    return InkWell(
      onTap: () => widget.onNavigate(page),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.12)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget activity({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final columns = width > 1000 ? 4 : width > 550 ? 2 : 1;
          const gap = 13.0;
          final cardWidth =
              (width - (columns - 1) * gap) / columns;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(23),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        const Icon(
                          Icons.energy_savings_leaf,
                          color: Color(0xFF269B4C),
                          size: 43,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SMART FARM AI',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: darkGreen,
                                  letterSpacing: 1,
                                ),
                              ),
                              Text(
                                'Intelligent Agriculture Platform',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.notifications_none),
                          iconSize: 27,
                        ),
                        const CircleAvatar(
                          backgroundColor: darkGreen,
                          child: Icon(
                            Icons.person,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Welcome banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(27),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF064B2A),
                            Color(0xFF138448),
                            Color(0xFF42A85E),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(21),
                      ),
                      child: Stack(
                        children: [
                          const Positioned(
                            right: 10,
                            top: 0,
                            child: Icon(
                              Icons.agriculture,
                              color: Colors.white24,
                              size: 115,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'WELCOME TO YOUR FARM',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Hello, My Smart Farm!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 29,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'Karnataka, India',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Grow smarter. Farm better. Improve your future.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton.icon(
                                onPressed: () => widget.onNavigate(2),
                                icon: const Icon(Icons.camera_alt),
                                label: const Text('Analyze Your Crop'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: darkGreen,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 19,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 27),

                    heading(
                      'Farm Overview',
                      'A quick snapshot of your farm',
                    ),

                    Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: metric(
                            title: 'Crop Health',
                            value: 'Good',
                            subtitle: 'Illustrative status',
                            icon: Icons.eco,
                            color: const Color(0xFF16833D),
                            backgroundColor: const Color(0xFFDDF5DF),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: metric(
                            title: 'Soil Moisture',
                            value: '65%',
                            subtitle: 'Illustrative reading',
                            icon: Icons.water_drop,
                            color: Colors.blue,
                            backgroundColor: const Color(0xFFDCEBFF),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: metric(
                            title: 'Water Storage',
                            value: '78%',
                            subtitle: 'Illustrative reading',
                            icon: Icons.water,
                            color: Colors.cyan.shade800,
                            backgroundColor: const Color(0xFFD9F5F7),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: metric(
                            title: 'Temperature',
                            value: '30°C',
                            subtitle: 'Illustrative reading',
                            icon: Icons.thermostat,
                            color: Colors.deepOrange,
                            backgroundColor: const Color(0xFFFFE8D4),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 27),

                    heading(
                      'Farm Monitoring',
                      'Weather and crop condition overview',
                    ),

                    if (width > 850)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: cropHealthCard()),
                          const SizedBox(width: 16),
                          Expanded(child: weatherCard()),
                        ],
                      )
                    else
                      Column(
                        children: [
                          cropHealthCard(),
                          const SizedBox(height: 15),
                          weatherCard(),
                        ],
                      ),

                    const SizedBox(height: 27),

                    heading(
                      'Smart Farm Controls',
                      'Equipment connection status',
                    ),

                    if (width > 700)
                      Row(
                        children: [
                          Expanded(
                            child: equipmentCard(
                              title: 'Irrigation System',
                              icon: Icons.water_drop,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: equipmentCard(
                              title: 'Fertigation System',
                              icon: Icons.grass,
                              color: green,
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          equipmentCard(
                            title: 'Irrigation System',
                            icon: Icons.water_drop,
                            color: Colors.blue,
                          ),
                          const SizedBox(height: 12),
                          equipmentCard(
                            title: 'Fertigation System',
                            icon: Icons.grass,
                            color: green,
                          ),
                        ],
                      ),

                    const SizedBox(height: 27),

                    heading(
                      'Quick Actions',
                      'Access important farming services',
                    ),

                    Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: quickAction(
                            title: 'Crop Scanner',
                            subtitle: 'Detect crop diseases',
                            icon: Icons.document_scanner,
                            color: Colors.green.shade800,
                            backgroundColor: const Color(0xFFDDF5DF),
                            page: 2,
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: quickAction(
                            title: 'Yield Insights',
                            subtitle: 'Explore analytics',
                            icon: Icons.auto_graph,
                            color: Colors.purple,
                            backgroundColor: const Color(0xFFEBDDFF),
                            page: 5,
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: quickAction(
                            title: 'Market Prices',
                            subtitle: 'Check crop prices',
                            icon: Icons.trending_up,
                            color: Colors.blue.shade800,
                            backgroundColor: const Color(0xFFDCEBFF),
                            page: 3,
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: quickAction(
                            title: 'Government Schemes',
                            subtitle: 'Explore farmer benefits',
                            icon: Icons.account_balance,
                            color: Colors.deepOrange,
                            backgroundColor: const Color(0xFFFFE8D4),
                            page: 4,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 27),

                    heading(
                      'Recent Farm Activity',
                      'Useful farming services and updates',
                    ),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: [
                          activity(
                            icon: Icons.camera_alt,
                            title: 'Crop Scanner',
                            subtitle: 'Analyze crop leaf images',
                            color: Colors.green,
                          ),
                          const Divider(height: 8),
                          activity(
                            icon: Icons.cloud,
                            title: 'Weather Monitoring',
                            subtitle: 'Check local weather forecasts',
                            color: Colors.blue,
                          ),
                          const Divider(height: 8),
                          activity(
                            icon: Icons.shopping_cart,
                            title: 'Agriculture Marketplace',
                            subtitle: 'Explore seeds and farm products',
                            color: Colors.orange,
                          ),
                          const Divider(height: 8),
                          activity(
                            icon: Icons.currency_rupee,
                            title: 'Market Information',
                            subtitle: 'View agricultural market prices',
                            color: Colors.purple,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    Center(
                      child: Text(
                        'SMART FARM AI  •  Intelligent Agriculture Platform',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WeatherItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _WeatherItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 21),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
