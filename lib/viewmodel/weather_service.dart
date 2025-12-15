import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/weather_model.dart';

/// Service for fetching weather data from OpenWeatherMap API
class WeatherService {
  // OpenWeatherMap API key - Free tier
  static const String _apiKey = '4d8fb5b93d4af21d66a2948710284366';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  /// Fetch weather data for a given city
  /// Returns WeatherModel on success, throws exception on error
  Future<WeatherModel> fetchWeather(String city) async {
    try {
      final url = Uri.parse(
        '$_baseUrl?q=$city&appid=$_apiKey&units=metric&lang=es',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return WeatherModel.fromJson(json);
      } else if (response.statusCode == 404) {
        throw Exception('Ciudad no encontrada');
      } else {
        throw Exception('Error al obtener datos del clima');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('ClientException')) {
        throw Exception('Sin conexión a internet');
      }
      rethrow;
    }
  }
}
