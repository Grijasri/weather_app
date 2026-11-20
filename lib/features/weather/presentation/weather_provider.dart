import 'package:flutter/material.dart';
import '../data/weather_repository.dart';
import '../data/weather_model.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherRepository repository = WeatherRepository();

  WeatherModel? weather;
  bool isLoading = false;
  String? error;

  Future<void> fetchWeather() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      weather = await repository.getWeather();
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }
}