import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class MarketPricesPage extends StatefulWidget {
  const MarketPricesPage({super.key});

  @override
  State<MarketPricesPage> createState() => _MarketPricesPageState();
}

class _MarketPricesPageState extends State<MarketPricesPage> {
  int _selectedTab = 0; // 0 for Sale, 1 for Cultivate
  final List<Map<String, dynamic>> _saleProducts = [
    {
      "name": "Rice",
      "price": "₹2,800 - ₹3,200 / quintal",
      "icon": Icons.rice_bowl,
      "color": Colors.amber,
      "trend": Icons.trending_up,
      "trendColor": Colors.green,
    },
    {
      "name": "Wheat",
      "price": "₹2,200 - ₹2,500 / quintal",
      "icon": Icons.grain,
      "color": Colors.orange,
      "trend": Icons.trending_up,
      "trendColor": Colors.green,
    },
    {
      "name": "Tomato",
      "price": "₹40 - ₹60 / kg",
      "icon": Icons.local_pizza,
      "color": Colors.red,
      "trend": Icons.trending_down,
      "trendColor": Colors.red,
    },
    {
      "name": "Potato",
      "price": "₹25 - ₹35 / kg",
      "icon": Icons.fastfood,
      "color": Colors.brown,
      "trend": Icons.trending_flat,
      "trendColor": Colors.grey,
    },
    {
      "name": "Onion",
      "price": "₹30 - ₹45 / kg",
      "icon": Icons.grass,
      "color": Colors.purple,
      "trend": Icons.trending_up,
      "trendColor": Colors.green,
    },
    {
      "name": "Cotton",
      "price": "₹6,500 - ₹7,200 / quintal",
      "icon": Icons.checkroom,
      "color": Colors.black,
      "trend": Icons.trending_up,
      "trendColor": Colors.green,
    },
    {
      "name": "Sugarcane",
      "price": "₹320 - ₹350 / quintal",
      "icon": Icons.local_drink,
      "color": Colors.green,
      "trend": Icons.trending_flat,
      "trendColor": Colors.grey,
    },
    {
      "name": "Soybean",
      "price": "₹4,200 - ₹4,600 / quintal",
      "icon": Icons.water_drop,
      "color": Colors.lightGreen,
      "trend": Icons.trending_down,
      "trendColor": Colors.red,
    },
  ];

  final List<Map<String, dynamic>> _cultivateProducts = [
    {
      "name": "Rice Seeds",
      "price": "₹50 - ₹70 / kg",
      "icon": Icons.yard,
      "color": Colors.amber,
    },
    {
      "name": "Wheat Seeds",
      "price": "₹40 - ₹60 / kg",
      "icon": Icons.yard,
      "color": Colors.orange,
    },
    {
      "name": "Urea Fertilizer",
      "price": "₹300 - ₹350 / bag",
      "icon": Icons.eco,
      "color": Colors.blue,
    },
    {
      "name": "NPK Fertilizer",
      "price": "₹1,200 - ₹1,400 / bag",
      "icon": Icons.eco,
      "color": Colors.green,
    },
    {
      "name": "Pesticides",
      "price": "₹500 - ₹2,000 / liter",
      "icon": Icons.bug_report,
      "color": Colors.red,
    },
    {
      "name": "Tractor Rental",
      "price": "₹800 - ₹1,200 / hour",
      "icon": Icons.local_shipping,
      "color": Colors.brown,
    },
    {
      "name": "Drip Irrigation Kit",
      "price": "₹15,000 - ₹25,000 / acre",
      "icon": Icons.water_drop,
      "color": Colors.blue,
    },
    {
      "name": "Labor Charges",
      "price": "₹300 - ₹500 / day",
      "icon": Icons.engineering,
      "color": Colors.orange,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(appProvider.translate('market_prices_title')),
        backgroundColor: Colors.orange,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Tab Selection
          Padding( // Padding for tab selection
            padding: const EdgeInsets.all(16.0), // Padding
            child: Row(
              children: [
                Expanded(
                  child: ChoiceChip( // Sale Products tab
                    label: Text(appProvider.translate('sale_products'), style: const TextStyle(fontSize: 16)),
                    selected: _selectedTab == 0,
                    onSelected: (selected) {
                      setState(() {
                        _selectedTab = 0;
                      });
                    },
                    selectedColor: Colors.orange,
                    labelStyle: TextStyle(
                      color: _selectedTab == 0 ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ChoiceChip( // Cultivation Costs tab
                    label: Text(appProvider.translate('cultivation_costs'), style: const TextStyle(fontSize: 16)),
                    selected: _selectedTab == 1,
                    onSelected: (selected) {
                      setState(() {
                        _selectedTab = 1;
                      });
                    },
                    selectedColor: Colors.orange,
                    labelStyle: TextStyle(
                      color: _selectedTab == 1 ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedTab == 0 ? appProvider.translate('crop_prices') : appProvider.translate('input_costs'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  "Price Range", // This is a static label, could be translated
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          
          // Product List
          Expanded(
            child: ListView.builder(
              itemCount: _selectedTab == 0 ? _saleProducts.length : _cultivateProducts.length,
              itemBuilder: (context, index) {
                final product = _selectedTab == 0 
                    ? _saleProducts[index] 
                    : _cultivateProducts[index];
                
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: product["color"].withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(product["icon"], color: product["color"]),
                    ),
                    title: Text(
                      product["name"],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: _selectedTab == 0
                        ? Row(
                            children: [
                              Icon(
                                product["trend"],
                                color: product["trendColor"],
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Text( // Translated market status
                                appProvider.translate('current_market'),
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            "Input Cost",
                            style: TextStyle( // Translated input cost label
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                    trailing: SizedBox(
                      width: 120,
                      child: Text(
                        product["price"],
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.green[700],
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Last Updated Info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Text(
              "${appProvider.translate('last_updated')}: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}