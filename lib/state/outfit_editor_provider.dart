import '../data/models/outfit.dart';
import '../data/repositories/outfits_repository.dart';
import 'editor_status.dart';
import 'safe_notifier.dart';

/// Менеджер стану створення та редагування комплекту (ЛР7, п. 7).
class OutfitEditorProvider extends SafeNotifier {
  OutfitEditorProvider(this._repo);

  final OutfitsRepository _repo;

  EditorStatus _status = EditorStatus.idle;
  String? _errorMessage;

  EditorStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isBusy => _status == EditorStatus.saving;

  /// [existing] == null — створення, інакше — редагування.
  /// Повертає збережений комплект або null при помилці.
  Future<Outfit?> save({
    Outfit? existing,
    required String ownerId,
    required String name,
    required List<String> itemIds,
  }) async {
    if (isBusy) return null;
    _status = EditorStatus.saving;
    _errorMessage = null;
    notifyListeners();
    try {
      final Outfit outfit;
      if (existing == null) {
        outfit = Outfit(
          id: _repo.newId(),
          name: name,
          itemIds: itemIds,
          ownerId: ownerId,
          createdAt: DateTime.now(),
        );
        await _repo.addOutfit(outfit);
      } else {
        outfit = existing.copyWith(name: name, itemIds: itemIds);
        await _repo.updateOutfit(outfit);
      }
      _status = EditorStatus.success;
      notifyListeners();
      return outfit;
    } catch (_) {
      _status = EditorStatus.error;
      _errorMessage = 'Не вдалося зберегти комплект. Спробуйте ще раз.';
      notifyListeners();
      return null;
    }
  }
}
