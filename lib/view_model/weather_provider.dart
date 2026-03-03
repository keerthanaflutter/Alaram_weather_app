import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


class WeatherProvider extends ChangeNotifier {

  double? temperature;
  double? windSpeed;
  bool isLoading = false;
  String? error;


  ///  Fetch weather data using latitude & longitude
  Future<void> fetchWeather(double lat, double lon) async {

    try {
      isLoading = true;
      notifyListeners();

      final url =
          "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current_weather=true";

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {

        final data = json.decode(response.body);

        temperature = data["current_weather"]["temperature"];
        windSpeed = data["current_weather"]["windspeed"];
        error = null;

      } else {
        error = "Failed to load weather";
      }

    } catch (e) {
      error = "Something went wrong";
    }

    isLoading = false;
    notifyListeners();
  }
}