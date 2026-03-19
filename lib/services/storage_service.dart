import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadReport({
    required String userId,
    required String reportId,
    required File file,
    required String fileName,
  }) async {
    final ref = _storage.ref('medical_reports/$userId/$reportId/$fileName');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }
}
