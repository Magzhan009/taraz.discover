import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadFile({
    required File file,
    required String folder,
    required String fileName,
  }) async {
    final reference = _storage.ref('$folder/$fileName');
    await reference.putFile(file);
    return reference.getDownloadURL();
  }
}
