import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:coconet_w/Services/database_helper.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:google_fonts/google_fonts.dart';

class ImagesPage extends StatefulWidget {
  final int albumId;
  final String albumName;

  const ImagesPage({super.key, required this.albumId, required this.albumName});

  @override
  ImagesPageState createState() => ImagesPageState();
}

class ImagesPageState extends State<ImagesPage> {
  List<Map<String, dynamic>> _images = [];
  bool _isSelectionMode = false;
  final Set<int> _selectedIndexes = {};
  final Logger logger = Logger();
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchImages();
  }

  Future<void> _fetchImages() async {
  try {
    // Fetch images from the database for the specific album ID
    final images = await DatabaseHelper.instance.fetchImages(albumId: widget.albumId);
    Logger().i('Fetched Images for album ${widget.albumId}: $images');

    // Update the state to display the images
    setState(() {
      _images = images.map((image) {
        return {
          'id': image['id'].toString(),
          'path': image['path'] as String,
        };
      }).toList();
    });
  } catch (e) {
    Logger().e('Error fetching images: $e');
  }
}

  // Pick an image from device gallery
  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final pickedImagePath = pickedFile.path;
      final fileName = pickedFile.name;

      // Save the image in the app's directory
      final savedImage = await File(pickedImagePath).copy('${appDir.path}/$fileName');

      // Insert the image into the database with the album ID
      await DatabaseHelper.instance.insertImage({
        'path': savedImage.path,
        'album_id': widget.albumId, 
      });

      // Refresh the image list
      _fetchImages();
    }
  }

  // Rename the selected image
  Future<void> _renameSelectedImage() async {
    if (_selectedIndexes.isEmpty) return;

    final int selectedIndex = _selectedIndexes.first;
    final Map<String, dynamic> image = _images[selectedIndex];
    final String imagePath = image['path']!;
    final int imageId = int.parse(image['id']!);
    final oldFile = File(imagePath);

    // Show dialog to input new name
    final newNameController = TextEditingController();
    final newName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Rename Image', style: GoogleFonts.poppins(),),
          content: TextField(
            controller: newNameController,
            decoration: const InputDecoration(hintText: 'Enter new image name'),
          ),
          actions: [
            TextButton(
              child: Text('Cancel', style: GoogleFonts.poppins(color: const Color.fromRGBO(0, 196, 159, 1))),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Rename', style: GoogleFonts.poppins(color: const Color.fromRGBO(0, 196, 159, 1))),
              onPressed: () {
                Navigator.of(context).pop(newNameController.text);
              },
            ),
          ],
        );
      },
    );

    if (newName != null && newName.isNotEmpty) {
      // Get the new file path with the new name, preserving the extension
      final newFilePath = path.join(oldFile.parent.path, '$newName${path.extension(imagePath)}');

      try {
        // Rename the file
        final newFile = await oldFile.rename(newFilePath);

        // Update the database with the new path and file name
        await DatabaseHelper.instance.renameImage(imageId, newFile.path);

        // Check if the widget is still mounted before updating the UI
        if (!mounted) return;

        // Fetch the updated list of images
        _fetchImages();
      } catch (e) {
        if (!mounted) return;
        // If renaming fails, show an error message
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to rename image: $e')));
      }
    }
  }

  // Delete selected image
  Future<void> _deleteSelectedImage() async {
    if (_selectedIndexes.isEmpty) return;

    final int selectedIndex = _selectedIndexes.first;
    final Map<String, dynamic> image = _images[selectedIndex];

    final String imagePath = image['path']!;
    final int imageId = int.parse(image['id']!);

    final file = File(imagePath);
    if (await file.exists()) {
      await file.delete();
    }

    await DatabaseHelper.instance.deleteImage(imageId);
    _fetchImages();
  }

  // Toggle selection mode
void _toggleSelectionMode() {
  setState(() {
    _isSelectionMode = !_isSelectionMode;

    // If enabling selection mode and images are available, select the first image
    if (_isSelectionMode && _images.isNotEmpty) {
      _selectedIndexes.clear();// Select the first image
    } else {
      _selectedIndexes.clear();
    }
  });
}

  // Toggle image selection
  void _toggleImageSelection(int index) {
    setState(() {
      if (_selectedIndexes.contains(index)) {
        _selectedIndexes.remove(index);
      } else {
        _selectedIndexes.clear();
        _selectedIndexes.add(index);
      }
    });
  }

Future<void> _detectAndSaveAnnotatedImage() async {
  if (_selectedIndexes.isEmpty) return;

  setState(() {
      _isLoading = true; 
    });

final int selectedIndex = _selectedIndexes.first;
final String selectedImagePath = _images[selectedIndex]['path']!;

final Uri apiUrl = Uri.parse('http://192.168.97.46:5000/detect');
final request = http.MultipartRequest('POST', apiUrl);
request.files.add(await http.MultipartFile.fromPath('file', selectedImagePath));

String formattedPredictedClasses = '';
String formattedClassCounts = '';

final response = await request.send();
if (response.statusCode == 200) {
  final responseData = await response.stream.bytesToString();
  final jsonResponse = jsonDecode(responseData);
  logger.i('API Response: $jsonResponse');

  final predictedClasses = jsonResponse['predicted_classes'];
  final classCounts = jsonResponse['class_counts']; 
  logger.i('Class Counts: $classCounts');

  if (predictedClasses is List) {
    formattedPredictedClasses = predictedClasses.isNotEmpty
        ? predictedClasses.join(', ')
        : 'No classes detected';
  } else {
    formattedPredictedClasses = 'No classes detected';
  }

  if (classCounts is Map) {
    formattedClassCounts = classCounts.entries
        .map((entry) => '${entry.key}: ${entry.value}')
        .join('\n');
  }
  logger.i('Class Counts (formatted): $formattedClassCounts');

  final seedlingCount = classCounts['For-Seedling'] ?? 0;
  final immatureCount = classCounts['Immature'] ?? 0;
  final cutCount = classCounts['Cut'] ?? 0;
  final deformedCount = classCounts['Deformed'] ?? 0;
  final rodentdamagedCount = classCounts['Rodent Damaged'] ?? 0;
  logger.i('Seedling count: $seedlingCount');
  logger.i('Immature count: $immatureCount');
  logger.i('Cut count: $cutCount');
  logger.i('Deformed count: $deformedCount');
  logger.i('Rodent Damaged count: $rodentdamagedCount');

  final annotatedImageBase64 = jsonResponse['annotated_image'];
  final decodedImage = base64Decode(annotatedImageBase64);

  // Save and display the annotated image
  final appDir = await getApplicationDocumentsDirectory();
  final annotatedImagePath =
      '${appDir.path}/${DateTime.now().toIso8601String()}_annotated.png';
  final annotatedImageFile = File(annotatedImagePath);
  await annotatedImageFile.writeAsBytes(decodedImage);

  // Save the image and its detections in the database
  Map<String, Map<String, dynamic>> formattedClassCountsMap = {};
  if (classCounts is Map) {
    classCounts.forEach((classId, count) {
      formattedClassCountsMap[classId] = {
        'class_name': classId, // Assuming class_id is also the class_name
        'count': count,
      };
    });
  }

  await DatabaseHelper.instance.saveImageWithDetections(
    imagePath: annotatedImagePath,
    albumId: widget.albumId, // Current album ID
    classCounts: formattedClassCountsMap,
  );

  logger.i('Annotated image and detections saved to database.');
} else {
  logger.e('Error: Failed to get a valid response from the API. Status code: ${response.statusCode}');
}

_fetchImages();

// Hide the loading indicator
if (!mounted) return;
setState(() {
  _isLoading = false;
});

// Show predictions in a dialog
showDialog(
  context: context,
  builder: (_) => AlertDialog(
    title: Text('Prediction', style: GoogleFonts.poppins()),
    content: Text(
      'Predicted classes: $formattedPredictedClasses\n'
      'Class counts:\n$formattedClassCounts',
      style: GoogleFonts.poppins(),
    ),
    actions: [
      TextButton(
        child: Text(
          'OK',
          style: GoogleFonts.poppins(color: const Color.fromRGBO(0, 196, 159, 1)),
        ),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
    ],
  ),
);
}


 @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.albumName} Images', style: GoogleFonts.poppins()),
        actions: [
          IconButton(
            icon: Icon(
              _isSelectionMode ? Icons.check_box : Icons.check_box_outline_blank,
              color: _isSelectionMode
                  ? const Color.fromRGBO(0, 196, 159, 1)
                  : Colors.grey,
            ),
            onPressed: () {
              setState(() {
                _toggleSelectionMode();
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_photo_alternate),
            onPressed: _pickImage,
          ),
          if (_selectedIndexes.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteSelectedImage,
            ),
          if (_selectedIndexes.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _renameSelectedImage,
            ),
        ],
      ),
       body: Container(
      decoration: const BoxDecoration(
        color: Colors.white, // Set background color to white
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _images.isNotEmpty
                ? GridView.builder(
                    padding: const EdgeInsets.all(8.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8.0,
                      mainAxisSpacing: 8.0,
                    ),
                    itemCount: _images.length,
                    itemBuilder: (context, index) {
                      final image = _images[index];
                      final isSelected = _selectedIndexes.contains(index);

                      return GestureDetector(
                        onTap: () {
                          if (_isSelectionMode) {
                            _toggleImageSelection(index);
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FullScreenImage(
                                  imagePath: image['path']!,
                                ),
                              ),
                            );
                          }
                        },
                        onLongPress: _toggleSelectionMode,
                        child: Stack(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: double.infinity,
                              child: Image.file(
                                File(image['path']!),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.broken_image, size: 50),
                              ),
                            ),
                            if (isSelected)
                              const Positioned(
                                top: 8,
                                right: 8,
                                child: Icon(Icons.check_circle,
                                    color: Color.fromRGBO(0, 196, 159, 1),
                                    size: 20),
                              )
                          ],
                        ),
                      );
                    },
                  )
                : Center(
                    child: Text('No images found', style: GoogleFonts.poppins()),
                  ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _detectAndSaveAnnotatedImage,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromRGBO(0, 196, 159, 1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),  // Smaller border radius
              ),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 13),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.search, // Magnifying glass icon
                  color: Colors.white,
                  size: 20, // You can adjust the size if needed
                ),
                const SizedBox(width: 8), // Spacing between icon and text
                Text(
                  'Perform Detection',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold, // Make the text bold
                    color: const Color.fromARGB(255, 255, 255, 255),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class FullScreenImage extends StatelessWidget {
  final String imagePath;

  const FullScreenImage({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    final file = File(imagePath);
    final fileName = path.basename(imagePath);
    final fileSize = file.lengthSync();
    final lastModified = file.lastModifiedSync();

    return Scaffold(
      appBar: AppBar(),
      body: Stack(
        children: [
          Center(
            child: Image.file(
              file,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 100),
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.info, color: Color.fromRGBO(26, 35, 126, 1), size: 30),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) {
                        return Container(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("File Name: $fileName", style: GoogleFonts.poppins()),
                              Text("Size: ${(fileSize / 1024).toStringAsFixed(2)} KB", style: GoogleFonts.poppins()),
                              Text("Time: ${DateFormat('yyyy-MM-dd HH:mm').format(lastModified)}", style: GoogleFonts.poppins()),
                              Text("Path: $imagePath", style: GoogleFonts.poppins()),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}