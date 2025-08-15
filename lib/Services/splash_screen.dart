import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart'; // Import the video player package
import '../Pages/home_page.dart'; // Import the HomePage

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    // Initialize the video controller
    _controller = VideoPlayerController.asset('assets/logo_4.mp4')
      ..initialize().then((_) {
        // Once initialized, start playback
        _controller.play();
        _controller.setLooping(false); // Optional: loop the video
        setState(() {}); // Refresh the widget
      });
    _navigateToHome();
  }

  void _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 4));
    if (!mounted) return; // Ensure the widget is still part of the tree
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
  }

  @override
  void dispose() {
    _controller.dispose(); // Dispose of the video controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: Center(
        child: _controller.value.isInitialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio, // Use natural aspect ratio
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  height: MediaQuery.of(context).size.height * 0.5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10), // Optional: Add rounded corners
                    child: VideoPlayer(_controller),
                  ),
                ),
              )
            : const CircularProgressIndicator(), // Show a loader until the video is ready
      ),
    );
  }
}
