import 'package:material_ui/material_ui.dart';
import '../../core/storage/local_storage_service.dart';

/// Reactive state manager for Cashora bookmarks backed by [LocalStorageService].
class BookmarkProvider extends ChangeNotifier {
  BookmarkProvider(this._storage) {
    _ids = Set<String>.from(_storage.bookmarks);
  }

  final LocalStorageService _storage;
  late Set<String> _ids;

  Set<String> get ids => Set.unmodifiable(_ids);

  int get count => _ids.length;

  bool isBookmarked(String id) => _ids.contains(id);

  /// Toggles bookmark state for [id] and persists locally.
  Future<void> toggle(String id) async {
    if (_ids.contains(id)) {
      _ids.remove(id);
    } else {
      _ids.add(id);
    }
    await _storage.setBookmarks(_ids.toList());
    notifyListeners();
  }

  /// Removes [id] from bookmarks and persists locally.
  Future<void> remove(String id) async {
    if (!_ids.contains(id)) return;
    _ids.remove(id);
    await _storage.setBookmarks(_ids.toList());
    notifyListeners();
  }
}
