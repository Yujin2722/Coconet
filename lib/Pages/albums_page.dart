import 'package:flutter/material.dart';
import 'package:coconet_w/Services/database_helper.dart';
import 'images_page.dart';
import 'dart:io'; 
import 'package:google_fonts/google_fonts.dart';

class AlbumsPage extends StatefulWidget {
  const AlbumsPage({super.key});

  @override
  AlbumsPageState createState() => AlbumsPageState();
}

class AlbumsPageState extends State<AlbumsPage> {
  List<Map<String, dynamic>> _albums = [];
  int? _selectedAlbumId; // Track selected album ID (only one at a time)

  @override
  void initState() {
    super.initState();
    _fetchAlbums();
  }

  // Fetch albums from the database
  Future<void> _fetchAlbums() async {
    final albums = await DatabaseHelper.instance.fetchAlbums();
    setState(() {
      _albums = albums.map((album) {
        return {
          'id': album['id'],
          'name': album['name'],
        };
      }).toList();
    });
  }

  // Create a new album
  Future<void> createAlbum() async {
    final albumNameController = TextEditingController();
    final albumName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Create Album',style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: albumNameController,
            decoration: const InputDecoration(hintText: 'Enter album name'),
          ),
          actions: [
            TextButton(
              child: Text('Cancel', style: GoogleFonts.poppins(color: const Color.fromRGBO(0, 196, 159, 1))),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Create',style: GoogleFonts.poppins(color: const Color.fromRGBO(0, 196, 159, 1))),
              onPressed: () => Navigator.of(context).pop(albumNameController.text),
            ),
          ],
        );
      },
    );

    if (albumName != null && albumName.isNotEmpty) {
      await DatabaseHelper.instance.insertAlbum({'name': albumName});
      _fetchAlbums();
    }
  }

  // Delete selected album
  Future<void> _deleteSelectedAlbum() async {
    final confirmDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Delete Album', style: GoogleFonts.poppins()),
          content: Text('Are you sure you want to delete the selected album?', style: GoogleFonts.poppins()),
          actions: [
            TextButton(
              child: Text('Cancel', style: GoogleFonts.poppins(color: const Color.fromRGBO(0, 196, 159, 1))),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: Text('Delete', style: GoogleFonts.poppins(color: const Color.fromRGBO(0, 196, 159, 1))),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmDelete == true && _selectedAlbumId != null) {
      await DatabaseHelper.instance.deleteAlbum(_selectedAlbumId!);
      setState(() {
        _selectedAlbumId = null;
      });
      _fetchAlbums();
    }
  }

  // Rename selected album
  Future<void> _renameAlbum(int albumId, String currentName) async {
    final albumNameController = TextEditingController(text: currentName);
    final albumName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Rename Album', style: GoogleFonts.poppins()),
          content: TextField(
            controller: albumNameController,
            decoration: const InputDecoration(hintText: 'Enter new album name'),
          ),
          actions: [
            TextButton(
              child: Text('Cancel', style: GoogleFonts.poppins(color: const Color.fromRGBO(0, 196, 159, 1))),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Rename', style: GoogleFonts.poppins(color: const Color.fromRGBO(0, 196, 159, 1))),
              onPressed: () => Navigator.of(context).pop(albumNameController.text),
            ),
          ],
        );
      },
    );

    if (albumName != null && albumName.isNotEmpty) {
      await DatabaseHelper.instance.renameAlbum(albumId, albumName);
      _fetchAlbums();
    }
  }

  // Toggle selection of an album (only one at a time)
  void _toggleSelection(int albumId) {
    setState(() {
      if (_selectedAlbumId == albumId) {
        _selectedAlbumId = null; // Deselect the album if it's already selected
      } else {
        _selectedAlbumId = albumId; // Select the album
      }
    });
  }

  // Navigate to ImagesPage when an album is tapped
  void navigateToImagesPage(int albumId, String albumName) {
    if (_selectedAlbumId == null) { // Navigate only if no album is selected
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImagesPage(albumId: albumId, albumName: albumName),
        ),
      );
    }
  }

  // Fetch the first image for the given album ID
  Future<String?> _fetchFirstImage(int albumId) async {
    final images = await DatabaseHelper.instance.fetchImages(albumId: albumId);
    if (images.isNotEmpty) {
      return images[0]['path']; // Return the path of the first image
    }
    return null; // No image available
  }

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Albums',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          _selectedAlbumId != null
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                               color: _selectedAlbumId != null ? const Color.fromRGBO(0, 196, 159, 1) : Colors.grey, // Add color here
                        ),
                        onPressed: () {
                          setState(() {
                            _selectedAlbumId = _selectedAlbumId == null
                                ? _albums.first['id']
                                : null;
                          });
                        },
                      ),
                      if (_selectedAlbumId != null) ...[
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            final albumName = _albums.firstWhere(
                              (album) => album['id'] == _selectedAlbumId)['name'];
                            _renameAlbum(_selectedAlbumId!, albumName);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: _deleteSelectedAlbum,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (_albums.isNotEmpty)
              GridView.builder(
  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 3,
    childAspectRatio: 0.8,
    crossAxisSpacing: 1,
    mainAxisSpacing: 1,
  ),
  itemCount: _albums.length,
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  itemBuilder: (context, index) {
    final album = _albums[index];
    final isSelected = _selectedAlbumId == album['id'];

    return FutureBuilder<String?>(
      future: _fetchFirstImage(album['id']),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: isSelected ? Colors.blue[100] : Colors.grey[300],
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        return GestureDetector(
          onTap: () {
            if (_selectedAlbumId != null) {
              _toggleSelection(album['id']);
            } else {
              navigateToImagesPage(album['id'], album['name']);
            }
          },
          onLongPress: () => _toggleSelection(album['id']),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Stack(
              children: [
                // Album image
                Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(
                              image: snapshot.hasData
                                  ? FileImage(File(snapshot.data!))
                                  : const AssetImage('assets/placeholder.jpg'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        album['name'],
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ],
                  ),
                  // Checkmark icon
                  if (isSelected)
                    const Positioned(
                      top: 8,
                      right: 8,
                      child: Icon(
                          Icons.check_circle,
                          color: Color.fromRGBO(0, 196, 159, 1),
                          size: 20,
                        ),
                      ),
                ],
              ),
            ),
          );
        },
      );
    },
  )
            else
              Center(child: Text('No albums available.', style: GoogleFonts.poppins(color: const Color.fromRGBO(0, 196, 159, 1)))),
          ],
        ),
      ),
      
      // The 'Create Album' button at the bottom of the page
      floatingActionButton: FloatingActionButton.extended(
        onPressed: createAlbum,
        label: Text(
        'Create Album',
        style: GoogleFonts.poppins(color: const Color.fromARGB(255, 255, 255, 255)),
      ),
      icon: const Icon(
      Icons.add,
        color: Colors.white, // Set the icon color to white
      ),
        backgroundColor: const Color.fromRGBO(0, 196, 159, 1),
      ),
    );
  }
}
