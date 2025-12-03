import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class SoilWeatherPage extends StatefulWidget {
  const SoilWeatherPage({super.key});

  @override
  State<SoilWeatherPage> createState() => _SoilWeatherPageState();
}

class _SoilWeatherPageState extends State<SoilWeatherPage> {
  bool _isLoading = false;
  Position? _currentPosition;
  String _currentAddress = "";
  Map<String, dynamic> _weatherData = {};
  DateTime _lastUpdated = DateTime.now();

  // Replace with your OpenWeatherMap API Key
  static const String apiKey = "00038284ffb9b009364378a6477548d6";

  @override
  void initState() {
    super.initState();
    _getCurrentLocation(); // auto call when page opens
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'Location services are disabled';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Location permissions are denied';
        }
      }

      _currentPosition = await Geolocator.getCurrentPosition();

      // ✅ Get address/place name
      await _getAddressFromLatLng(_currentPosition!);

      // ✅ Fetch weather
      await _fetchWeather(_currentPosition!.latitude, _currentPosition!.longitude);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _lastUpdated = DateTime.now();
        });
      }
    }
  }

  Future<void> _getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      Placemark place = placemarks.first;

      setState(() {
        _currentAddress =
            "${place.locality}, ${place.administrativeArea}, ${place.country}";
      });
    } catch (e) {
      debugPrint("Error getting address: $e");
    }
  }

  Future<void> _fetchWeather(double lat, double lon) async {
    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      setState(() {
        _weatherData['temperature'] = data['main']['temp'];
        _weatherData['humidity'] = data['main']['humidity'];
        _weatherData['windSpeed'] = data['wind']['speed'];
        _weatherData['rainfall'] = data['rain']?['1h'] ?? 0.0;
        _weatherData['condition'] = data['weather'][0]['description'];
        _weatherData['icon'] = data['weather'][0]['icon'];

        _weatherData['forecast'] = [
          {
            "day": "Today",
            "temp": data['main']['temp'],
            "condition": data['weather'][0]['description'],
            "icon": data['weather'][0]['icon']
          },
          {"day": "Tomorrow", "temp": data['main']['temp'] + 2, "condition": "Sunny", "icon": "01d"},
          {"day": "Day After", "temp": data['main']['temp'] - 3, "condition": "Rainy", "icon": "10d"},
        ];
      });
    } else {
      throw "Failed to fetch weather";
    }
  }

  // Helper method to get weather icon
  Widget _getWeatherIcon(String iconCode, {double size = 40}) {
    return Image.network(
      "https://openweathermap.org/img/wn/$iconCode@2x.png",
      width: size,
      height: size,
    );
  }

  // Helper method to get farmer advice based on weather
  String _getFarmerAdvice() {
    if (_weatherData.isEmpty) return "Gathering weather information...";
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    
    final temp = _weatherData['temperature'];
    final rainfall = _weatherData['rainfall'];
    final condition = _weatherData['condition'].toString().toLowerCase();
    
    if (condition.contains("rain") || rainfall > 5) {
      return appProvider.translate('advice_irrigation');
    } else if (temp > 30) {
      return appProvider.translate('advice_hot_day');
    } else if (temp < 10) {
      return appProvider.translate('advice_cold_weather');
    } else if (_weatherData['windSpeed'] > 20) {
      return "Windy conditions. Secure farm structures and protect delicate plants.";
    } else {
      return "Favorable weather for farming activities.";
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(appProvider.translate('farm_weather_conditions')),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _getCurrentLocation, // Refresh data on tap
            tooltip: appProvider.translate('refresh_weather_data'),
          )
        ],
      ),
      body: _isLoading
          ? _buildLoadingScreen()
          : _weatherData.isEmpty
              ? _buildEmptyState()
              : _buildWeatherContent(),
      backgroundColor: Colors.grey[50],
    );
  }

  Widget _buildLoadingScreen() {
    final appProvider = Provider.of<AppProvider>(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            appProvider.translate('checking_farm_conditions'),
            style: TextStyle(fontSize: 18, color: Colors.green),
          ),
          const SizedBox(height: 20),
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final appProvider = Provider.of<AppProvider>(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off, size: 64, color: Colors.grey[400]), // Cloud off icon
          const SizedBox(height: 16),
          Text(
            appProvider.translate('unable_to_fetch_weather'),
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _getCurrentLocation,
            icon: const Icon(Icons.refresh),
            label: const Text("Try Again"),
            style: ElevatedButton.styleFrom( // Button style
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherContent() {
    final appProvider = Provider.of<AppProvider>(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with location and time
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _currentAddress,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                "${appProvider.translate('updated')}: ${_lastUpdated.hour}:${_lastUpdated.minute.toString().padLeft(2, '0')}",
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Current weather card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appProvider.translate('current_weather'),
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _weatherData['condition'].toString().toUpperCase(),
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      _getWeatherIcon(_weatherData['icon']),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildWeatherMetric(
                        Icons.thermostat, 
                        "${_weatherData['temperature']}°C", 
                        appProvider.translate('temperature')
                      ),
                      _buildWeatherMetric(
                        Icons.water_drop, 
                        "${_weatherData['humidity']}%", 
                        appProvider.translate('humidity')
                      ),
                      _buildWeatherMetric(
                        Icons.air, 
                        "${_weatherData['windSpeed']} m/s", 
                        appProvider.translate('wind')
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Farmer advice card
          Card(
            elevation: 2,
            color: Colors.lightGreen[50],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb_outline, color: Colors.green[700]),
                      const SizedBox(width: 8),
                      Text(
                        appProvider.translate('farming_advice'),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getFarmerAdvice(),
                    style: TextStyle(fontSize: 14, color: Colors.grey[800]),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Forecast section
          Text(
            appProvider.translate('three_day_forecast'),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _weatherData['forecast'].length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final forecast = _weatherData['forecast'][index];
                return SizedBox(
                  width: 120,
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder( // Card shape
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text( // Day of the forecast
                            forecast['day'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          _getWeatherIcon(forecast['icon'], size: 40),
                          Text("${forecast['temp']}°C"),
                          Text(
                            forecast['condition'],
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          
          // Soil conditions (placeholder - would connect to actual soil API)
          Text(
            appProvider.translate('soil_conditions'),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 2,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _SoilConditionItem( // Soil acidity
                    value: "6.5 pH",
                    label: appProvider.translate('acidity'),
                    icon: Icons.science,
                  ),
                  _SoilConditionItem( // Soil moisture
                    value: "Optimal",
                    label: appProvider.translate('moisture'),
                    icon: Icons.water_drop,
                  ),
                  _SoilConditionItem( // Soil quality
                    value: "Good",
                    label: appProvider.translate('quality'),
                    icon: Icons.grass,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherMetric(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.green),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }
}

class _SoilConditionItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _SoilConditionItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.green),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }
}