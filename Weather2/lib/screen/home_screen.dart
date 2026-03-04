import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Step 2A: Import shared_preferences
import '../models/weather_model.dart';
import '../services/weather_services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _service = WeatherService();
  final TextEditingController _controller = TextEditingController();
  WeatherModel? _weather;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Step 1A: New state variable for temperature unit
  bool _isCelsius = true;

  // Step 2D: Initialize with last saved city
  @override
  void initState() {
    super.initState();
    _loadLastCity();
  }

  // Part 1 — dispose() method for memory cleanup
  @override
  void dispose() {
    _controller.dispose(); // Free up controller memory
    super.dispose();       // Parent class cleanup (MUST be last)
  }

  // Step 2B: Save last searched city
  Future<void> _saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_city', city);
  }

  // Step 2C: Load last searched city
  Future<void> _loadLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCity = prefs.getString('last_city');
    if (lastCity != null) {
      setState(() {
        _controller.text = lastCity;
      });
    }
  }

  // Step 1B: Temperature converter method
  double _getDisplayTemp() {
    if (_weather == null) return 0.0;
    if (_isCelsius) return _weather!.temperature;
    return (_weather!.temperature * 9 / 5) + 32;
  }

  // Weather icon helper method
  String _getWeatherIcon(String description) {
    final desc = description.toLowerCase();

    if (desc.contains('clear')) return '☀️';
    if (desc.contains('cloud')) return '⛅';
    if (desc.contains('rain')) return '🌧️';
    if (desc.contains('storm')) return '⛈️';
    if (desc.contains('snow')) return '❄️';
    if (desc.contains('mist') || desc.contains('fog')) return '🌫️';
    return '🌡️';
  }

  // Background color helper method
  Color _getBackgroundColor(String description) {
    final desc = description.toLowerCase();

    if (desc.contains('clear')) return const Color(0xFF87CEEB); // Sky blue
    if (desc.contains('cloud')) return const Color(0xFFB0BEC5); // Grey
    if (desc.contains('rain')) return const Color(0xFF546E7A); // Steel blue-grey
    if (desc.contains('storm')) return const Color(0xFF37474F); // Dark grey
    if (desc.contains('snow')) return const Color(0xFFE3F2FD); // Light blue-white
    if (desc.contains('mist') || desc.contains('fog')) return const Color(0xFFCFD8DC); // Light grey
    return const Color(0xFF87CEEB); // Default sky blue
  }

  Future<void> _fetchWeather() async {
    // Part 2 — Keyboard dismiss (must be first line)
    FocusScope.of(context).unfocus(); // Closes keyboard immediately

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final weather = await _service.fetchWeather(_controller.text);
      
      // Step 2E: Save city only on successful fetch
      await _saveLastCity(_controller.text);
      
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic background color
    final bgColor = _weather != null
        ? _getBackgroundColor(_weather!.description)
        : const Color(0xFF87CEEB);

    return Scaffold(
      backgroundColor: bgColor,
      // Step 1C: Add toggle button to AppBar
      appBar: AppBar(
        title: const Text('Weather App'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isCelsius = !_isCelsius;
                });
              },
              child: Chip(
                label: Text(_isCelsius ? '°C' : '°F'),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Enter city name',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            
            // Button with loading state
            ElevatedButton(
              onPressed: _isLoading ? null : _fetchWeather,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Search'),
            ),
            const SizedBox(height: 30),

            // Loading indicator with text
            if (_isLoading)
              Column(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(
                    'Fetching weather...',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),

            // Error display with icon
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),

            // Weather display card
            if (_weather != null)
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text(
                        _getWeatherIcon(_weather!.description),
                        style: const TextStyle(fontSize: 60),
                      ),
                      const SizedBox(height: 4),
                      // Step 1D: Updated temperature display with toggle support
                      Text(
                        '${_getDisplayTemp().toStringAsFixed(1)}${_isCelsius ? '°C' : '°F'}',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _weather!.cityName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _weather!.description,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('Humidity: ${_weather!.humidity}%'),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}