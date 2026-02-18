class FarmData {
  final String location;
  final String season;
  final String soilType;
  final String waterSource;
  final String temperature;
  final double farmSize;
  final String marketTrend;
  final double currentPrice;

  FarmData({
    required this.location,
    required this.season,
    required this.soilType,
    required this.waterSource,
    required this.temperature,
    required this.farmSize,
    required this.marketTrend,
    required this.currentPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'location': location,
      'season': season,
      'soilType': soilType,
      'waterSource': waterSource,
      'temperature': temperature,
      'farmSize': farmSize,
      'marketTrend': marketTrend,
      'currentPrice': currentPrice,
    };
  }

  factory FarmData.fromMap(Map<String, dynamic> map) {
    return FarmData(
      location: map['location'] ?? '',
      season: map['season'] ?? '',
      soilType: map['soilType'] ?? '',
      waterSource: map['waterSource'] ?? '',
      temperature: map['temperature'] ?? '',
      farmSize: (map['farmSize'] ?? 0).toDouble(),
      marketTrend: map['marketTrend'] ?? '',
      currentPrice: (map['currentPrice'] ?? 0).toDouble(),
    );
  }

  FarmData copyWith({
    String? location,
    String? season,
    String? soilType,
    String? waterSource,
    String? temperature,
    double? farmSize,
    String? marketTrend,
    double? currentPrice,
  }) {
    return FarmData(
      location: location ?? this.location,
      season: season ?? this.season,
      soilType: soilType ?? this.soilType,
      waterSource: waterSource ?? this.waterSource,
      temperature: temperature ?? this.temperature,
      farmSize: farmSize ?? this.farmSize,
      marketTrend: marketTrend ?? this.marketTrend,
      currentPrice: currentPrice ?? this.currentPrice,
    );
  }
}
