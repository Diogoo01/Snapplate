import 'package:flutter/foundation.dart';

import 'ingredient.dart';
import 'ingredient_repository.dart';

enum LoadStatus { loading, ready, error }

class IngredientsViewModel extends ChangeNotifier {
  IngredientsViewModel(this._repository, this.photo) {
    identify();
  }

  final IngredientRepository _repository;
  final Uint8List photo;

  LoadStatus _status = LoadStatus.loading;
  List<Ingredient> _items = [];
  bool _disposed = false;

  LoadStatus get status => _status;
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

  bool get canContinue =>
      _status == LoadStatus.ready && _items.isNotEmpty && pending.isEmpty;

  Future<void> identify() async {
    _status = LoadStatus.loading;
    notifyListeners();
    try {
      _items = [...await _repository.identify(photo)];
      _status = LoadStatus.ready;
    } on Exception {
      _status = LoadStatus.error;
    }
    if (!_disposed) notifyListeners();
  }

  void confirm(int index) => replace(index, _items[index].confirmed());

  void replace(int index, Ingredient item) {
    _items[index] = item;
    notifyListeners();
  }

  void remove(int index) {
    _items.removeAt(index);
    notifyListeners();
  }

  void add(Ingredient item) {
    _items.add(item);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
