import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TutorialPage extends StatelessWidget {
  const TutorialPage({super.key});

  @override
  Widget build(BuildContext context) {
    // List of tutorial images
    final List<String> tutorials = [
    'assets/tutorial_page1.png',
    'assets/tutorial_page2.png',
    'assets/tutorial_page3.png',
    'assets/tutorial_page4.png',
    'assets/tutorial_page5.png',
    'assets/tutorial_page6.png',
    'assets/tutorial_page7.png',
    'assets/tutorial_page8.png',
    'assets/tutorial_page9.png',
    'assets/tutorial_page10.png',
    'assets/tutorial_page11.png',
    'assets/tutorial_page12.png',
    'assets/tutorial_page13.png',
    'assets/tutorial_page14.png',
    'assets/tutorial_page15.png',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "User's Guide",
          style: GoogleFonts.poppins(
            color: const Color.fromRGBO(31, 38, 48, 1),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color.fromRGBO(31, 38, 48, 1)),
      ),
      body: PageView.builder(
        itemCount: tutorials.length,
        itemBuilder: (context, index) {
          return _buildFullScreenImage(tutorials[index]);
        },
      ),
    );
  }

  Widget _buildFullScreenImage(String imagePath) {
    return Image.asset(
      imagePath,
      fit: BoxFit.contain, // Adjust this to BoxFit.cover for different behavior
    );
  }
}
