import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';
import 'status_page.dart';
import 'settings_page.dart';
import 'camera_page.dart';
import '/Pages/albums_page.dart';
import '/Pages/notifications_page.dart';
import '/Services/weather_widget.dart';
import 'package:coconet_w/Services/database_helper.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '/Services/greeting_widget.dart';
import '/Services/tutorial_page.dart';
import '/Services/drone_statuspage.dart';

final logger = Logger();

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> with ChangeNotifier {
  int _selectedIndex = 0;
  late int imageId;
  int seedlingCount = 0; 
  int immatureCount = 0;
  int cutCount = 0;
  int deformedCount = 0;
  int rodentdamagedCount = 0;
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
  int get selectedIndex => _selectedIndex;

  void updateIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  @override
  void initState() {
    super.initState();    
    verifyPermissions();
    fetchCounts();
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const initializationSettingsAndroid = AndroidInitializationSettings('app_icon');
  const initializationSettings = InitializationSettings(
  android: initializationSettingsAndroid,
);
  flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<void> fetchCounts() async {
    final counts = await DatabaseHelper.instance.aggregateClassCounts();
    logger.i("Fetched Counts: $counts");
    setState(() {
      cutCount = counts['0'] ?? 0; 
      deformedCount = counts['1'] ?? 0;
      seedlingCount = counts['2'] ?? 0; 
      immatureCount = counts['3'] ?? 0;
      rodentdamagedCount = counts['4'] ?? 0;  
      logger.i("Seedling count: $seedlingCount, Immature count: $immatureCount"); 
    });
  } 

  // Function to check and request storage permission
  Future<void> verifyPermissions() async {
    var status = await Permission.storage.status;
    if (status.isGranted) {
      logger.i("Permission granted");
    } else {
      await Permission.storage.request();
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(
            'assets/logo.png',
            fit: BoxFit.cover,
          ),
        ),
        title: const Text(''),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.quiz_sharp),
            color: const Color.fromRGBO(31, 38, 48, 1),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TutorialPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            color: const Color.fromRGBO(31, 38, 48, 1),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsPage(flutterLocalNotificationsPlugin: flutterLocalNotificationsPlugin)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications, color: Color.fromRGBO(31, 38, 48, 1)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NotificationsPage(
                    flutterLocalNotificationsPlugin: flutterLocalNotificationsPlugin,
                  ),
                ),
              );
              }
              )
        ],
      ),
      body: _buildPageContent(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        iconSize: MediaQuery.of(context).size.width * 0.09,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: _buildIcon('assets/home.png', 0),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: _buildIcon('assets/status.png', 1),
            label: 'Status',
          ),
          BottomNavigationBarItem(
            icon: _buildIcon('assets/dashboard.png', 2),
            label: 'Camera',
          ),
          BottomNavigationBarItem(
            icon: _buildIcon('assets/images.png', 3),
            label: 'Albums',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color.fromRGBO(0, 196, 159, 1),
        unselectedItemColor: const Color.fromRGBO(31, 38, 48, 1),
        selectedLabelStyle: GoogleFonts.poppins(
          fontSize: MediaQuery.of(context).size.width * 0.03,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontSize: MediaQuery.of(context).size.width * 0.03,
          fontWeight: FontWeight.w400,
        ),
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildIcon(String assetPath, int index) {
    Color iconColor =
        _selectedIndex == index ? const Color.fromRGBO(0, 196, 159, 1) : Colors.black54;

    return Center(
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
        child: Image.asset(
          assetPath,
          width: MediaQuery.of(context).size.width * 0.08,
          height: MediaQuery.of(context).size.width * 0.09,
        ),
      ),
    );
  }

  Widget _buildPageContent(int index) {
    final pages = [
      HomePageContent(seedlingCount: seedlingCount,
      immatureCount: immatureCount, 
      fetchCounts: fetchCounts),
      StatusPage(seedlingCount: seedlingCount,
      immatureCount: immatureCount,
      cutCount: cutCount,
      deformedCount: deformedCount,
      rodentdamagedCount: rodentdamagedCount,
      fetchCounts: fetchCounts,
      
      ),
      const CameraPage(),
      const AlbumsPage(),
    ];

    return pages[index];
  }
}

class HomePageNotifier extends ChangeNotifier {
  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  void updateIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }
}

class HomePageContent extends StatelessWidget {
  final int seedlingCount;
  final int immatureCount;
  final Future<void> Function() fetchCounts;

  const HomePageContent({super.key, 
  required this.seedlingCount,
  required this.immatureCount,
  required this.fetchCounts});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Home',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    color: const Color.fromRGBO(31, 38, 48, 1),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20.0),
              child: const Column(
                children: [
                  DynamicGifWidget(),
                  SizedBox(height: 8.0),
                  GreetingWidget(),
                ],
              ),
            ),
          ),

            const SizedBox(height: 20.0),
            const WeatherWidget(),
            const SizedBox(height: 10.0),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Seednut Count',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        color: const Color.fromRGBO(31, 38, 48, 1),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      color: const Color.fromRGBO(0, 196, 159, 1),
                      onPressed: () => fetchCounts(),
                    ),
                  ],
                ),
                const SizedBox(height: 1.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                  Expanded(
                    child: _buildCountBox(
                      'Seedlings',
                      seedlingCount,
                      const LinearGradient(
                        colors: [
                          Color.fromRGBO(0, 196, 159, 1),
                          Color.fromRGBO(66, 218, 166, 1),
                          Color.fromRGBO(98, 230, 170, 1), 
                          Color.fromRGBO(131, 240, 174, 1), 
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      context,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: _buildCountBox(
                      'Immature',
                      immatureCount,
                      const LinearGradient(
                        colors: [
                          Color.fromRGBO(0, 196, 159, 1), 
                          Color.fromRGBO(66, 218, 166, 1), 
                          Color.fromRGBO(98, 230, 170, 1),
                          Color.fromRGBO(131, 240, 174, 1), 
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      context,
                    ),
                  ),
                ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  

  Widget _buildCountBox(String label, int count, Gradient gradient, BuildContext context) {
  final screenWidth = MediaQuery.of(context).size.width;
  final screenHeight = MediaQuery.of(context).size.height;

  return Container(
    height: screenHeight * 0.12, 
    width: screenWidth * 0.35,  
    padding: EdgeInsets.all(screenWidth * 0.04), 
    decoration: BoxDecoration(
      gradient: gradient,
      borderRadius: BorderRadius.circular(screenWidth * 0.04), 
      border: Border.all(color: Colors.transparent, width: 1), 
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: screenWidth * 0.05, 
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: screenHeight * 0.01), 
        Text(
          count.toString(),
          style: GoogleFonts.poppins(
            fontSize: screenWidth * 0.071, 
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    ),
  );
}
}