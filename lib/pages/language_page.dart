import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../services/storage_service.dart';
import 'login_page.dart';

class LanguagePage extends StatelessWidget {
  final bool isFirstTime;

  const LanguagePage({
    super.key,
    this.isFirstTime = false,
  });
  final List<Map<String, String>> languages = const [
  {'code': 'en', 'name': 'English', 'nativeName': 'English'},
  {'code': 'hi', 'name': 'Hindi', 'nativeName': 'हिंदी'},
  // {'code': 'bn', 'name': 'Bengali', 'nativeName': 'বাংলা'},
  // {'code': 'te', 'name': 'Telugu', 'nativeName': 'తెలుగు'},
  // {'code': 'mr', 'name': 'Marathi', 'nativeName': 'मराठी'},
  {'code': 'ta', 'name': 'Tamil', 'nativeName': 'தமிழ்'},
];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => !isFirstTime, // Prevent back navigation on first launch
      child: Scaffold(
        appBar: AppBar( // App bar for the language selection page
          title: Text(Provider.of<AppProvider>(context).translate('language_select_title')), // Translated title
          automaticallyImplyLeading: !isFirstTime,
        ),
        body: Consumer<AppProvider>( // This is the body of the Scaffold
          builder: (context, appProvider, child) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: languages.length,
              itemBuilder: (context, index) {
                final language = languages[index];
                final isSelected = appProvider.currentLocale.languageCode == language['code'];
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      language['nativeName']!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      language['name']!,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          )
                        : const Icon(Icons.radio_button_unchecked),
                    onTap: () async {
                      if (!isSelected) {
                        await appProvider.setLanguage(language['code']!);
                      }

                      if (context.mounted) {
                        if (isFirstTime) {
                          final storage = StorageService();
                          await storage.setFirstTime(false);
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => const LoginPage(),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${appProvider.translate('language_changed')} ${language['name']}'), // Translated snackbar message
                              duration: const Duration(seconds: 2),
                            ),
                          );
                          Navigator.of(context).pop();
                        }
                      }
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}