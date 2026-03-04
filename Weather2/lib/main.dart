import 'package:flutter/material.dart';
import 'services/weather_services.dart';
import 'screen/home_screen.dart';


void main() async {
  final service = WeatherService();

  try {
    final weather = await service.fetchWeather('Manila');
    print('City: ${weather.cityName}');
    print('Temp: ${weather.temperature}°C');
    print('Desc: ${weather.description}');
    print('Humidity: ${weather.humidity}%');
  } catch (e) {
    print('Error: $e');
  }

  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
