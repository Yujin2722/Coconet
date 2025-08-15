// ignore_for_file: avoid_print, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timezone/timezone.dart' as tz;
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsPage extends StatefulWidget {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  const NotificationsPage({
    super.key,
    required this.flutterLocalNotificationsPlugin,
  });

  @override
  NotificationsPageState createState() => NotificationsPageState();
}

class NotificationsPageState extends State<NotificationsPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  DateTime? _selectedDateTime;
  List<String> scheduledNotifications = [];

  @override
  void initState() {
    super.initState();
    _loadScheduledNotifications();
  }

  // Load scheduled notifications from SharedPreferences
  Future<void> _loadScheduledNotifications() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      scheduledNotifications = prefs.getStringList('scheduledNotifications') ?? [];
    });
  }

  // Save scheduled notifications to SharedPreferences
  Future<void> _saveScheduledNotifications() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('scheduledNotifications', scheduledNotifications);
  }

  // Schedule a new notification
  Future<void> _scheduleNotification(
      String title, String body, DateTime scheduledDateTime) async {
    final tz.TZDateTime scheduledTZDateTime = tz.TZDateTime.from(
      scheduledDateTime,
      tz.local,
    );
    Int64List vibrationPattern = Int64List.fromList([0, 2000, 1000, 1000]);
    final AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'scheduled_channel',
      'Scheduled Notifications',
      importance: Importance.high,
      priority: Priority.high,
      vibrationPattern: vibrationPattern,
      enableVibration: true,
    );

    final NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await widget.flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      title,
      body,
      scheduledTZDateTime,
      platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.exact,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    // Add notification to the list and save it to SharedPreferences
    if (mounted) {
      setState(() {
        scheduledNotifications.add('$title at ${scheduledDateTime.toString()}');
      });
      await _saveScheduledNotifications(); // Save the list
    }
  }

  // Cancel a scheduled notification
  Future<void> _cancelNotification(int id) async {
    await widget.flutterLocalNotificationsPlugin.cancel(id);
    // Remove the notification from the list and save it to SharedPreferences
    if (mounted) {
      setState(() {
        scheduledNotifications.removeAt(id); // Assuming id is the index
      });
      await _saveScheduledNotifications();
    }
  }

  Future<void> pickDateTime() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null && mounted) {
      final TimeOfDay? timePicked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(DateTime.now()),
      );
      if (timePicked != null && mounted) {
        setState(() {
          _selectedDateTime = DateTime(
            picked.year,
            picked.month,
            picked.day,
            timePicked.hour,
            timePicked.minute,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Schedule Notifications',
          style: GoogleFonts.poppins(
            fontSize: 24,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Notification Title',
                border: const OutlineInputBorder(),
                labelStyle: GoogleFonts.poppins(
                  color: const Color.fromRGBO(0, 196, 159, 1),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _bodyController,
              decoration: InputDecoration(
                labelText: 'Notification Body',
                border: const OutlineInputBorder(),
                labelStyle: GoogleFonts.poppins(
                  color: const Color.fromRGBO(0, 196, 159, 1),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _selectedDateTime == null
                  ? 'No Date and Time Selected'
                  : 'Scheduled DateTime: $_selectedDateTime',
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: const Color.fromRGBO(0, 196, 159, 1),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: pickDateTime,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromRGBO(0, 196, 159, 1),
                    minimumSize: const Size(150, 50),
                  ),
                  child: Text(
                    'Pick Date & Time',
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (_selectedDateTime != null &&
                        _titleController.text.isNotEmpty &&
                        _bodyController.text.isNotEmpty) {
                      try {
                        print("Attempting to schedule notification");
                        await _scheduleNotification(
                          _titleController.text,
                          _bodyController.text,
                          _selectedDateTime!,
                        );
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Notification Scheduled Successfully!'),
                            ),
                          );
                        }
                      } catch (e) {
                        print("Error occurred: $e");
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Failed to schedule notification: $e'),
                            ),
                          );
                        }
                      }
                    } else {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Please fill all fields and select a date'),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromRGBO(0, 196, 159, 1),
                    minimumSize: const Size(150, 50),
                  ),
                  child: Text(
                    'Schedule Notification',
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Scheduled Notifications:',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color.fromRGBO(31, 38, 48, 1),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: scheduledNotifications.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              scheduledNotifications[index],
                              style: GoogleFonts.poppins(fontSize: 14),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await _cancelNotification(index);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
