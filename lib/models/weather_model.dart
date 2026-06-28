class WeatherModel {
  final double temperature;
  final double windSpeed;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final String cityName;

  WeatherModel({
    required this.temperature,
    required this.windSpeed,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.cityName,
  });

  
  factory WeatherModel.fromJson(Map<String, dynamic> json, String cityName) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    return WeatherModel(
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      tempMin: (daily['temperature_2m_min'][0] as num).toDouble(),
      tempMax: (daily['temperature_2m_max'][0] as num).toDouble(),
      cityName: cityName,
    );
  }
}
