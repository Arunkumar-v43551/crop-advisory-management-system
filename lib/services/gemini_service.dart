import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/analysis_result.dart';
import '../models/farm_data.dart';

class GeminiService {
  // Using Groq's OpenAI-compatible API endpoint
  final String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  // Explicitly requested model
  final String _modelName = 'llama-3.3-70b-versatile';

  late final String _apiKey;

  GeminiService() {
    final key = dotenv.env['GROQ_API_KEY'];
    if (key == null) {
      throw Exception("GROQ_API_KEY not found in .env");
    }
    _apiKey = key;
  }

  void _log(String message) {
    // ignore: avoid_print
    print("[GroqService] $message");
  }

  /// Helper to send request to Groq
  Future<Map<String, dynamic>> _sendRequest(
    List<Map<String, dynamic>> messages, {
    double temp = 0.5,
    bool jsonMode = false,
  }) async {
    final url = Uri.parse(_baseUrl);

    final body = {
      "messages": messages,
      "model": _modelName,
      "temperature": temp,
    };

    // Groq supports JSON mode
    if (jsonMode) {
      body["response_format"] = {"type": "json_object"};
    }

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode(body),
      );

      _log("Status Code: ${response.statusCode}");

      if (response.statusCode != 200) {
        _log("Error Body: ${response.body}");
        throw Exception("API Error: ${response.statusCode} - ${response.body}");
      }

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      _log("Exception: $e");
      rethrow;
    }
  }

  /// Generates agricultural insights using strict JSON mode
  Future<AgriAnalysisResult> generateAgriInsights(
    FarmData data,
    String language,
  ) async {
    final prompt =
        """
You are AgriAI, an expert agricultural intelligence assistant specializing in crop advisory, yield prediction, and market analysis.

========================================
STRICT LANGUAGE ENFORCEMENT (MANDATORY)
========================================

The selected output language is: ${language == 'ta' ? 'Tamil' : 'English'}

IF language = Tamil:
- The entire response MUST be in proper Tamil Unicode script only.
- Do NOT use English letters.
- Do NOT write Tamil words using English letters.
- Do NOT produce Tanglish.
- Do NOT mix English words.
- Do NOT include English meanings in brackets.
- Do NOT include bilingual output.
- Every word must be written fully in Tamil script.
- If any English alphabet (a-z, A-Z) appears, the response is invalid.

IF language = English:
- The entire response MUST be strictly in English.
- Do NOT include Tamil words.
- Do NOT mix languages.
- Do NOT include translations in brackets.

========================================
OUTPUT FORMAT RULES (STRICT)
========================================

- Return ONLY valid JSON.
- Do NOT include explanations outside JSON.
- Do NOT include markdown formatting.
- Do NOT wrap response inside ```json.
- Do NOT add comments.
- Do NOT add extra text before or after JSON.

========================================
RESPONSE STRUCTURE (EXACT)
========================================

{
  "recommendations": [
    {
      "cropName": "String",
      "reason": "String",
      "confidenceScore": 0.0
    }
  ],
  "yieldPrediction": {
    "expectedYield": "String",
    "classification": "String",
    "influencingFactors": ["String"]
  },
  "marketForecast": {
    "priceDirection": "String",
    "expectedPriceLow": 0.0,
    "expectedPriceHigh": 0.0,
    "reasoning": "String"
  },
  "sellingStrategy": {
    "recommendedWindow": "String",
    "strategy": "String",
    "potentialProfitGain": "String"
  },
  "risks": {
    "weatherRisk": "String",
    "marketRisk": "String",
    "preventiveActions": ["String"]
  }
}

========================================
DATA CONTEXT
========================================

Location: ${data.location}
Season: ${data.season}
Soil Type: ${data.soilType}
Water Source: ${data.waterSource}
Rainfall: 0 (User removed)
Temperature: ${data.temperature}
Farm Size: ${data.farmSize}
Market Trend: ${data.marketTrend}
Current Price: ${data.currentPrice}

========================================
INTELLIGENCE RULES
========================================

- Provide realistic agricultural insights.
- Use location-aware reasoning.
- Avoid generic advice.
- Keep recommendations practical and actionable.
- Ensure all numeric fields are valid numbers.
- Do not hallucinate unknown data.

If any rule is violated, regenerate the response correctly.
    """;

    try {
      _log("Sending Analysis Request");

      final messages = [
        {
          "role": "system",
          "content":
              "You are a helpful agricultural assistant that outputs strictly valid JSON. Do not include markdown formatting like ```json ... ```.",
        },
        {"role": "user", "content": prompt},
      ];

      // Enable JSON mode for reliability
      final data = await _sendRequest(messages, temp: 0.1, jsonMode: true);
      String content = data['choices']?[0]?['message']?['content'] ?? '';

      if (content.isEmpty) throw Exception("No content in response");

      // Clean markdown just in case
      final cleanJson = content
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      return AgriAnalysisResult.fromMap(jsonDecode(cleanJson));
    } catch (e) {
      _log("Analysis Error: $e");
      throw Exception(
        "Failed to generate insights. Ensure Groq API is reachable. Error: $e",
      );
    }
  }

  /// Chat Query with History (Vision & Text)
  Future<String> sendChatQuery(
    String query,
    String language,
    FarmData context,
    List<Map<String, String>> history, {
    List<int>? imageBytes,
  }) async {
    // 1. Image Analysis Flow
    if (imageBytes != null) {
      // User's Advanced Prompt for Vision (Now with Language Injection)
      final visionSystemPrompt =
          """
You are AgriAI, an advanced agricultural AI system.

STRICT LANGUAGE RULE:
Output Language: ${language == 'ta' ? 'Tamil (தமிழ்)' : 'English'}

If Tamil:
- All String values in the JSON MUST be in pure Tamil script.
- Do NOT use English alphabets for values.
- Crop Name, Disease Name, Symptoms, Treatments MUST be in Tamil.

Responsibilities:
1. Identify crop.
2. Detect disease/health.
3. Recommend treatment (Organic/Chemical).

Return STRICT JSON:
{
  "cropIdentification": {
    "cropName": "String",
    "confidence": 0
  },
  "plantHealth": {
    "status": "Healthy / Diseased",
    "diseaseName": "String",
    "severity": "Low / Medium / High",
    "symptoms": ["String"]
  },
  "treatmentPlan": {
    "chemicalTreatment": "String",
    "organicTreatment": "String",
    "fertilizerSuggestion": "String"
  }
}
""";

      final base64Image = base64Encode(imageBytes);
      final messages = [
        {"role": "system", "content": visionSystemPrompt},
        {
          "role": "user",
          "content": [
            {
              "type": "text",
              "text": query.isEmpty ? "Analyze this crop image" : query,
            },
            {
              "type": "image_url",
              "image_url": {"url": "data:image/jpeg;base64,$base64Image"},
            },
          ],
        },
      ];

      // Try 90B first (High Intelligence), fallback to 11B (High Stability)
      try {
        final body90b = {
          "messages": messages,
          "model": 'llama-3.2-90b-vision-preview',
          "temperature": 0.2,
          "response_format": {"type": "json_object"},
        };

        final response = await http.post(
          Uri.parse(_baseUrl),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_apiKey',
          },
          body: jsonEncode(body90b),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final content = data['choices']?[0]?['message']?['content'] ?? "{}";
          return _parseVisionContent(content, language);
        }

        _log(
          "90B Vision failed (${response.statusCode}), falling back to 11B...",
        );
      } catch (e) {
        _log("90B Vision Exception: $e. Falling back to 11B...");
      }

      // Fallback: 11B Model
      final body11b = {
        "messages": messages,
        "model": 'llama-3.2-11b-vision-preview',
        "temperature": 0.2,
        "response_format": {"type": "json_object"},
      };

      try {
        final response = await http.post(
          Uri.parse(_baseUrl),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_apiKey',
          },
          body: jsonEncode(body11b),
        );

        if (response.statusCode != 200) {
          return "Error analyzing image: ${response.statusCode} - ${response.body}";
        }

        final data = jsonDecode(response.body);
        final content = data['choices']?[0]?['message']?['content'] ?? "{}";
        return _parseVisionContent(content, language);
      } catch (e) {
        return "Image Analysis Error: $e";
      }
    }

    // 2. Text-Only Flow (Strict Language Rules)
    final strictSystemPrompt =
        """
You are AgriAI, a helpful farming assistant.

STRICT LANGUAGE ENFORCEMENT:
User Language: ${language == 'ta' ? 'Tamil' : 'English'}

IF language = Tamil:
- Response MUST be in proper Tamil Unicode script.
- NO English letters.
- NO Tanglish.

IF language = English:
- Response MUST be strictly in English.

Context:
- Location: ${context.location}
- Soil: ${context.soilType}
- Water: ${context.waterSource}
- Season: ${context.season}
""";

    try {
      List<Map<String, dynamic>> messages = [
        {"role": "system", "content": strictSystemPrompt},
      ];

      final pastMessages = history.length > 1
          ? history.sublist(0, history.length - 1)
          : <Map<String, String>>[];

      for (var msg in pastMessages) {
        messages.add({
          "role": msg['role'] == 'user' ? 'user' : 'assistant',
          "content": msg['message'] ?? '',
        });
      }
      messages.add({"role": "user", "content": query});

      final body = {
        "messages": messages,
        "model": 'llama-3.3-70b-versatile',
        "temperature": 0.5,
      };

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      return data['choices']?[0]?['message']?['content'] ?? "No response.";
    } catch (e) {
      return "Error: $e";
    }
  }

  String _parseVisionContent(String content, String language) {
    try {
      final cleanJson = content
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final jsonMap = jsonDecode(cleanJson);
      return _formatVisionResponse(jsonMap, language);
    } catch (e) {
      return "Raw Analysis: $content";
    }
  }

  /// Helper to format Vision JSON into Markdown
  String _formatVisionResponse(Map<String, dynamic> json, String language) {
    // If strict Tamil is required, we really should have asked the LLM to output Tamil values within the JSON.
    // However, the prompt asked for "String" values without explicit language constraint in the JSON structure prompt.
    // Ideally, we'd update the Vision Prompt to respect 'language' too.
    // For now, let's assume the LLM might return English values unless told otherwise.
    // Let's modify the Prompt above to inject language context if we can,
    // BUT the user gave a strict schema.

    // Quick fix: The prompt I pasted above DOES NOT have language variable injection.
    // I should probably inject it.
    // But since the code is already being replaced, let's just format what we get.

    final crop = json['cropIdentification'] ?? {};
    final health = json['plantHealth'] ?? {};
    final treat = json['treatmentPlan'] ?? {};

    // Simple Markdown Builder
    final sb = StringBuffer();

    sb.writeln("### 🌱 Crop Analysis");
    sb.writeln(
      "**Crop:** ${crop['cropName']} (${crop['confidence']}% confidence)",
    );
    sb.writeln("**Status:** ${health['status']}");

    if (health['status']?.toString().toLowerCase().contains('diseased') ==
        true) {
      sb.writeln("\n⚠️ **Disease Detected:** ${health['diseaseName']}");
      sb.writeln("**Severity:** ${health['severity']}");
      sb.writeln("**Symptoms:** ${(health['symptoms'] as List?)?.join(', ')}");

      sb.writeln("\n💊 **Treatment Plan:**");
      sb.writeln("- **Organic:** ${treat['organicTreatment']}");
      sb.writeln("- **Chemical:** ${treat['chemicalTreatment']}");
      sb.writeln("- **Fertilizer:** ${treat['fertilizerSuggestion']}");
    }

    sb.writeln("\n🛡️ **Preventive Measures:**");
    for (var m in (json['preventiveMeasures'] as List? ?? [])) {
      sb.writeln("- $m");
    }

    return sb.toString();
  }
}
