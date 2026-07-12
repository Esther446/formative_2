import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  /// Upload a startup logo and return the download URL
  Future<String> uploadStartupLogo(File file, String startupId) async {
    final ext = file.path.split('.').last;
    final ref = _storage.ref('startups/$startupId/logo.$ext');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  /// Upload a user profile photo and return the download URL
  Future<String> uploadProfilePhoto(File file, String userId) async {
    final ext = file.path.split('.').last;
    final ref = _storage.ref('users/$userId/avatar.$ext');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  /// Upload a student resume/CV and return the download URL
  Future<String> uploadResume(File file, String userId) async {
    final id = _uuid.v4();
    final ext = file.path.split('.').last;
    final ref = _storage.ref('resumes/$userId/$id.$ext');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  /// Delete a file by its download URL
  Future<void> deleteByUrl(String url) async {
    final ref = _storage.refFromURL(url);
    await ref.delete();
  }
}
