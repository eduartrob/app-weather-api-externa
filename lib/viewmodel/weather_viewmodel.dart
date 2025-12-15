import 'package:flutter/foundation.dart';
import '../model/weather_model.dart';
import 'weather_service.dart';

/// Weather ViewModel - Manages state and business logic for weather data
/// Uses ChangeNotifier for Provider integration (MVVM pattern)
class WeatherViewModel extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  // State
  WeatherModel? _weather;
  bool _isLoading = false;
  String? _error;
  String _currentCity = 'Suchiapa,Chiapas,MX';

  // Getters
  WeatherModel? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentCity => _currentCity;
  bool get hasData => _weather != null;

  /// Constructor - Fetch weather on initialization
  WeatherViewModel() {
    fetchWeather();
  }

  /// Fetch weather for current city
  Future<void> fetchWeather() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _weather = await _weatherService.fetchWeather(_currentCity);
      _error = null;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _weather = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Change city and fetch new weather data
  Future<void> changeCity(String newCity) async {
    if (newCity.trim().isEmpty) return;
    _currentCity = newCity.trim();
    await fetchWeather();
  }

  /// Refresh weather data
  Future<void> refresh() async {
    await fetchWeather();
  }

  /// Get display name for current city
  String get displayCity {
    if (_weather != null) {
      return _weather!.cityName.toUpperCase();
    }
    return _currentCity.split(',').first.toUpperCase();
  }
}
