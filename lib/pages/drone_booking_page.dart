// drone_booking_page.dart (Recommended file name)
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DroneBookingPage extends StatelessWidget {
  const DroneBookingPage({super.key});

  Future<void> _launchGForm(BuildContext context) async {
    // The Google Form URL for booking
    final Uri url = Uri.parse('https://forms.gle/EWaYAed4d7XaeRcg7');
    
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch the booking form.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get theme colors for a professional look
    final Color primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Drone Service Booking'), // More professional title
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              // --- 1. Header/Visual Element ---
              Icon(
                Icons.airplanemode_active,
                size: 80,
                color: primaryColor,
              ),
              const SizedBox(height: 16),
              Text(
                'Professional Drone Services',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Secure your slot for aerial surveys, planting, or monitoring.',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.black54,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // --- 2. Call to Action Card ---
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.description,
                        size: 40,
                        color: Colors.lightGreen,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Start Your Booking',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity, // Make the button full width
                        child: ElevatedButton.icon(
                          onPressed: () => _launchGForm(context),
                          icon: const Icon(Icons.send),
                          label: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.0),
                            child: Text(
                              'Complete Form and Confirm Booking',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 40),

              // --- 3. Important Note (The requested note) ---
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.lightGreen.shade50, // Light background for the note
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.lightGreen.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.info_outline,
                      color: primaryColor,
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        '**IMPORTANT NOTE:** After confirming your booking through the form, our dedicated team will reach out to you soon to discuss the details and finalize the service schedule.',
                        style: TextStyle(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}