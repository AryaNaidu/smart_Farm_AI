import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  String _locationName = 'Detecting location...';
  String _temperature = '--';
  String _humidity = '--';
  String _windSpeed = '--';
  String _weatherCondition = 'Loading...';

  List<Map<String, dynamic>> _hourlyForecast = [];
  List<Map<String, dynamic>> _dailyForecast = [];

  @override
  void initState() {
    super.initState();
    _fetchLiveWeather();
  }

  // FETCH LIVE LOCATION AND WEATHER
  Future<void> _fetchLiveWeather() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      double latitude = 12.9716;
      double longitude = 77.5946;

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Please enable GPS location.');
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception(
          'Location permission is required. Please enable it in settings.',
        );
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      latitude = position.latitude;
      longitude = position.longitude;

      // GET LOCATION NAME
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          latitude,
          longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;

          _locationName =
              '${place.locality ?? 'Unknown'}, '
              '${place.administrativeArea ?? ''}';
        }
      } catch (_) {
        _locationName =
            '${latitude.toStringAsFixed(3)}, '
            '${longitude.toStringAsFixed(3)}';
      }

      // OPEN-METEO WEATHER API
      final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$latitude'
        '&longitude=$longitude'
        '&current=temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code'
        '&hourly=temperature_2m,weather_code,precipitation_probability'
        '&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max'
        '&forecast_days=10'
        '&timezone=auto',
      );

      final response = await http.get(url).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception('Weather server error: ${response.statusCode}');
      }

      final Map<String, dynamic> data = jsonDecode(response.body);

      _parseWeatherData(data);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  // PARSE WEATHER DATA
  void _parseWeatherData(Map<String, dynamic> data) {
    final current = data['current'];
    final hourly = data['hourly'];
    final daily = data['daily'];

    if (current == null || hourly == null || daily == null) {
      throw Exception('Weather data is incomplete.');
    }

    // CURRENT WEATHER
    _temperature = '${(current['temperature_2m'] as num).round()}°C';

    _humidity = '${current['relative_humidity_2m']}%';

    _windSpeed = '${current['wind_speed_10m']} km/h';

    _weatherCondition = _getWeatherDescription(
      (current['weather_code'] as num).toInt(),
    );

    // HOURLY FORECAST
    _hourlyForecast = [];

    List<dynamic> times = hourly['time'];
    List<dynamic> temps = hourly['temperature_2m'];
    List<dynamic> codes = hourly['weather_code'];
    List<dynamic> rain = hourly['precipitation_probability'];

    // Find the current hour from API local time
    DateTime now = DateTime.now();
    int startIndex = 0;

    for (int i = 0; i < times.length; i++) {
      DateTime time = DateTime.parse(times[i]);

      if (!time.isBefore(now)) {
        startIndex = i;
        break;
      }
    }

    for (int i = startIndex; i < startIndex + 24 && i < times.length; i++) {
      DateTime time = DateTime.parse(times[i]);

      _hourlyForecast.add({
        'time': _formatHour(time),
        'temp': '${(temps[i] as num).round()}°C',
        'code': (codes[i] as num).toInt(),
        'rain': rain[i],
      });
    }

    // 10-DAY FORECAST
    _dailyForecast = [];

    List<dynamic> dailyTimes = daily['time'];
    List<dynamic> maxTemps = daily['temperature_2m_max'];
    List<dynamic> minTemps = daily['temperature_2m_min'];
    List<dynamic> dailyCodes = daily['weather_code'];
    List<dynamic> rainProbability = daily['precipitation_probability_max'];

    for (int i = 0; i < dailyTimes.length; i++) {
      DateTime date = DateTime.parse(dailyTimes[i]);

      _dailyForecast.add({
        'day': i == 0
            ? 'Today'
            : i == 1
            ? 'Tomorrow'
            : _getWeekday(date.weekday),
        'date': '${date.day}/${date.month}',
        'max': '${(maxTemps[i] as num).round()}°',
        'min': '${(minTemps[i] as num).round()}°',
        'code': (dailyCodes[i] as num).toInt(),
        'rain': rainProbability[i],
      });
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _errorMessage = null;
    });
  }

  // FORMAT HOURLY TIME
  String _formatHour(DateTime time) {
    int hour = time.hour;

    if (hour == 0) return '12 AM';
    if (hour < 12) return '$hour AM';
    if (hour == 12) return '12 PM';

    return '${hour - 12} PM';
  }

  // WEEKDAY NAME
  String _getWeekday(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return days[weekday - 1];
  }

  // WEATHER DESCRIPTION
  String _getWeatherDescription(int code) {
    if (code == 0) return 'Clear Sky';
    if (code <= 3) return 'Partly Cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 57) return 'Drizzle';
    if (code <= 67) return 'Rainy';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain Showers';
    if (code <= 86) return 'Snow Showers';
    if (code >= 95) return 'Thunderstorm';

    return 'Cloudy';
  }

  // WEATHER ICON
  IconData _getWeatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code <= 3) return Icons.cloud;
    if (code <= 48) return Icons.foggy;
    if (code <= 57) return Icons.grain;
    if (code <= 67) return Icons.water_drop;
    if (code <= 77) return Icons.ac_unit;
    if (code <= 82) return Icons.water;
    if (code <= 86) return Icons.ac_unit;

    return Icons.thunderstorm;
  }

  // SECTION TITLE
  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.green.shade800),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // WEATHER DETAILS CARD
  Widget _weatherDetail(IconData icon, String title, String value) {
    return Expanded(
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Icon(icon, color: Colors.green.shade800, size: 28),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // MAIN SCREEN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        title: const Text(
          'Live Weather Radar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _fetchLiveWeather,
          ),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 65, color: Colors.grey),
                    const SizedBox(height: 15),
                    Text(_errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _fetchLiveWeather,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: RefreshIndicator(
                  onRefresh: _fetchLiveWeather,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // LOCATION
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.location_on, color: Colors.green),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                _locationName,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // CURRENT WEATHER
                        Card(
                          elevation: 4,
                          color: Colors.green.shade50,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Icon(
                                  _getWeatherIcon(
                                    _dailyForecast.isNotEmpty
                                        ? _dailyForecast[0]['code']
                                        : 0,
                                  ),
                                  size: 75,
                                  color: Colors.orange.shade700,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _temperature,
                                  style: TextStyle(
                                    fontSize: 55,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade900,
                                  ),
                                ),
                                Text(
                                  _weatherCondition,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Current Weather',
                                  style: TextStyle(color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // HUMIDITY AND WIND
                        Row(
                          children: [
                            _weatherDetail(
                              Icons.water_drop,
                              'Humidity',
                              _humidity,
                            ),
                            _weatherDetail(Icons.air, 'Wind Speed', _windSpeed),
                          ],
                        ),

                        const SizedBox(height: 22),

                        // HOURLY FORECAST
                        _sectionTitle(
                          "Today's 24-Hour Forecast",
                          Icons.access_time,
                        ),

                        const SizedBox(height: 12),

                        SizedBox(
                          height: 145,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _hourlyForecast.length,
                            itemBuilder: (context, index) {
                              final item = _hourlyForecast[index];

                              return SizedBox(
                                width: 100,
                                child: Card(
                                  elevation: 2,
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          item['time'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Icon(
                                          _getWeatherIcon(item['code']),
                                          size: 28,
                                          color: Colors.blue,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          item['temp'],
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Rain ${item['rain']}%',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 24),

                        // 10-DAY FORECAST
                        _sectionTitle(
                          '10-Day Weather Forecast',
                          Icons.calendar_month,
                        ),

                        const SizedBox(height: 12),

                        Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _dailyForecast.length,
                            separatorBuilder: (context, index) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final item = _dailyForecast[index];

                              return ListTile(
                                leading: SizedBox(
                                  width: 75,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['day'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        item['date'],
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                title: Icon(
                                  _getWeatherIcon(item['code']),
                                  color: Colors.blueGrey,
                                  size: 27,
                                ),

                                subtitle: Text(
                                  'Rain ${item['rain']}%',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 11),
                                ),

                                trailing: Text(
                                  '${item['max']} / ${item['min']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 20),

                        // FOOTER
                        const Center(
                          child: Text(
                            'Weather data powered by Open-Meteo',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ),

                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
