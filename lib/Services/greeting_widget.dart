import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GreetingWidget extends StatelessWidget {
  const GreetingWidget({super.key});

  String getGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 0 && hour < 12) {
      return "Magandang Umaga, Farmers"; // Morning
    } else if (hour >= 12 && hour < 18) {
      return "Magandang Tanghali, Farmers"; // Noon
    } else {
      return "Magandang Gabi, Farmers"; // Evening
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Text(
      getGreeting(),
      style: GoogleFonts.poppins(
        fontSize: screenWidth * 0.05, // Responsive font size
        fontWeight: FontWeight.bold,
        color: const Color.fromRGBO(0, 196, 159, 1), // Adjust the color as needed
      ),
    );
  }
}
