import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

final logger = Logger();

class WeatherWidget extends StatefulWidget {
  const WeatherWidget({super.key});

  @override
  State<WeatherWidget> createState() => _WeatherWidgetState();
}

class _WeatherWidgetState extends State<WeatherWidget> {
  bool isLoading = true;
  Map<String, dynamic> weatherData = {};

  @override
  void initState() {
    super.initState();
    fetchWeatherData();
  }

  Future<void> fetchWeatherData() async {
    const url =
        'https://api.openweathermap.org/data/2.5/weather?lat=14.0554&lon=121.1393&appid=101b4cdd3634dc27d103858e7a7d7be0';

    try {
      final response = await http.get(Uri.parse(url));
      logger.i('Response status: ${response.statusCode}');
      logger.i('Response body: ${response.body}');

      if (response.statusCode == 200) {
        setState(() {
          weatherData = json.decode(response.body);
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        logger.e('Failed to load weather data');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      logger.e('Error fetching weather data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (weatherData.isEmpty) {
      return Center(
        child: Text(
          'Weather data unavailable',
          style: GoogleFonts.poppins(color: Colors.red),
        ),
      );
    }

    final weather = weatherData['weather'][0]['description'] ?? 'N/A';
    final temp = weatherData['main']['temp'] ?? 0.0;
    final humidity = weatherData['main']['humidity'] ?? 'N/A';
    final windSpeed = weatherData['wind']['speed'] ?? 'N/A';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Weather',
          style: GoogleFonts.poppins(
            fontSize: screenWidth * 0.06, // Dynamic font size
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: screenHeight * 0.02),
        Container(
          padding: EdgeInsets.all(screenWidth * 0.04), // Responsive padding
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF1A237E), // Deep indigo
                Color(0xFF3949AB), // Indigo
                Color(0xFF6A8FCB), // Lighter blue
                Color(0xFFA5D6A7), // Soft green
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: [0.1, 0.4, 0.7, 1.0], // Control where each color transitions
            ),
            borderRadius: BorderRadius.circular(screenWidth * 0.02),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                offset: Offset(0, 4),
                blurRadius: 6,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.home, // Home icon
                        color: Colors.white,
                        size: screenWidth * 0.05, // Dynamic icon size
                      ),
                      SizedBox(width: screenWidth * 0.02), // Space between icon and text
                      Text(
                        'Banjo West',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: screenWidth * 0.045, // Dynamic font size
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.cloud, // Cloud icon for condition
                        color: Colors.white,
                        size: screenWidth * 0.05,
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Text(
                        'Condition: $weather',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: screenWidth * 0.04,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.thermostat, // Thermostat icon for temperature
                        color: Colors.white,
                        size: screenWidth * 0.05,
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Text(
                        'Temperature: ${convertKelvinToCelsius(temp)}°C',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: screenWidth * 0.04,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.water_drop, // Water drop icon for humidity
                        color: Colors.white,
                        size: screenWidth * 0.05,
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Text(
                        'Humidity: $humidity%',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: screenWidth * 0.04,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.air, // Air icon for wind speed
                        color: Colors.white,
                        size: screenWidth * 0.05,
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Text(
                        'Wind: $windSpeed km/h',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: screenWidth * 0.04,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Image.network(
                'https://openweathermap.org/img/wn/${weatherData['weather'][0]['icon']}@4x.png',
                width: screenWidth * 0.2, // Dynamic width
                height: screenHeight * 0.1, // Dynamic height
              ),
            ],
          ),
        ),
      ],
    );
  }

  String convertKelvinToCelsius(double kelvin) {
    return (kelvin - 273.15).toStringAsFixed(1);
  }
}
