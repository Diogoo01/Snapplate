import 'package:flutter/foundation.dart';

import 'ingredient.dart';
import 'ingredient_repository.dart';

enum LoadStatus { loading, ready, error }

/// What happened to the last photo added to a list that already exists.
enum PhotoStatus { read, reading, failed, empty }

/// One list that grows with each photo (ADR-026).
class IngredientsViewModel extends ChangeNotifier {
  IngredientsViewModel(
    this._repository,
    Uint8List photo, {
    this.recovered = false,
  }) : _photos = [photo] {
    identify();
  }

  static const maxPhotos = 5;

  final IngredientRepository _repository;

  /// Android closed the app while the camera was open: an earlier list, if
  /// there was one, is gone.
  final bool recovered;

  final List<Uint8List> _photos;
  LoadStatus _status = LoadStatus.loading;
  PhotoStatus _lastPhoto = PhotoStatus.read;
  String? _pickError;
  List<Ingredient> _items = [];
  bool _disposed = false;

  List<Uint8List> get photos => List.unmodifiable(_photos);

  /// Of the first photo. Later ones leave the list on screen: see [lastPhoto].
  LoadStatus get status => _status;
  PhotoStatus get lastPhoto => _lastPhoto;

  /// The camera or the gallery did not open for another photo.
  String? get pickError => _pickError;
  List<Ingredient> get items => List.unmodifiable(_items);

  /// Still to review, each with its position in [items].
  List<(int, Ingredient)> get pending => [
    for (final entry in _items.indexed)
      if (entry.$2.needsConfirmation) entry,
  ];

  /// Nothing left to review, each with its position in [items].
  List<(int, Ingredient)> get settled => [
    for (final entry in _items.indexed)
      if (!entry.$2.needsConfirmation) entry,
  ];

  bool get _reading => _lastPhoto == PhotoStatus.reading;

  /// A photo that failed gives its place to the next one.
  bool get isFull =>
      _photos.length >= maxPhotos && _lastPhoto != PhotoStatus.failed;

  bool get canAddPhoto => _status == LoadStatus.ready && !_reading && !isFull;

  bool get canContinue =>
      _status == LoadStatus.ready &&
      !_reading &&
      _items.isNotEmpty &&
      pending.isEmpty;

  /// Reads the first photo.
  Future<void> identify() async {
    _status = LoadStatus.loading;
    _notify();
    try {
      _items = [...await _repository.identify(_photos.first)];
      _status = LoadStatus.ready;
    } on Exception {
      _status = LoadStatus.error;
    }
    _notify();
  }

  Future<void> addPhoto(Uint8List photo) async {
    if (!canAddPhoto) return;
    if (_lastPhoto == PhotoStatus.failed) _photos.removeLast();
    _photos.add(photo);
    await _readLast();
  }

  Future<void> retryLastPhoto() async {
    if (_lastPhoto == PhotoStatus.failed) await _readLast();
  }

  Future<void> _readLast() async {
    _lastPhoto = PhotoStatus.reading;
    _pickError = null;
    _notify();
    try {
      final found = await _repository.identify(_photos.last);
      _merge(found);
      _lastPhoto = found.isEmpty ? PhotoStatus.empty : PhotoStatus.read;
    } on Exception {
      _lastPhoto = PhotoStatus.failed;
    }
    _notify();
  }

  /// Never moves an item, because the user may be editing one meanwhile.
  void _merge(List<Ingredient> found) {
    final known = _items.length;
    for (final item in found) {
      final index = _items.take(known).toList().indexWhere(item.sameNameAs);
      if (index < 0) {
        _items.add(item);
      } else {
        _items[index] = _items[index].seenAgain();
      }
    }
  }

  void reportPickError(String? error) {
    _pickError = error;
    _notify();
  }

  void confirm(int index) => replace(index, _items[index].confirmed());

  void replace(int index, Ingredient item) {
    _items[index] = item;
    _notify();
  }

  void remove(int index) {
    _items.removeAt(index);
    _notify();
  }

  void add(Ingredient item) {
    _items.add(item);
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
