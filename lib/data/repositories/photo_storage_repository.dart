import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../../core/utils/id_generator.dart';

/// Обране користувачем фото (байти + тип) до завантаження.
class PickedPhoto {
  const PickedPhoto({
    required this.bytes,
    required this.extension,
    required this.contentType,
  });

  final Uint8List bytes;
  final String extension; // jpg, png, webp
  final String contentType; // image/jpeg ...
}

/// Результат завантаження: публічне посилання та шлях у bucket.
class UploadedPhoto {
  const UploadedPhoto({required this.url, required this.path});

  final String url;
  final String path;
}

class PhotoStorageException implements Exception {
  const PhotoStorageException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Хмарне файлове сховище (Supabase Storage).
abstract class PhotoStorageRepository {
  /// Завантажує фото у `<folder>/<ownerId>/<унікальне ім'я>`.
  Future<UploadedPhoto> upload({
    required String ownerId,
    required String folder, // items | avatars
    required PickedPhoto photo,
  });

  Future<void> delete(String path);
}

class SupabasePhotoStorageRepository implements PhotoStorageRepository {
  SupabasePhotoStorageRepository([SupabaseClient? client])
      : _bucket = (client ?? Supabase.instance.client)
            .storage
            .from(SupabaseConfig.bucket);

  final StorageFileApi _bucket;

  @override
  Future<UploadedPhoto> upload({
    required String ownerId,
    required String folder,
    required PickedPhoto photo,
  }) async {
    final path = '$folder/$ownerId/${IdGenerator.next()}.${photo.extension}';
    try {
      await _bucket.uploadBinary(
        path,
        photo.bytes,
        fileOptions: FileOptions(contentType: photo.contentType, upsert: false),
      );
      return UploadedPhoto(url: _bucket.getPublicUrl(path), path: path);
    } on StorageException catch (e) {
      throw PhotoStorageException('Не вдалося завантажити фото: ${e.message}');
    } catch (_) {
      throw const PhotoStorageException(
          'Не вдалося завантажити фото. Перевірте з\u2019єднання.');
    }
  }

  @override
  Future<void> delete(String path) async {
    try {
      await _bucket.remove([path]);
    } on StorageException catch (e) {
      throw PhotoStorageException('Не вдалося видалити фото: ${e.message}');
    }
  }
}
