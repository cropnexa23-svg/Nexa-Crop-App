import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/translation_service.dart';

class AppProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  
  Locale _currentLocale = const Locale('en', 'US');
  bool _isDarkMode = false;
  String _username = '';
  ThemeMode _themeMode = ThemeMode.system;
  bool _notificationsEnabled = true; // New: for notifications setting
  bool _locationEnabled = true; // New: for location setting

  Locale get currentLocale => _currentLocale;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _isDarkMode;
  String get username => _username;
  bool get notificationsEnabled => _notificationsEnabled; // Getter for notifications
  bool get locationEnabled => _locationEnabled; // Getter for location

  AppProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final locale = await _storageService.getLanguage(); // Load language from storage
    final darkMode = await _storageService.getDarkMode(); // Load dark mode from storage
    _notificationsEnabled = await _storageService.getNotificationsEnabled(); // Load notifications
    _locationEnabled = await _storageService.getLocationEnabled(); // Load location
    _themeMode = ThemeMode.system;
    final user = await _storageService.getUsername();
    
    _currentLocale = Locale(locale, locale == 'hi' ? 'IN' : locale == 'pa' ? 'IN' : 'US');
    _isDarkMode = darkMode;
    _username = user;
    
    notifyListeners();
  }

  Future<void> setLanguage(String languageCode) async {
    await _storageService.setLanguage(languageCode);
    _currentLocale = Locale(languageCode, languageCode == 'hi' ? 'IN' : languageCode == 'pa' ? 'IN' : 'US');
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    await _storageService.setNotificationsEnabled(value);
    _notificationsEnabled = value;
    notifyListeners();
  }

  Future<void> setLocationEnabled(bool value) async {
    await _storageService.setLocationEnabled(value);
    _locationEnabled = value;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    await _storageService.setDarkMode(value);
    _isDarkMode = value;
    notifyListeners();
  }

   Future<void> setThemeMode(ThemeMode value) async {
    _themeMode = value;
    await _storageService.setThemeMode(value);
    notifyListeners();
  }

  Future<void> setUsername(String name) async {
    await _storageService.setUsername(name);
    _username = name;
    notifyListeners();
  }

  String translate(String key) {
    return TranslationService.translate(key, _currentLocale.languageCode);
  }

}