import 'package:image_picker/image_picker.dart';

import '../../data/repositories/photo_storage_repository.dart';
import '../widgets/photo_source_sheet.dart';

/// Відкриває галерею або камеру й повертає фото як [PickedPhoto].
/// null — користувач скасував вибір. Фото стискається (до 1600 px, якість 85).
Future<PickedPhoto?> pickPhoto(PhotoAction action) async {
  final source =
      action == PhotoAction.camera ? ImageSource.camera : ImageSource.gallery;
  final file = await ImagePicker().pickImage(
    source: source,
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 85,
  );
  if (file == null) return null;

  final bytes = await file.readAsBytes();
  final dot = file.name.lastIndexOf('.');
  var ext = dot >= 0 ? file.name.substring(dot + 1).toLowerCase() : 'jpg';
  if (!const ['jpg', 'jpeg', 'png', 'webp'].contains(ext)) ext = 'jpg';
  return PickedPhoto(
    bytes: bytes,
    extension: ext == 'jpeg' ? 'jpg' : ext,
    contentType: 'image/${ext == 'jpg' ? 'jpeg' : ext}',
  );
}
