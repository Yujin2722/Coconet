// ignore_for_file: avoid_print

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:coconet_w/controllers/drone_controller.dart'; // Make sure to import the DroneController class
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class DronePage extends StatefulWidget {
  const DronePage({super.key});

  @override
  DronePageState createState() => DronePageState();
}

class DronePageState extends State<DronePage> {
  DroneController droneController = DroneController();
  String batteryStatus = "";
  bool isStreaming = false; // Default to false as the stream starts off
  String videoStreamLog = ""; // To store the video stream logs
  final String baseUrl = 'http://192.168.10.3:5002';

  @override
  void initState() {
    super.initState();
    _initializeDrone();
  }

  // Method to capture an image
  Future<void> captureImage() async {
  final url = Uri.parse('$baseUrl/take_picture');
  try {
    final response = await http.get(url);
    if (response.statusCode == 200) {
      // Get the directory to save the image
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/captured_image_${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Save the image
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      print("Image saved locally at: $filePath");
    } else {
      print("Failed to capture image. Status code: ${response.statusCode}");
    }
  } catch (e) {
    print("Error capturing image: $e");
  }
}

  // Initialize the drone and start the video stream
  Future<void> _initializeDrone() async {
    await droneController.setupUDPClient();
    // Request the battery status
    droneController.requestBatteryStatus((status) {
      setState(() {
        batteryStatus = status;
      });
    });
  }

  // Method to start/stop the video stream
  void _toggleVideoStream() {
    setState(() {
      if (isStreaming) {
        droneController.stopVideoStream();
        isStreaming = false;
        videoStreamLog = "Video stream stopped."; // Add log for stop
      } else {
        droneController.sendMessage('streamon');
        isStreaming = true;
        videoStreamLog = "Video stream started."; // Add log for start
      }
    });
  }


  // Movement command methods
  void _moveUp() => droneController.moveUp(20);
  void _moveDown() => droneController.moveDown(20);
  void _moveLeft() => droneController.moveLeft(20);
  void _moveRight() => droneController.moveRight(20);
  void _moveForward() => droneController.moveForward(20);
  void _moveBack() => droneController.moveBack(20);
  void _stop() => droneController.stop();

  @override
  void dispose() {
    super.dispose();
    droneController.dispose();
  }

  // Widget builder for control buttons
  Widget _buildControlButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: 70,
      height: 40,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[800],
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          textStyle: const TextStyle(fontSize: 14),
        ),
        child: Text(label),
      ),
    );
  }

  // Widget builder for action buttons
  Widget _buildActionButton(String label, Color color, VoidCallback onPressed) {
    return SizedBox(
      width: 150,
      height: 40,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
        ),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String videoStreamUrl = 'http://192.168.10.3:5002/video'; // Replace with Flask server IP

    return Scaffold(
      appBar: AppBar(
        title: const Text('Drone Controller'),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            // Start/Stop video stream button
            ElevatedButton(
              onPressed: _toggleVideoStream,
              style: ElevatedButton.styleFrom(
                backgroundColor: isStreaming
                    ? const Color.fromRGBO(244, 67, 54, 1)
                    : const Color.fromRGBO(0, 196, 159, 1), // Red for Stop, Green for Start
                foregroundColor: Colors.white, // Set text color to white
              ),
              child: Text(isStreaming ? 'Stop Video Stream' : 'Start Video Stream'),
            ),
            const SizedBox(height: 10),
            // Video stream display
            SizedBox(
              width: 300,
              height: 300,
              child: Image.network(
                videoStreamUrl,
                fit: BoxFit.cover,
                repeat: ImageRepeat.noRepeat,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              (loadingProgress.expectedTotalBytes ?? 1)
                          : null,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            // Battery status display
            Text('Battery: $batteryStatus%', style: const TextStyle(fontSize: 10)),
            const SizedBox(height: 10),
            // Control buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildControlButton("Left", () => _moveLeft()),
                      const SizedBox(width: 5),
                      _buildControlButton("Up", () => _moveUp()),
                      const SizedBox(width: 5),
                      _buildControlButton("Right", () => _moveRight()),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildControlButton("Back", () => _moveBack()),
                      const SizedBox(width: 5),
                      _buildControlButton("Stop", () => _stop()),
                      const SizedBox(width: 5),
                      _buildControlButton("Forward", () => _moveForward()),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildControlButton("Down", () => _moveDown()),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Action Buttons (Take Off and Land)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // First Column: Take Off and Land buttons
                  Column(
                    children: [
                      _buildActionButton(
                        "Take Off",
                        const Color.fromRGBO(0, 196, 159, 1),
                        () => droneController.sendCommand("takeoff"),
                      ),
                      const SizedBox(height: 10),
                      _buildActionButton(
                        "Land",
                        Colors.red,
                        () => droneController.sendCommand("land"),
                      ),
                    ],
                  ),
                  const SizedBox(width: 10), // Space between the columns
                  // Second Column: Capture Image button
                  Column(
                    children: [
                      _buildActionButton(
                        "Capture",
                        Colors.blue,
                        () => captureImage(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
