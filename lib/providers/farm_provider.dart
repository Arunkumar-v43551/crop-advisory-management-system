import 'package:flutter/material.dart';
import '../models/farm_data.dart';
import '../models/analysis_result.dart';
import '../services/gemini_service.dart';

class FarmProvider with ChangeNotifier {
  final GeminiService _geminiService = GeminiService();

  String _language = 'en';
  String get language => _language;

  FarmData? _farmData;
  FarmData? get farmData => _farmData;

  AgriAnalysisResult? _analysisResult;
  AgriAnalysisResult? get analysisResult => _analysisResult;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // Chat History could be managed here or in ChatScreen, but user requirement implies Service handles history *passed* to it.
  // We'll keep a simple list here if needed for the UI, but the prompt requirement says "Function 2: sendChatQuery(..., List<ChatMessage> history)".
  // So we probably need a ChatMessage model. I'll define a simple one here or use a map.
  // For now I'll stick to the requested state variables.

  // Localization Dictionary
  final Map<String, Map<String, String>> _localizedStrings = {
    'en': {
      'app_title': 'AgriAI',
      'farm_params': 'Farm Parameters',
      'location': 'Location',
      'season': 'Season',
      'soil_type': 'Soil Type',
      'water_source': 'Water Source',
      'temperature': 'Temperature',
      'size': 'Size (Acres)',
      'price': 'Price (₹/Q)',
      'market_trend': 'Market Price Trend',
      'generate_btn': 'Generate Agri-Insights',
      'consulting': 'Consulting AgriAI Models...',
      'suitable_crops': 'Suitable Crops',
      'yield': 'Yield',
      'market_forecast': 'Market Forecast',
      'selling_strategy': 'Selling Strategy',
      'risk_advisory': 'Risk Advisory',
      'agri_assistant': 'Agri Assistant',
      'clear_history': 'Clear History',
      'type_here': 'Type here...',
      'image_selected': 'Image selected',
      'current': 'CURRENT',
      'expected': 'EXPECTED',
      'range': 'Range',
      'increase': 'INCREASE',
      'decrease': 'DECREASE',
      'stable': 'STABLE',
    },
    'ta': {
      'app_title': 'AgriAI (வேளாண்)',
      'farm_params': 'விவசாய விவரங்கள்',
      'location': 'இடம்',
      'season': 'பருவம்',
      'soil_type': 'மண் வகை',
      'water_source': 'நீர் ஆதாரம்',
      'temperature': 'வெப்பநிலை',
      'size': 'பரப்பளவு (ஏக்கர்)',
      'price': 'விலை (₹/குவிண்டால்)',
      'market_trend': 'சந்தை நிலவரம்',
      'generate_btn': 'வேளாண் ஆலோசனையைப் பெறுக',
      'consulting': 'ஆலோசிக்கப்படுகிறது...',
      'suitable_crops': 'பரிந்துரைக்கப்படும் பயிர்கள்',
      'yield': 'மகசூல் கணிப்பு',
      'market_forecast': 'சந்தை முன்னறிவிப்பு',
      'selling_strategy': 'விற்பனை உத்தி',
      'risk_advisory': 'இடர் எச்சரிக்கை',
      'agri_assistant': 'வேளாண் உதவியாளர்',
      'clear_history': 'வரலாற்றை அழி',
      'type_here': 'தட்டச்சு செய்யவும்...',
      'image_selected': 'படம் தேர்ந்தெடுக்கப்பட்டது',
      'current': 'தற்போதைய',
      'expected': 'எதிர்பார்க்கப்படும்',
      'range': 'வரம்பு',
      'increase': 'உயர்வு',
      'decrease': 'வீழ்ச்சி',
      'stable': 'சீரானது',
    },
  };

  Map<String, String> get t => _localizedStrings[_language]!;

  void setLanguage(String lang) {
    if (_language != lang) {
      _language = lang;
      _analysisResult =
          null; // Clear old data to force regeneration in new language
      notifyListeners();
    }
  }

  void updateFarmData(FarmData data) {
    _farmData = data;
    notifyListeners();
  }

  Future<void> generateInsights() async {
    if (_farmData == null) {
      _error = "Please enter farm data first.";
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _analysisResult = await _geminiService.generateAgriInsights(
        _farmData!,
        _language,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Chat helper
  Future<String> sendChatQuery(
    String query,
    List<Map<String, String>> history, {
    List<int>? imageBytes,
  }) async {
    if (_farmData == null) {
      return "Please fill out the farm parameters on the Dashboard first so I can assist you better.";
    }
    return await _geminiService.sendChatQuery(
      query,
      _language,
      _farmData!,
      history,
      imageBytes: imageBytes,
    );
  }
}
