// carbon_credit_page.dart
import 'package:flutter/material.dart';

class CarbonCreditPage extends StatelessWidget {
  const CarbonCreditPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carbon Credit Rewards'),
        backgroundColor: const Color(0xFF4DB6AC),
      ),
      body: const Center(
        child: Text('Carbon Credit Rewards Page - Coming Soon!'),
      ),
    );
  }
}