import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class ProfileService {
  SupabaseClient get _db =>
      SupabaseService.client ??
      (throw StateError('Supabase is not configured.'));
  String get _uid => _db.auth.currentUser!.id;
  Future<Map<String, dynamic>> getProfile() async =>
      await _db.from('profiles').select().eq('id', _uid).single();
  Future<void> updateProfile(Map<String, dynamic> values) async =>
      _db.from('profiles').update(values).eq('id', _uid);
  Future<String> uploadPicture(Uint8List bytes, String extension) async {
    final contentType = switch (extension.toLowerCase()) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => throw ArgumentError(
        'Only JPEG, PNG, and WebP images are supported.',
      ),
    };
    final path = '$_uid/profile.$extension';
    await _db.storage
        .from('profile-pictures')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(upsert: true, contentType: contentType),
        );
    return path;
  }

  Future<String> signedPictureUrl(String path) =>
      _db.storage.from('profile-pictures').createSignedUrl(path, 60 * 60);
}
