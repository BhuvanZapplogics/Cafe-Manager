import 'package:flutter/material.dart';
import '../../core/database/hive_service.dart';

class AppProvider extends ChangeNotifier {
  // App Settings
  String _cafeName = '';
  String _userName = '';
  String _currency = '₹';
  String _cafePhotoPath = '';
  bool _isFirstTime = true;

  // Getters
  String get cafeName => _cafeName;
  String get userName => _userName;
  String get currency => _currency;
  String get cafePhotoPath => _cafePhotoPath;
  bool get isFirstTime => _isFirstTime;

  // Initialize app settings
  Future<void> initialize() async {
    await _loadSettings();
  }

  // Load settings from Hive
  Future<void> _loadSettings() async {
    try {
      final settingsBox = HiveService.appSettingsBox;
      
      // Load settings with proper type casting
      _cafeName = settingsBox.get('cafeName', defaultValue: '') ?? '';
      _userName = settingsBox.get('userName', defaultValue: '') ?? '';
      _currency = settingsBox.get('currency', defaultValue: '₹') ?? '₹';
      _cafePhotoPath = settingsBox.get('cafePhotoPath', defaultValue: '') ?? '';
      
      // Handle boolean properly
      final isFirstTimeValue = settingsBox.get('isFirstTime', defaultValue: true);
      _isFirstTime = isFirstTimeValue is bool ? isFirstTimeValue : true;
      
      print('AppProvider: Loaded settings - isFirstTime: $_isFirstTime, cafeName: $_cafeName');
      notifyListeners();
    } catch (e) {
      print('AppProvider: Error loading settings: $e');
      // Keep default values if loading fails
      _isFirstTime = true;
      _cafeName = '';
      _userName = '';
      _currency = '₹';
      _cafePhotoPath = '';
      notifyListeners();
    }
  }

  // Save settings to Hive
  Future<void> saveSettings() async {
    try {
      final settingsBox = HiveService.appSettingsBox;
      
      // Save all settings
      await settingsBox.put('cafeName', _cafeName);
      await settingsBox.put('userName', _userName);
      await settingsBox.put('currency', _currency);
      await settingsBox.put('cafePhotoPath', _cafePhotoPath);
      await settingsBox.put('isFirstTime', _isFirstTime);
      
      print('AppProvider: Saved settings - isFirstTime: $_isFirstTime, cafeName: $_cafeName');
    } catch (e) {
      print('AppProvider: Error saving settings: $e');
    }
  }

  // Update cafe name
  void updateCafeName(String name) {
    _cafeName = name;
    saveSettings();
    notifyListeners();
  }

  // Update user name
  void updateUserName(String name) {
    _userName = name;
    saveSettings();
    notifyListeners();
  }

  // Update currency
  void updateCurrency(String currency) {
    _currency = currency;
    saveSettings();
    notifyListeners();
  }

  // Update cafe photo
  void updateCafePhoto(String photoPath) {
    _cafePhotoPath = photoPath;
    saveSettings();
    notifyListeners();
  }

  // Set first time to false
  void setFirstTimeComplete() {
    print('AppProvider: Setting first time complete');
    _isFirstTime = false;
    saveSettings();
    notifyListeners();
  }

  // Reset onboarding for testing
  Future<void> resetOnboarding() async {
    print('AppProvider: Resetting onboarding');
    _isFirstTime = true;
    _cafeName = '';
    _userName = '';
    _currency = '₹';
    _cafePhotoPath = '';
    await saveSettings();
    notifyListeners();
  }

  // Clear all data
  Future<void> clearAllData() async {
    try {
      await HiveService.clearAllData();
      _cafeName = '';
      _userName = '';
      _currency = '₹';
      _cafePhotoPath = '';
      _isFirstTime = true;
      await saveSettings();
      notifyListeners();
      print('AppProvider: Cleared all data');
    } catch (e) {
      print('AppProvider: Error clearing data: $e');
    }
  }

  // Debug method to check current state
  void debugPrintState() {
    print('AppProvider Debug State:');
    print('  isFirstTime: $_isFirstTime');
    print('  cafeName: $_cafeName');
    print('  userName: $_userName');
    print('  currency: $_currency');
    print('  cafePhotoPath: $_cafePhotoPath');
  }
}
