import 'package:flutter/foundation.dart';

import 'photo_service.dart';

class PhotoViewModel extends ChangeNotifier {
  PhotoViewModel(this._service);

  final PhotoService _service;

  bool _busy = false;
  String? _error;

  String? get error => _error;

  /// Null when the user cancels, when it fails (see [error]) or while another
  /// photo is still being picked.
  Future<Uint8List?> pick(PhotoSource source) async {
    if (_busy) return null;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      return await _service.pick(source);
    } on Exception {
      _error = source == PhotoSource.camera
          ? 'Não foi possível abrir a câmara. Experimenta escolher uma foto da galeria.'
          : 'Não foi possível abrir a galeria. Tenta outra vez.';
      return null;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<Uint8List?> recoverLost() async {
    try {
      return await _service.recoverLost();
    } on Exception {
      return null;
    }
  }
}
