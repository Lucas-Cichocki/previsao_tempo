import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  /// Busca o clima a partir de latitude e longitude.
  /// Usa a Open-Meteo (gratuita, sem chave de API).
  static Future<WeatherModel> fetchByCoordinates(
    double lat,
    double lon,
    String cityName,
  ) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$lat'
      '&longitude=$lon'
      '&current=temperature_2m,relative_humidity_2m,wind_speed_10m'
      '&daily=temperature_2m_max,temperature_2m_min'
      '&timezone=America%2FSao_Paulo'
      '&forecast_days=1',
    );

    debugPrint('WeatherService URL: $url');

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar clima: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return WeatherModel.fromJson(json, cityName);
  }

  /// Busca o clima a partir do nome de uma cidade usando a API de geocoding
  /// da Open-Meteo para converter nome → coordenadas.
  static Future<WeatherModel> fetchByCity(String cityName) async {
    // 1. Geocoding: nome → lat/lon
    final geoUrl = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search'
      '?name=${Uri.encodeComponent(cityName)}'
      '&count=1'
      '&language=pt'
      '&format=json',
    );

    final geoResponse = await http.get(geoUrl);

    if (geoResponse.statusCode != 200) {
      throw Exception('Erro no geocoding: ${geoResponse.statusCode}');
    }

    final geoJson = jsonDecode(geoResponse.body) as Map<String, dynamic>;
    final results = geoJson['results'] as List<dynamic>?;

    if (results == null || results.isEmpty) {
      throw Exception('Cidade não encontrada: $cityName');
    }

    final place = results.first as Map<String, dynamic>;
    final lat = (place['latitude'] as num).toDouble();
    final lon = (place['longitude'] as num).toDouble();

    // 2. Clima com as coordenadas obtidas
    return fetchByCoordinates(lat, lon, cityName);
  }
}
