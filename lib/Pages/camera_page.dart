import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:coconet_w/Services/database_helper.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:google_fonts/google_fonts.dart';
import '/Pages/drone_page.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  CameraPageState createState() => CameraPageState();
}

class CameraPageState extends State<CameraPage> {
  late CameraController _cameraController;
  bool _isCameraInitialized = false;
  bool _isUsingPhoneCamera = false;
  bool _isOptionSelected = false;
  final List<String> _imagePaths = [];
  
  // Drone Camera variables
  http.Client? _client;

  @override
  void dispose() {
    if (_isCameraInitialized) {
      _cameraController.dispose();
    }
    _client?.close();  // Close HTTP client if initialized
    super.dispose();
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      await _initializeCamera();
    } else {
      if (mounted) {
        setState(() {
          _isCameraInitialized = false;
        });
      }
    }
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isNotEmpty) {
      _cameraController = CameraController(
        cameras[0],
        ResolutionPreset.medium,
      );
      await _cameraController.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    }
  }

   Future<void> _captureImage() async {
    final tempDir = await getTemporaryDirectory();
    final filePath = '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.png';

    try {
      final XFile picture = await _cameraController.takePicture();
      await picture.saveTo(filePath);

      if (!mounted) return;

      // Show dialog to choose an album or delete the image
      final selectedAlbum = await _showAlbumSelectionDialog(filePath);

      if (selectedAlbum != null) {
        // Save the image to the selected album
        await DatabaseHelper.instance.insertImage({
          'path': filePath,
          'album_id': selectedAlbum['id'], // Associate the image with the selected album
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Image saved to album: ${selectedAlbum['name']}', style: GoogleFonts.poppins(),)),
          );
        }
      } else {
        // Delete the image if no album is selected
        final file = File(filePath);
        if (await file.exists()) {
          await file.delete();
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Image discarded', style: GoogleFonts.poppins(),)),
          );
        }
      }

      if (mounted) {
        setState(() {
          _imagePaths.add(filePath);
        });
      }
    } catch (e) {
      debugPrint("Error capturing image: $e");
    }
  }

  Future<Map<String, dynamic>?> _showAlbumSelectionDialog(String filePath) async {
    // Fetch the list of albums from the database
    final albums = await DatabaseHelper.instance.fetchAlbums();

    if (!mounted) return null;

    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Save Image to Album', style: GoogleFonts.poppins(),),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: albums.length,
              itemBuilder: (context, index) {
                final album = albums[index];
                return ListTile(
                  title: Text(album['name'], style: GoogleFonts.poppins(),),
                  onTap: () {
                    Navigator.of(context).pop(album);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(null);
              },
              child: Text('Delete Image', style: GoogleFonts.poppins(color: const Color.fromRGBO(0, 196, 159, 1)),),
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isOptionSelected ? Colors.black : Colors.white,
      body: Stack(
        children: [
          // Display the camera preview if initialized and option selected
          if (_isOptionSelected && _isUsingPhoneCamera)
            _isCameraInitialized
                ? SizedBox(
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height,
                    child: CameraPreview(_cameraController),
                  )
                : const Center(child: CircularProgressIndicator()),

          // Display selection buttons if no option has been selected
          if (!_isOptionSelected)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () async {
                    setState(() {
                      _isUsingPhoneCamera = true;
                      _isOptionSelected = true;
                      _isCameraInitialized = false;
                    });
                    await _requestCameraPermission();
                  },
                  child: Container(
                    width: 300, 
                    height: 150,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20), 
                      image: const DecorationImage(
                        image: AssetImage('assets/phone_camera.png'), 
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const DronePage()),
                    );

                    setState(() {
                      _isUsingPhoneCamera = false;
                      _isOptionSelected = true;
                    });
                  },
                  child: Container(
                    width: 300,
                    height: 150,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: AssetImage('assets/access_drone.png'), // Replace with your second image
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
          // Custom back button overlay at the top
          if (_isOptionSelected)
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black54,
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    setState(() {
                      _isOptionSelected = false;
                      if (_isUsingPhoneCamera) {
                        _isCameraInitialized = false;
                        _cameraController.dispose();
                      }
                      // Reset video stream if using drone camera
                      
                    });
                  },
                ),
              ),
            ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _isUsingPhoneCamera && _isCameraInitialized
          ? FloatingActionButton(
              onPressed: _captureImage,
              backgroundColor: const Color.fromRGBO(0, 196, 159, 1),
              child: const Icon(Icons.camera_alt),
            )
          : null,
    );
  }
}
