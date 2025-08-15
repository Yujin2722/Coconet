import 'dart:ui';
import 'package:sqflite/sqflite.dart';  
import 'package:path/path.dart' as path;
import 'package:logger/logger.dart';
import 'dart:io';

final logger = Logger();

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  final Logger _logger = Logger();

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('app_database.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final dbFilePath = path.join(dbPath, filePath);

    return await openDatabase(
      dbFilePath,
      version: 2,
      onCreate: (db, version) async {
        await _createSchema(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        _logger.i("Upgrading database from version $oldVersion to $newVersion");
        if (oldVersion < 2) {
          await _createSchema(db); 
        }
      },
    );
  }

  Future<void> _createSchema(Database db) async {
    _logger.i("Creating database schema...");
    await db.execute(''' 
      CREATE TABLE IF NOT EXISTS albums (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    await db.execute(''' 
      CREATE TABLE IF NOT EXISTS images (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        path TEXT NOT NULL,
        file_name TEXT,
        file_size INTEGER,
        last_modified TEXT,
        album_id INTEGER NOT NULL,
        FOREIGN KEY (album_id) REFERENCES albums (id) ON DELETE CASCADE
      )
    ''');

    await db.execute(''' 
      CREATE TABLE IF NOT EXISTS image_detections (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        image_id INTEGER NOT NULL,
        class_id TEXT NOT NULL,
        class_name TEXT NOT NULL,
        count INTEGER NOT NULL,
        FOREIGN KEY (image_id) REFERENCES images (id)
      )
    ''');

    // New table for tags
    await db.execute(''' 
      CREATE TABLE IF NOT EXISTS tags (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        image_id INTEGER NOT NULL,
        tag TEXT NOT NULL,
        position_x REAL NOT NULL,  -- X coordinate for the tag
        position_y REAL NOT NULL,  -- Y coordinate for the tag
        FOREIGN KEY (image_id) REFERENCES images (id)
      )
    ''');
  }

  Future<void> saveTagForImage(int imageId, String tag, Offset position) async {
    final db = await database;

    // Log the start of tag save operation
    _logger.i('Saving tag for image with ID $imageId: $tag at position ($position)');

    // Check if a tag already exists for the image
    final existingTags = await db.query(
      'tags',
      where: 'image_id = ?',
      whereArgs: [imageId],
    );

    if (existingTags.isNotEmpty) {
      // Log update operation
      _logger.i('Tag exists, updating the tag for image ID $imageId');
      // If a tag exists, update the existing tag instead of inserting a new one
      await db.update(
        'tags',
        {
          'tag': tag,
          'position_x': position.dx,
          'position_y': position.dy,
        },
        where: 'image_id = ?',
        whereArgs: [imageId],
      );
    } else {
      // Log insert operation
      _logger.i('No tag found, inserting a new tag for image ID $imageId');
      // Insert a new tag if none exists
      await db.insert('tags', {
        'image_id': imageId,
        'tag': tag,
        'position_x': position.dx,
        'position_y': position.dy,
      });
    }

    _logger.i('Tag for image ID $imageId saved successfully');
  }

  Future<List<Map<String, dynamic>>> getTagsForImage(int imageId) async {
    final db = await database;
    _logger.i('Fetching tags for image ID $imageId');

    final tags = await db.query(
      'tags',
      where: 'image_id = ?',
      whereArgs: [imageId],
    );

    if (tags.isEmpty) {
      _logger.w('No tags found for image ID $imageId');
    } else {
      _logger.i('Tags found for image ID $imageId: $tags');
    }

    return tags;
  }

  // Save image with class detections dynamically
  Future<void> saveImageWithDetections({
  required String imagePath,
  required int albumId,
  required Map<String, Map<String, dynamic>> classCounts, // Keyed by class_id
}) async {
  final db = await database;

  // Insert image and retrieve the ID
  final imageId = await db.insert('images', {
    'path': imagePath,
    'file_name': path.basename(imagePath),
    'file_size': File(imagePath).lengthSync(),
    'last_modified': DateTime.now().toIso8601String(),
    'album_id': albumId,
  });

  // Insert each class detection dynamically
  for (var entry in classCounts.entries) {
    final classId = entry.key;
    final data = entry.value;
    await db.insert('image_detections', {
      'image_id': imageId,
      'class_id': classId,
      'class_name': data['class_name'],
      'count': data['count'],
    });
  }

  // Recalculate and update the class counts
  await _updateClassCounts();
}

Future<Map<String, int>> aggregateClassCounts() async {
  final db = await database;

  final result = await db.rawQuery('''
    SELECT class_name, SUM(count) as total_count
    FROM image_detections
    GROUP BY class_name
  ''');

  // Returning the results as a map
  return {
    for (var row in result)
      row['class_name'] as String: row['total_count'] as int,
  };
}

Future<void> _updateClassCounts() async {
  final db = await database;

  // Aggregate counts for all classes
  
  final result = await db.rawQuery('''
    SELECT class_name, SUM(count) as total_count
    FROM image_detections
    GROUP BY class_name
  ''');

  for (var row in result) {
    logger.i('Class: ${row['class_name']} Total Count: ${row['total_count']}');
  }
}


  Future<int?> findAlbumByName(String name) async {
    final db = await database;
    final result = await db.query(
      'albums',
      where: 'name = ?',
      whereArgs: [name],
    );
    return result.isNotEmpty ? result.first['id'] as int : null;
  }

  Future<int> insertAlbum(Map<String, dynamic> album) async {
    final db = await database;
    final existingAlbumId = await findAlbumByName(album['name']);
    if (existingAlbumId != null) {
      throw Exception('Album with name "${album['name']}" already exists.');
    }
    return await db.insert('albums', album);
  }

  Future<List<Map<String, dynamic>>> fetchAlbums() async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT albums.id, albums.name, MIN(images.path) as firstImagePath
      FROM albums
      LEFT JOIN images ON albums.id = images.album_id
      GROUP BY albums.id
    ''');
  }

  Future<void> deleteAlbum(int albumId) async {
  final db = await instance.database;

  // First, delete the related image detections
  await db.delete(
    'image_detections',
    where: 'image_id IN (SELECT id FROM images WHERE album_id = ?)',
    whereArgs: [albumId],
  );

  // Now delete the images related to the album
  await db.delete(
    'images',
    where: 'album_id = ?',
    whereArgs: [albumId],
  );

  // Finally, delete the album itself
  await db.delete(
    'albums',
    where: 'id = ?',
    whereArgs: [albumId],
  );
}

  Future<void> renameAlbum(int albumId, String newName) async {
    final db = await instance.database;
    await db.update(
      'albums',
      {'name': newName},
      where: 'id = ?',
      whereArgs: [albumId],
    );
  }

  Future<void> insertImage(Map<String, dynamic> imageData) async {
    final db = await database;
    await db.insert(
      'images',
      {
        'path': imageData['path'],
        'file_name': imageData['file_name'] ?? path.basename(imageData['path']),
        'file_size': imageData['file_size'] ?? File(imageData['path']).lengthSync(),
        'last_modified': imageData['last_modified'] ?? File(imageData['path']).lastModifiedSync().toIso8601String(),
        'album_id': imageData['album_id'],
      },
    );
  }

  Future<List<Map<String, dynamic>>> fetchImages({int? albumId}) async {
    final db = await database;
    return await db.query(
      'images',
      where: albumId != null ? 'album_id = ?' : null,
      whereArgs: albumId != null ? [albumId] : null,
    );
  }

  Future<void> deleteImage(int imageId) async {
  final db = await instance.database;

  // First, delete the related detections
  await db.delete(
    'image_detections',
    where: 'image_id = ?',
    whereArgs: [imageId],
  );

  // Now delete the image itself
  await db.delete(
    'images',
    where: 'id = ?',
    whereArgs: [imageId],
  );

  // Recalculate and update the class counts after deletion
  await _updateClassCounts();
}

  Future<void> addImageWithMetadata(String imagePath, {int? albumId}) async {
    final file = File(imagePath);
    final fileName = path.basename(imagePath);
    final fileSize = file.lengthSync();
    final lastModified = file.lastModifiedSync().toIso8601String();

    await insertImage({
      'path': imagePath,
      'file_name': fileName,
      'file_size': fileSize,
      'last_modified': lastModified,
      'album_id': albumId,
    });
  }

  Future<void> renameImage(int id, String newFilePath) async {
    final db = await instance.database;
    final file = File(newFilePath);
    final newFileName = path.basename(newFilePath);
    final newFileSize = file.lengthSync();
    final newLastModified = file.lastModifiedSync().toIso8601String();

    await db.update(
      'images',
      {
        'path': newFilePath,
        'file_name': newFileName,
        'file_size': newFileSize,
        'last_modified': newLastModified,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}