import '../core/widgets/clothing_silhouette.dart';
import '../data/models/category.dart';
import '../data/models/item.dart';
import '../data/repositories/items_repository.dart';
import '../data/repositories/photo_storage_repository.dart';
import 'editor_status.dart';
import 'safe_notifier.dart';

/// Менеджер стану створення та редагування речі (ЛР7, п. 7).
/// Послідовність: завантаження фото (uploading) → запис у Firestore (saving)
/// → success / error. Якщо запис не вдався, щойно завантажене фото видаляється.
class ItemEditorProvider extends SafeNotifier {
  ItemEditorProvider(this._items, this._photos);

  final ItemsRepository _items;
  final PhotoStorageRepository _photos;

  EditorStatus _status = EditorStatus.idle;
  String? _errorMessage;
  Item? _saved;

  EditorStatus get status => _status;
  String? get errorMessage => _errorMessage;
  Item? get saved => _saved;
  bool get isBusy =>
      _status == EditorStatus.uploading || _status == EditorStatus.saving;

  void _set(EditorStatus status, [String? error]) {
    _status = status;
    _errorMessage = error;
    notifyListeners();
  }

  /// [existing] == null — створення, інакше — редагування.
  /// Повертає true, якщо річ збережено.
  Future<bool> save({
    Item? existing,
    required String ownerId,
    required String name,
    required Category category,
    required String color,
    required List<String> seasons,
    required String notes,
    PickedPhoto? newPhoto,
    bool removePhoto = false,
  }) async {
    if (isBusy) return false;
    UploadedPhoto? uploaded;
    try {
      if (newPhoto != null) {
        _set(EditorStatus.uploading);
        uploaded = await _photos.upload(
            ownerId: ownerId, folder: 'items', photo: newPhoto);
      }
      _set(EditorStatus.saving);

      final ClothingType silhouette = category.silhouetteFor(existing?.silhouette);
      final Item item;
      if (existing == null) {
        item = Item(
          id: _items.newId(),
          name: name,
          categoryId: category.id,
          color: color,
          seasons: seasons,
          notes: notes,
          ownerId: ownerId,
          createdAt: DateTime.now(),
          silhouette: silhouette,
          photoUrl: uploaded?.url,
          photoPath: uploaded?.path,
        );
        await _items.addItem(item);
      } else {
        item = existing.copyWith(
          name: name,
          categoryId: category.id,
          color: color,
          seasons: seasons,
          notes: notes,
          silhouette: silhouette,
          photoUrl: uploaded?.url,
          photoPath: uploaded?.path,
          clearPhoto: removePhoto && uploaded == null,
        );
        await _items.updateItem(item);
      }

      // Старий файл більше не потрібен (замінено або прибрано).
      final oldPath = existing?.photoPath;
      if (oldPath != null && (uploaded != null || removePhoto)) {
        try {
          await _photos.delete(oldPath);
        } catch (_) {}
      }

      _saved = item;
      _set(EditorStatus.success);
      return true;
    } on PhotoStorageException catch (e) {
      _set(EditorStatus.error, e.message);
      return false;
    } catch (_) {
      if (uploaded != null) {
        try {
          await _photos.delete(uploaded.path); // не лишаємо «осиротілий» файл
        } catch (_) {}
      }
      _set(EditorStatus.error, 'Не вдалося зберегти річ. Спробуйте ще раз.');
      return false;
    }
  }
}
