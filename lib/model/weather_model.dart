/// Weather Model - Represents weather data from OpenWeatherMap API
class WeatherModel {
  final String cityName;
  final double temperature;
  final double tempMax;
  final double tempMin;
  final int humidity;
  final double windSpeed;
  final double feelsLike;
  final String description;
  final String icon;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.tempMax,
    required this.tempMin,
    required this.humidity,
    required this.windSpeed,
    required this.feelsLike,
    required this.description,
    required this.icon,
  });

  /// Factory constructor to parse JSON from OpenWeatherMap API
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['name'] ?? '',
      temperature: (json['main']['temp'] as num).toDouble(),
      tempMax: (json['main']['temp_max'] as num).toDouble(),
      tempMin: (json['main']['temp_min'] as num).toDouble(),
      humidity: json['main']['humidity'] as int,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      icon: json['weather'][0]['icon'] ?? '01d',
    );
  }

  /// Get Spanish description for weather condition
  String get descriptionEs {
    final Map<String, String> translations = {
      'clear sky': 'Despejado',
      'few clouds': 'Pocas nubes',
      'scattered clouds': 'Nubes dispersas',
      'broken clouds': 'Parcialmente nublado',
      'overcast clouds': 'Nublado',
      'shower rain': 'Lluvia ligera',
      'rain': 'Lluvia',
      'light rain': 'Lluvia ligera',
      'moderate rain': 'Lluvia moderada',
      'heavy intensity rain': 'Lluvia intensa',
      'thunderstorm': 'Tormenta',
      'snow': 'Nieve',
      'mist': 'Neblina',
      'fog': 'Niebla',
      'haze': 'Bruma',
    };
    return translations[description.toLowerCase()] ?? description;
  }

  /// Check if it's a sunny/clear condition
  bool get isSunny => icon.contains('01') || icon.contains('02');
  
  /// Check if it's raining
  bool get isRainy => icon.contains('09') || icon.contains('10') || icon.contains('11');
  
  /// Check if it's cloudy
  bool get isCloudy => icon.contains('03') || icon.contains('04');
  
  /// Check if it's snowing
  bool get isSnowy => icon.contains('13');
  
  /// Check if it's misty/foggy
  bool get isMisty => icon.contains('50');
  
  /// Check if it's night (icon ends with 'n')
  bool get isNight => icon.endsWith('n');
}
