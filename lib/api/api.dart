import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

class WeatherApiService{

  final String baseUrl = "http://api.weatherapi.com/v1";
  final String apiKey = "8ec28b9f92aa467ab03174500250509";

  Future<Map<String, dynamic>> getHourlyForecast(String location) async{
  final url = Uri.parse("$baseUrl/forecast.json?key=$apiKey&q=$location&days=7");
  final postHeaders = {"Content-Type":"application/json"};
  final response = await http.get(url, headers: postHeaders);
  final data = json.decode(response.body);

  if(response.statusCode != 200){
    throw Exception("Weather data can't be loaded!!: ${response.body}");
  }

  if(data.containsKey('error')){
    throw Exception(data['error']['message'] ?? 'Invalid location');
  }

 return data;

}


  Future<List<Map<String, dynamic>>> getPastSevenDaysWeather(String location) async {
    final List<Map<String, dynamic>> pastWeather = [];
    final headers = {"Content-Type": "application/json"};
    final today = DateTime.now();

    for (int i = 1; i <= 7; i++) {
      final date = today.subtract(Duration(days: i));
      final formattedDate =
          "${date.year}-${date.month.toString().padLeft(2, "0")}-${date.day.toString().padLeft(2, "0")}";

      final url = Uri.parse("$baseUrl/history.json?key=$apiKey&q=$location&dt=$formattedDate");

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data.containsKey('error')) {
          throw Exception(data['error']['message'] ?? 'Invalid location');
        }

        final forecast = data['forecast'];
        final forecastDay = forecast?['forecastday']?[0];

        if (forecastDay != null && forecastDay['hour'] != null) {
          pastWeather.addAll(List<Map<String, dynamic>>.from(forecastDay['hour']));
        } else {
          debugPrint("⚠️ No hourly data for $formattedDate");
        }
      } else {
        debugPrint("❌ Failed for $formattedDate: ${response.statusCode}");
      }
    }

    debugPrint("✅ Total hours collected: ${pastWeather.length}");
    return pastWeather;
  }




}