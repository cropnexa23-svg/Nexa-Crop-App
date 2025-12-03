import 'Detect.dart';
import 'package:flutter/material.dart';
import 'crop_advisory_page.dart';
import 'soil_weather_page.dart';
import 'market_prices_page.dart';
import 'govt_schemes_page.dart';
import 'settings_page.dart';
import 'feedback_page.dart';
import 'voice_assistant_page.dart';
import 'carbon_credit_page.dart';
import 'insurance_page.dart';
import 'drone_booking_page.dart';
import 'flood_alerts_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F5),
      appBar: AppBar(
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Welcome, ',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                ),
              ),
              TextSpan(
                text: 'Farmer',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, size: 24),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Weather Card with Farm Theme
            _buildWeatherCard(context),
            
            const SizedBox(height: 24),
               
            // Grid of Features
            _buildFeatureGrid(context),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.wb_sunny, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                'Today\'s Weather',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SoilWeatherPage()),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF2E7D32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text(
                'View Details',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid(BuildContext context) {
    final features = [
      _FeatureItem('Disease Detection', Icons.health_and_safety, const Color(0xFFE53935), const DiseaseDetectionPage()),
      _FeatureItem('Market Prices', Icons.trending_up, const Color(0xFFFB8C00), const MarketPricesPage()),
      _FeatureItem('Govt Schemes', Icons.account_balance, const Color(0xFF1976D2), const GovtSchemesPage()),
      _FeatureItem('Crop Advisory', Icons.eco, const Color(0xFF43A047), const CropAdvisoryPage()),
      _FeatureItem('Carbon Credit', Icons.eco, const Color(0xFF4DB6AC), const CarbonCreditPage()),
      _FeatureItem('Insurance', Icons.security, const Color(0xFF7B1FA2), const InsurancePage()),      
      _FeatureItem('Drone Booking', Icons.airplanemode_active, const Color(0xFF5D4037), const DroneBookingPage()),
      _FeatureItem('Flood Alerts', Icons.warning, const Color(0xFF0288D1), const FloodAlertsPage()),
      _FeatureItem('Voice Assistant', Icons.mic, const Color(0xFF7B1FA2), const VoiceAssistantPage()),
      _FeatureItem('Feedback', Icons.feedback, const Color(0xFF0097A7), const FeedbackPage()),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.1,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        return _buildFeatureCard(
          context,
          features[index].titleKey,
          features[index].icon,
          features[index].color,
          features[index].page,
        );
      },
    );
  }

  Widget _buildFeatureCard(
    BuildContext context,
    String titleKey,
    IconData icon,
    Color color,
    Widget page,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => page)),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                titleKey,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF37474F),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureItem {
  final String titleKey;
  final IconData icon;
  final Color color;
  final Widget page;

  _FeatureItem(this.titleKey, this.icon, this.color, this.page);
}