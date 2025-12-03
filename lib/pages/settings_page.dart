import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import '../providers/app_provider.dart';
import 'language_page.dart';
import 'login_page.dart';


class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final StorageService _storageService = StorageService(); // Instance of StorageService

  @override
  void initState() {
    super.initState();
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(Provider.of<AppProvider>(ctx, listen: false).translate('logout')), // Translated title
        content: Text(Provider.of<AppProvider>(ctx, listen: false).translate('logout_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(Provider.of<AppProvider>(ctx, listen: false).translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red), // Logout button style
            child: Text(Provider.of<AppProvider>(ctx, listen: false).translate('logout')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _storageService.clearAll();
      // Navigate to login page after logout
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(appProvider.translate('settings_title')), // Translated app bar title
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Section
          Card(
            color: isDarkMode ? Colors.grey[800] : Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.green,
                    child: Text(
                      appProvider.username.isNotEmpty 
                          ? appProvider.username[0].toUpperCase()
                          : 'F',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appProvider.username.isNotEmpty 
                              ? appProvider.username 
                              : appProvider.translate('farmer'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          appProvider.translate('registered_farmer'),
                          style: TextStyle(
                            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.green),
                    onPressed: () => _editProfile(),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Preferences Section
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Text(
              appProvider.translate('preferences'),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(height: 8),
          
          Card(
            color: isDarkMode ? Colors.grey[800] : Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                
                Divider(height: 1, color: isDarkMode ? Colors.grey[700] : Colors.grey[200]),
                ListTile(
                  leading: const Icon(Icons.language, color: Colors.green),
                  title: Text(appProvider.translate('language'), style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
                  subtitle: Text(_getLanguageName(appProvider.currentLocale.languageCode), 
                    style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LanguagePage()),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Support Section
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Text(
              appProvider.translate('support'),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(height: 8),
          
          Card(
            color: isDarkMode ? Colors.grey[800] : Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.help, color: Colors.green),
                  title: Text(appProvider.translate('help_faq'), style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey), // Chevron icon
                  onTap: () => _showHelpDialog(),
                ),
                Divider(height: 1, color: isDarkMode ? Colors.grey[700] : Colors.grey[200]),
                ListTile(
                  leading: const Icon(Icons.info, color: Colors.green),
                  title: Text(appProvider.translate('about'), style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey), // Chevron icon
                  onTap: () => _showAboutDialog(),
                ),
                Divider(height: 1, color: isDarkMode ? Colors.grey[700] : Colors.grey[200]),
                ListTile(
                  leading: const Icon(Icons.privacy_tip, color: Colors.green),
                  title: Text(appProvider.translate('privacy_policy'), style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey), // Chevron icon
                  onTap: () => _showPrivacyPolicy(),
                ),
                Divider(height: 1, color: isDarkMode ? Colors.grey[700] : Colors.grey[200]),
                ListTile(
                  leading: const Icon(Icons.contact_support, color: Colors.green),
                  title: Text(appProvider.translate('contact_support'), style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey), // Chevron icon
                  onTap: () => _contactSupport(),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Logout Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _logout,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(appProvider.translate('logout'), style: const TextStyle(fontSize: 16)), // Translated logout button text
            ),
          ),
        ],
      ),
    );
  }
  // Helper to get language name for display
  String _getLanguageName(String code) {
    final Map<String, String> languageMap = {
      'en': 'English',
      'hi': 'हिंदी (Hindi)',
      'bn': 'বাংলা (Bengali)',
      'ta': 'தமிழ் (Tamil)',
      // Add other languages here
    };
    return languageMap[code] ?? 'English';
  }

  void _editProfile() {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final nameController = TextEditingController(
      text: appProvider.username,
    );
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? Colors.grey[800] : Colors.white,
        title: Text(appProvider.translate('edit_profile'), style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)), // Translated dialog title
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(
            labelText: appProvider.translate('full_name'),
            labelStyle: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
            border: const OutlineInputBorder(),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.green),
            ),
          ),
          style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(appProvider.translate('cancel'), style: const TextStyle(color: Colors.grey)), // Translated cancel button
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                appProvider.setUsername(nameController.text.trim());
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar( // Show success message
                  SnackBar(
                    content: Text(appProvider.translate('profile_updated')),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green), // Save button style
            child: Text(appProvider.translate('save')),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? Colors.grey[800] : Colors.white,
        title: Text(appProvider.translate('help_faq'), style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)), // Translated dialog title
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appProvider.translate('faq_header'),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              Text(appProvider.translate('faq_q1'),
                  style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
              Text(appProvider.translate('faq_a1'),
                  style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
              const SizedBox(height: 12),
              Text(appProvider.translate('faq_q2'),
                  style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
              Text(appProvider.translate('faq_a2'),
                  style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
              const SizedBox(height: 12),
              Text(appProvider.translate('faq_q3'),
                  style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
              Text(appProvider.translate('faq_a3'),
                  style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(appProvider.translate('ok')), // Translated OK button
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? Colors.grey[800] : Colors.white,
        title: Text(appProvider.translate('about_app_title'), style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)), // Translated dialog title
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${appProvider.translate('version')}: 1.0.0', style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])), // Translated version
            const SizedBox(height: 8),
            Text(appProvider.translate('about_app_description'),
                style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])), // Translated description
            const SizedBox(height: 16),
            Text(appProvider.translate('developed_by'),
                style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])), // Translated developer info
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? Colors.grey[800] : Colors.white,
        title: Text(appProvider.translate('privacy_policy'), style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)), // Translated dialog title
        content: SingleChildScrollView(
          child: Text(
            appProvider.translate('privacy_policy_content'),
            // 'We respect your privacy and are committed to protecting your personal data. '
            // 'This app collects minimal data necessary for functionality including location '
            // 'for weather services and images for disease detection (processed locally). '
            // 'We do not share your personal information with third parties without consent.',
            style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _contactSupport() {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? Colors.grey[800] : Colors.white,
        title: Text(appProvider.translate('contact_support'), style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)), // Translated dialog title
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(appProvider.translate('support_contact_prompt'),
                style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])), // Translated prompt
            const SizedBox(height: 16),
            Text(appProvider.translate('support_email'),
                style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])), // Translated email
            Text(appProvider.translate('support_phone'),
                style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])), // Translated phone
            Text(appProvider.translate('support_hours'),
                style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])), // Translated hours
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}