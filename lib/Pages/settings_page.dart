import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class SettingsPage extends StatefulWidget {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  const SettingsPage({super.key, required this.flutterLocalNotificationsPlugin});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool isSwitched = true; // Initial state of the toggle

  // Function to enable notifications
  Future<void> enableNotifications() async {
    // Example: Schedule a dummy notification to demonstrate enabling notifications
    const androidDetails = AndroidNotificationDetails(
      'notification_channel',
      'Notification Channel',
      importance: Importance.high,
      priority: Priority.high,
    );
    const platformDetails = NotificationDetails(android: androidDetails);

    await widget.flutterLocalNotificationsPlugin.show(
      0,
      'Notifications Enabled',
      'You will start receiving notifications!',
      platformDetails,
      payload: 'Notification Enabled',
    );
  }

  // Function to disable notifications
  Future<void> disableNotifications() async {
    // Cancel all scheduled notifications
    await widget.flutterLocalNotificationsPlugin.cancelAll();
  }

  void toggleSwitch(bool value) {
    setState(() {
      isSwitched = value; // Update state when switch is toggled
    });

    if (isSwitched) {
      enableNotifications(); // Enable notifications when the switch is ON
    } else {
      disableNotifications(); // Disable notifications when the switch is OFF
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: GoogleFonts.poppins()),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Notifications Toggle
            ListTile(
              title: Text('Notifications', style: GoogleFonts.poppins()),
              leading: const Icon(Icons.notifications),
              trailing: Switch(
                value: isSwitched,
                activeColor: const Color.fromRGBO(0, 196, 159, 1), // Set the switch color to green
                onChanged: toggleSwitch, // Toggle notifications when switch is changed
              ),
              onTap: () {
                toggleSwitch(!isSwitched); // Toggle when the ListTile is tapped
              },
            ),
            const Divider(),
            // About Section
            ListTile(
              title: Text('About', style: GoogleFonts.poppins()),
              leading: const Icon(Icons.info),
              onTap: () {
                // Navigate to AboutPage
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutPage()),
                );
              },
            ),
            const Divider(),
          ],
        ),
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('About', style: GoogleFonts.poppins()),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0), // Add margins on the sides
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Top logo
              Image.asset(
                'assets/tcc_access.png', // Replace with your image asset path
                height: 300.0, // Adjust the logo size as needed
                width: 300.0,
              ),
              // Text section
              const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Welcome to CocoNet! ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 24.0, // Larger font size
                        fontFamily: 'Poppins',
                        color: Color.fromRGBO(0, 196, 159, 1), // Green color
                      ),
                    ),
                    TextSpan(
                      text:
                          '– your intelligent companion for coconut farming! Developed by Eugene G. Malabanan, Eunice Margareth B. Morales, Kimberly R. Mendoza, Daniel C. Balingbing, and Paul James M. Remigio, CocoNet is the result of extensive research and innovation for their thesis project titled "SeedNut Maturity and Quality Detection using Convolutional Neural Networks and Unmanned Aerial Vehicle-Based Imaging."',
                      style: TextStyle(
                        fontSize: 12.0,
                        fontFamily: 'Poppins',
                        height: 1.5,
                        color: Color.fromARGB(255, 0, 0, 0),
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 120.0), // Space between text and bottom logo

              // Bottom logo and copyright text
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/logo.png', // Replace with your image asset path
                    height: 80.0, // Adjust the logo size as needed
                    width: 80.0,
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    'Coconet Copyright © 2025',
                    style: GoogleFonts.poppins(
                      fontSize: 12.0,
                      fontWeight: FontWeight.normal,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
