import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Application state management
class AppState extends ChangeNotifier {
  // API Settings
  String _apiKey = '';
  String _apiEndpoint = 'https://api.openai.com/v1/chat/completions';
  String _model = 'gpt-4';
  
  // Translation state
  bool _isTranslating = false;
  double _translationProgress = 0.0;
  String _statusMessage = '';
  
  // File paths
  String? _selectedPdfPath;
  String? _outputFilePath;
  
  // Extracted content
  String _extractedText = '';
  String _translatedText = '';
  
  // Getters
  String get apiKey => _apiKey;
  String get apiEndpoint => _apiEndpoint;
  String get model => _model;
  bool get isTranslating => _isTranslating;
  double get translationProgress => _translationProgress;
  String get statusMessage => _statusMessage;
  String? get selectedPdfPath => _selectedPdfPath;
  String? get outputFilePath => _outputFilePath;
  String get extractedText => _extractedText;
  String get translatedText => _translatedText;
  
  bool get isApiConfigured => _apiKey.isNotEmpty && _apiEndpoint.isNotEmpty;
  
  // Setters
  void setApiKey(String key) {
    _apiKey = key;
    _saveSettings();
    notifyListeners();
  }
  
  void setApiEndpoint(String endpoint) {
    _apiEndpoint = endpoint;
    _saveSettings();
    notifyListeners();
  }
  
  void setModel(String model) {
    _model = model;
    _saveSettings();
    notifyListeners();
  }
  
  void setSelectedPdf(String path) {
    _selectedPdfPath = path;
    notifyListeners();
  }
  
  void setExtractedText(String text) {
    _extractedText = text;
    notifyListeners();
  }
  
  void setTranslatedText(String text) {
    _translatedText = text;
    notifyListeners();
  }
  
  void setTranslationProgress(double progress) {
    _translationProgress = progress;
    notifyListeners();
  }
  
  void setStatusMessage(String message) {
    _statusMessage = message;
    notifyListeners();
  }
  
  void setIsTranslating(bool value) {
    _isTranslating = value;
    notifyListeners();
  }
  
  void setOutputFilePath(String path) {
    _outputFilePath = path;
    notifyListeners();
  }
  
  void reset() {
    _isTranslating = false;
    _translationProgress = 0.0;
    _statusMessage = '';
    _selectedPdfPath = null;
    _outputFilePath = null;
    _extractedText = '';
    _translatedText = '';
    notifyListeners();
  }
  
  // Persistence
  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _apiKey = prefs.getString('api_key') ?? '';
      _apiEndpoint = prefs.getString('api_endpoint') ?? 'https://api.openai.com/v1/chat/completions';
      _model = prefs.getString('model') ?? 'gpt-4';
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to load settings: $e');
      }
    }
  }
  
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('api_key', _apiKey);
      await prefs.setString('api_endpoint', _apiEndpoint);
      await prefs.setString('model', _model);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to save settings: $e');
      }
    }
  }
}
