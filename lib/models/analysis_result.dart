class AgriAnalysisResult {
  final List<CropRecommendation> recommendations;
  final YieldPrediction yieldPrediction;
  final MarketForecast marketForecast;
  final SellingStrategy sellingStrategy;
  final RiskAssessment risks;

  AgriAnalysisResult({
    required this.recommendations,
    required this.yieldPrediction,
    required this.marketForecast,
    required this.sellingStrategy,
    required this.risks,
  });

  factory AgriAnalysisResult.fromMap(Map<String, dynamic> map) {
    return AgriAnalysisResult(
      recommendations: List<CropRecommendation>.from(
        (map['recommendations'] as List? ?? []).map(
          (x) => CropRecommendation.fromMap(x),
        ),
      ),
      yieldPrediction: YieldPrediction.fromMap(map['yieldPrediction'] ?? {}),
      marketForecast: MarketForecast.fromMap(map['marketForecast'] ?? {}),
      sellingStrategy: SellingStrategy.fromMap(map['sellingStrategy'] ?? {}),
      risks: RiskAssessment.fromMap(map['risks'] ?? {}),
    );
  }
}

class CropRecommendation {
  final String cropName;
  final String reason;
  final double confidenceScore;

  CropRecommendation({
    required this.cropName,
    required this.reason,
    required this.confidenceScore,
  });

  factory CropRecommendation.fromMap(Map<String, dynamic> map) {
    return CropRecommendation(
      cropName: map['cropName'] ?? '',
      reason: map['reason'] ?? '',
      confidenceScore: (map['confidenceScore'] ?? 0).toDouble(),
    );
  }
}

class YieldPrediction {
  final String expectedYield;
  final String classification;
  final List<String> influencingFactors;

  YieldPrediction({
    required this.expectedYield,
    required this.classification,
    required this.influencingFactors,
  });

  factory YieldPrediction.fromMap(Map<String, dynamic> map) {
    return YieldPrediction(
      expectedYield: map['expectedYield'] ?? '',
      classification: map['classification'] ?? '',
      influencingFactors: List<String>.from(map['influencingFactors'] ?? []),
    );
  }
}

class MarketForecast {
  final String priceDirection;
  final double expectedPriceLow;
  final double expectedPriceHigh;
  final String reasoning;

  MarketForecast({
    required this.priceDirection,
    required this.expectedPriceLow,
    required this.expectedPriceHigh,
    required this.reasoning,
  });

  factory MarketForecast.fromMap(Map<String, dynamic> map) {
    return MarketForecast(
      priceDirection: map['priceDirection'] ?? '',
      expectedPriceLow: (map['expectedPriceLow'] ?? 0).toDouble(),
      expectedPriceHigh: (map['expectedPriceHigh'] ?? 0).toDouble(),
      reasoning: map['reasoning'] ?? '',
    );
  }
}

class SellingStrategy {
  final String recommendedWindow;
  final String strategy;
  final String potentialProfitGain;

  SellingStrategy({
    required this.recommendedWindow,
    required this.strategy,
    required this.potentialProfitGain,
  });

  factory SellingStrategy.fromMap(Map<String, dynamic> map) {
    return SellingStrategy(
      recommendedWindow: map['recommendedWindow'] ?? '',
      strategy: map['strategy'] ?? '',
      potentialProfitGain: map['potentialProfitGain'] ?? '',
    );
  }
}

class RiskAssessment {
  final String weatherRisk;
  final String marketRisk;
  final List<String> preventiveActions;

  RiskAssessment({
    required this.weatherRisk,
    required this.marketRisk,
    required this.preventiveActions,
  });

  factory RiskAssessment.fromMap(Map<String, dynamic> map) {
    return RiskAssessment(
      weatherRisk: map['weatherRisk'] ?? '',
      marketRisk: map['marketRisk'] ?? '',
      preventiveActions: List<String>.from(map['preventiveActions'] ?? []),
    );
  }
}
