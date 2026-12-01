import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ------------------------------------------------------------
// API CONFIGURATION
// ------------------------------------------------------------

const String marketApiBaseUrl = 'http://127.0.0.1:8000';

// Android Emulator:
// const String marketApiBaseUrl = 'http://10.0.2.2:8000';

// ------------------------------------------------------------
// MARKET MODEL
// ------------------------------------------------------------

class MarketItem {
  final String state;
  final String district;
  final String market;
  final String commodity;
  final String variety;
  final String grade;
  final String arrivalDate;

  final double minPrice;
  final double maxPrice;
  final double modalPrice;

  const MarketItem({
    required this.state,
    required this.district,
    required this.market,
    required this.commodity,
    required this.variety,
    required this.grade,
    required this.arrivalDate,
    required this.minPrice,
    required this.maxPrice,
    required this.modalPrice,
  });

  factory MarketItem.fromJson(Map<String, dynamic> json) {
    double parsePrice(dynamic value) {
      if (value == null) return 0;

      return double.tryParse(value.toString().replaceAll(',', '').trim()) ?? 0;
    }

    String parseText(dynamic value) => value?.toString() ?? '';

    return MarketItem(
      state: parseText(json['state']),
      district: parseText(json['district']),
      market: parseText(json['market']),
      commodity: parseText(json['commodity']),
      variety: parseText(json['variety']),
      grade: parseText(json['grade']),
      arrivalDate: parseText(json['arrival_date']),
      minPrice: parsePrice(json['min_price']),
      maxPrice: parsePrice(json['max_price']),
      modalPrice: parsePrice(json['modal_price']),
    );
  }
}

// ------------------------------------------------------------
// MARKET SCREEN
// ------------------------------------------------------------

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  // API DATA

  List<MarketItem> marketData = [];

  // IMPORTANT:
  // allStates stores the complete global state list.
  // It is never replaced by state-specific filters.

  List<String> allStates = [];

  List<String> districts = [];
  List<String> markets = [];
  List<String> commodities = [];

  // SELECTED FILTERS

  String selectedState = '';
  String selectedDistrict = 'All Districts';
  String selectedMarket = 'All Markets';
  String selectedCommodity = 'All Commodities';

  // SEARCH AND SORT

  String searchQuery = '';
  bool highestFirst = false;

  final Set<String> favourites = {};

  // PAGINATION

  int offset = 0;
  final int pageSize = 100;

  int totalRecords = 0;
  bool hasMore = false;

  // LOADING

  bool isLoading = false;
  bool isLoadingMore = false;
  bool filtersLoading = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
    initializeMarket();
  }

  // ----------------------------------------------------------
  // PARSE FILTER LIST
  // ----------------------------------------------------------

  List<String> parseList(dynamic value) {
    if (value is! List) return [];

    final result = value
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList();

    result.sort();

    return result;
  }

  // ----------------------------------------------------------
  // INITIALIZE MARKET
  // ----------------------------------------------------------

  Future<void> initializeMarket() async {
    await fetchFilters(initialLoad: true);

    if (!mounted || allStates.isEmpty) return;

    final initialState = allStates.contains('Karnataka')
        ? 'Karnataka'
        : allStates.first;

    setState(() {
      selectedState = initialState;
    });

    await fetchFilters();

    if (!mounted) return;

    await fetchMarketPrices(refresh: true);
  }

  // ----------------------------------------------------------
  // API: FETCH FILTERS
  // ----------------------------------------------------------

  Future<void> fetchFilters({bool initialLoad = false}) async {
    if (filtersLoading) return;

    setState(() {
      filtersLoading = true;
    });

    try {
      final Map<String, String> params = {'limit': '100', 'offset': '0'};

      if (!initialLoad && selectedState.isNotEmpty) {
        params['state'] = selectedState;
      }

      if (!initialLoad && selectedDistrict != 'All Districts') {
        params['district'] = selectedDistrict;
      }

      final uri = Uri.parse('$marketApiBaseUrl/market/filters')
          .replace(queryParameters: params);

      final response = await http.get(uri).timeout(const Duration(seconds: 60));

      if (response.statusCode != 200) {
        throw Exception('Filter API error: ${response.statusCode}');
      }

      final body = jsonDecode(response.body);

      if (body['success'] != true) {
        throw Exception('Market filter API returned an unsuccessful response.');
      }

      final filterData = Map<String, dynamic>.from(body['filters']);

      if (!mounted) return;

      setState(() {
        // CRITICAL FIX:
        // Only load all states during initial loading.
        // Never overwrite allStates with Karnataka-only data.

        if (initialLoad) {
          allStates = parseList(filterData['states']);
        }

        districts = parseList(filterData['districts']);
        markets = parseList(filterData['markets']);
        commodities = parseList(filterData['commodities']);

        if (!districts.contains(selectedDistrict)) {
          selectedDistrict = 'All Districts';
        }

        if (!markets.contains(selectedMarket)) {
          selectedMarket = 'All Markets';
        }

        if (!commodities.contains(selectedCommodity)) {
          selectedCommodity = 'All Commodities';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Filter loading failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          filtersLoading = false;
        });
      }
    }
  }

  // ----------------------------------------------------------
  // API: FETCH MARKET PRICES
  // ----------------------------------------------------------

  Future<void> fetchMarketPrices({bool refresh = false}) async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
      errorMessage = null;

      if (refresh) {
        marketData.clear();
        offset = 0;
        totalRecords = 0;
        hasMore = false;
      }
    });

    try {
      final Map<String, String> params = {
        'limit': pageSize.toString(),
        'offset': offset.toString(),
      };

      if (selectedState.isNotEmpty) {
        params['state'] = selectedState;
      }

      if (selectedDistrict != 'All Districts') {
        params['district'] = selectedDistrict;
      }

      if (selectedMarket != 'All Markets') {
        params['market'] = selectedMarket;
      }

      if (selectedCommodity != 'All Commodities') {
        params['commodity'] = selectedCommodity;
      }

      final uri = Uri.parse('$marketApiBaseUrl/market/prices')
          .replace(queryParameters: params);

      final response = await http.get(uri).timeout(const Duration(seconds: 60));

      if (response.statusCode != 200) {
        throw Exception(
          'Server returned ${response.statusCode}: ${response.body}',
        );
      }

      final body = jsonDecode(response.body);

      if (body['success'] != true) {
        throw Exception('Market API returned an unsuccessful response.');
      }

      final List<dynamic> records = body['records'] ?? [];

      final List<MarketItem> newItems = records
          .map(
            (record) => MarketItem.fromJson(Map<String, dynamic>.from(record)),
          )
          .toList();

      if (!mounted) return;

      setState(() {
        if (refresh || offset == 0) {
          marketData = newItems;
        } else {
          marketData.addAll(newItems);
        }

        totalRecords =
            int.tryParse(body['total_records']?.toString() ?? '0') ?? 0;

        offset += newItems.length;

        hasMore = offset < totalRecords && newItems.isNotEmpty;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to load mandi prices: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ----------------------------------------------------------
  // LOAD MORE
  // ----------------------------------------------------------

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore || isLoading) return;

    setState(() {
      isLoadingMore = true;
    });

    await fetchMarketPrices();

    if (mounted) {
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  // ----------------------------------------------------------
  // CHANGE STATE
  // ----------------------------------------------------------

  Future<void> changeState(String value) async {
    if (value == selectedState) return;

    setState(() {
      selectedState = value;

      selectedDistrict = 'All Districts';
      selectedMarket = 'All Markets';
      selectedCommodity = 'All Commodities';

      districts = [];
      markets = [];
      commodities = [];

      marketData.clear();
      offset = 0;
      totalRecords = 0;
      hasMore = false;
    });

    await fetchFilters();

    if (!mounted) return;

    await fetchMarketPrices(refresh: true);
  }

  // ----------------------------------------------------------
  // CHANGE DISTRICT
  // ----------------------------------------------------------

  Future<void> changeDistrict(String value) async {
    if (value == selectedDistrict) return;

    setState(() {
      selectedDistrict = value;

      selectedMarket = 'All Markets';
      selectedCommodity = 'All Commodities';

      markets = [];
      commodities = [];

      marketData.clear();
      offset = 0;
      totalRecords = 0;
      hasMore = false;
    });

    await fetchFilters();

    if (!mounted) return;

    await fetchMarketPrices(refresh: true);
  }

  // ----------------------------------------------------------
  // FILTERED DATA
  // ----------------------------------------------------------

  List<MarketItem> get filteredData {
    List<MarketItem> result = marketData.where((item) {
      return item.commodity.toLowerCase().contains(searchQuery.toLowerCase()) ||
          item.market.toLowerCase().contains(searchQuery.toLowerCase()) ||
          item.district.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    if (highestFirst) {
      result.sort((a, b) => b.modalPrice.compareTo(a.modalPrice));
    }

    return result;
  }

  // ----------------------------------------------------------
  // FORMAT PRICE
  // ----------------------------------------------------------

  String formatPrice(double price) {
    return '₹${price.toStringAsFixed(0)}';
  }

  // ----------------------------------------------------------
  // DROPDOWN
  // ----------------------------------------------------------

  Widget buildDropdown({
    required String label,
    required String selectedValue,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    final safeItems = items.toSet().toList();

    if (!safeItems.contains(selectedValue)) {
      safeItems.insert(0, selectedValue);
    }

    if (safeItems.isEmpty) {
      safeItems.add('No options available');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          initialValue: selectedValue,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          items: safeItems.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null && value != 'No options available') {
              onChanged(value);
            }
          },
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  // PRICE SUMMARY
  // ----------------------------------------------------------

  Widget buildPriceSummary() {
    final data = filteredData;

    if (data.isEmpty) {
      return const SizedBox.shrink();
    }

    final highest = data
        .map((e) => e.modalPrice)
        .reduce((a, b) => a > b ? a : b);

    final lowest = data
        .map((e) => e.modalPrice)
        .reduce((a, b) => a < b ? a : b);

    return Row(
      children: [
        buildSummaryCard(
          'Highest Modal Price',
          highest,
          Icons.trending_up,
          Colors.green,
        ),
        const SizedBox(width: 12),
        buildSummaryCard(
          'Lowest Modal Price',
          lowest,
          Icons.trending_down,
          Colors.red,
        ),
      ],
    );
  }

  Widget buildSummaryCard(
    String title,
    double price,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Card(
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 5),
              Text(
                formatPrice(price),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              const Text('per quintal', style: TextStyle(fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // MARKET PRICE CARD
  // ----------------------------------------------------------

  Widget buildCropCard(MarketItem item) {
    final isFavourite = favourites.contains(item.commodity);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.green.shade50,
                  child: Icon(Icons.agriculture, color: Colors.green.shade700),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.commodity,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${item.market}, ${item.district}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        item.state,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      if (isFavourite) {
                        favourites.remove(item.commodity);
                      } else {
                        favourites.add(item.commodity);
                      }
                    });
                  },
                  icon: Icon(
                    isFavourite ? Icons.favorite : Icons.favorite_border,
                    color: isFavourite ? Colors.red : Colors.grey,
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                priceColumn('Minimum', item.minPrice),
                priceColumn('Modal', item.modalPrice),
                priceColumn('Maximum', item.maxPrice),
              ],
            ),
            const SizedBox(height: 15),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Arrival Date: ${item.arrivalDate.isEmpty ? 'Not available' : item.arrivalDate}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Variety: ${item.variety.isEmpty ? 'Not specified' : item.variety}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Grade: ${item.grade.isEmpty ? 'Not specified' : item.grade}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Source: Government of India AGMARKNET',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
            Text(
              'Price unit: ₹ per quintal',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => showComparison(item),
                icon: const Icon(Icons.compare_arrows, size: 17),
                label: const Text('Compare'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget priceColumn(String title, double price) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        const SizedBox(height: 5),
        Text(
          formatPrice(price),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  // MARKET COMPARISON
  // ----------------------------------------------------------

  void showComparison(MarketItem item) {
    final sameCrop = marketData
        .where((e) => e.commodity == item.commodity)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.commodity} - Market Comparison',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                if (sameCrop.isEmpty)
                  const Text('No comparison data available.'),
                ...sameCrop.map(
                  (crop) => ListTile(
                    leading: const Icon(Icons.store),
                    title: Text('${crop.market}, ${crop.district}'),
                    subtitle: Text(
                      '${crop.state} • Arrival: ${crop.arrivalDate}',
                    ),
                    trailing: Text(
                      formatPrice(crop.modalPrice),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ----------------------------------------------------------
  // MAIN SCREEN
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final data = filteredData;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F6),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await fetchFilters(initialLoad: true);

            if (mounted) {
              await fetchFilters();
              await fetchMarketPrices(refresh: true);
            }
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Agricultural Market Prices',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              Text(
                'Latest government-reported mandi prices across India',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 20),

              // LOCATION FILTERS
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.location_on, color: Colors.green),
                          SizedBox(width: 8),
                          Text(
                            'Select Market Location',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),

                      buildDropdown(
                        label: 'State (${allStates.length} available)',
                        selectedValue: selectedState,
                        items: allStates,
                        onChanged: changeState,
                      ),

                      const SizedBox(height: 12),

                      buildDropdown(
                        label: 'District',
                        selectedValue: selectedDistrict,
                        items: ['All Districts', ...districts],
                        onChanged: changeDistrict,
                      ),

                      const SizedBox(height: 12),

                      buildDropdown(
                        label: 'Market',
                        selectedValue: selectedMarket,
                        items: ['All Markets', ...markets],
                        onChanged: (value) {
                          setState(() {
                            selectedMarket = value;
                          });

                          fetchMarketPrices(refresh: true);
                        },
                      ),

                      const SizedBox(height: 12),

                      buildDropdown(
                        label: 'Commodity',
                        selectedValue: selectedCommodity,
                        items: ['All Commodities', ...commodities],
                        onChanged: (value) {
                          setState(() {
                            selectedCommodity = value;
                          });

                          fetchMarketPrices(refresh: true);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // SEARCH
              TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search any crop or commodity...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // PRICE SUMMARY
              buildPriceSummary(),

              const SizedBox(height: 18),

              // AVAILABLE CROPS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Government Market Prices',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        highestFirst = !highestFirst;
                      });
                    },
                    icon: const Icon(Icons.sort),
                    label: Text(highestFirst ? 'Highest first' : 'Sort prices'),
                  ),
                ],
              ),

              Text(
                '${data.length} records displayed • $totalRecords total matching records',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),

              const SizedBox(height: 12),

              if (isLoading && marketData.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(35),
                  child: Center(child: CircularProgressIndicator()),
                ),

              if (errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 35,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: () async {
                          await fetchFilters();

                          if (mounted) {
                            await fetchMarketPrices(refresh: true);
                          }
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),

              ...data.map(buildCropCard),

              if (!isLoading && errorMessage == null && data.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.search_off, size: 45, color: Colors.grey),
                        SizedBox(height: 10),
                        Text('No market records found.'),
                      ],
                    ),
                  ),
                ),

              if (hasMore)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  child: Center(
                    child: ElevatedButton.icon(
                      onPressed: isLoadingMore ? null : loadMore,
                      icon: isLoadingMore
                          ? const SizedBox(
                              width: 17,
                              height: 17,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.expand_more),
                      label: Text(
                        isLoadingMore ? 'Loading...' : 'Load More Prices',
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 15),

              // GOVERNMENT DATA SOURCE INFORMATION
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Data source: Government of India AGMARKNET / data.gov.in. '
                  'Prices represent reported mandi minimum, maximum and '
                  'modal prices in rupees per quintal. These are reported '
                  'market prices, not second-by-second live trading prices. '
                  'Arrival dates indicate the reporting date. '
                  'Always check the displayed arrival date before making '
                  'selling decisions.',
                  style: TextStyle(color: Colors.green, fontSize: 12),
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}
