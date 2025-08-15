import 'package:dart_ping/dart_ping.dart';
import 'package:flutter/material.dart';
import 'package:network_info_plus/network_info_plus.dart';  // Add this package

class DynamicGifWidget extends StatefulWidget {
  const DynamicGifWidget({super.key});

  @override
  State<DynamicGifWidget> createState() => _DynamicGifWidgetState();
}

class _DynamicGifWidgetState extends State<DynamicGifWidget> {
  String gifPath = 'assets/drone_offline.png'; // Default image for offline
  final String droneIp = '192.168.10.2'; // Drone's IP

  @override
  void initState() {
    super.initState();
    _checkDroneConnection();
  }

  Future<void> _checkDroneConnection() async {
    try {
      // Get local IP address of the device
      final NetworkInfo networkInfo = NetworkInfo();
      final localIp = await networkInfo.getWifiIP();
      if (localIp == null) {
        // If the local IP is null, we can return early
        setState(() {
          gifPath = 'assets/drone_offline.png';
        });
        return;
      }

      // Check if both IPs are in the same network subnet (e.g., 192.168.10.*)
      final localSubnet = '${localIp.split('.').sublist(0, 3).join('.')}.';
      final droneSubnet = '${droneIp.split('.').sublist(0, 3).join('.')}.';

      if (localSubnet != droneSubnet) {
        setState(() {
          gifPath = 'assets/drone_offline.png';
        });
        return;
      }

      // Create a Ping instance to ping the drone's IP address
      final ping = Ping(droneIp, count: 1); // Pinging once

      // Listen for the stream of ping responses
      ping.stream.listen((event) {
        // If the event has no error, it means the ping was successful
        if (event.error == null) {
          setState(() {
            gifPath = 'assets/drone_online.gif'; // Set to online if ping is successful
          });
        } else {
          setState(() {
            gifPath = 'assets/drone_offline.png'; // Set to offline if there's an error
          });
        }
      });
    } catch (e) {
      // If an exception occurs (e.g., no network or ping error), set the offline image
      setState(() {
        gifPath = 'assets/drone_offline.png';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      gifPath,
      width: MediaQuery.of(context).size.width * 0.9, // 90% of screen width
      height: MediaQuery.of(context).size.height * 0.2, // 20% of screen height
      fit: BoxFit.cover,
    );
  }
}
