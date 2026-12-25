import 'package:flutter/foundation.dart';

import 'profile.dart';
import 'profile_service.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this._service, this._profile);

  final ProfileService _service;
  Profile _profile;

  Profile get profile => _profile;

  /// False when it could not be saved; the profile then stays as it was.
  Future<bool> update(Profile Function(Profile current) change) async {
    final next = change(_profile);
    try {
      await _service.save(next, previous: _profile);
    } on Exception {
      return false;
    }
    _profile = next;
    notifyListeners();
    return true;
  }
}
