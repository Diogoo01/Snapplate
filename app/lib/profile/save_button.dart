import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/widgets.dart';
import 'profile.dart';
import 'profile_view_model.dart';

const saveFailed = 'Não foi possível guardar. Tenta outra vez.';

/// Saves [change] and closes the page, or says that it failed.
class SaveButton extends StatefulWidget {
  const SaveButton({super.key, required this.change});

  final Profile Function(Profile current) change;

  @override
  State<SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<SaveButton> {
  bool _saving = false; // a second tap would also close the page below

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    final saved = await context.read<ProfileViewModel>().update(widget.change);
    if (!mounted) return;
    if (saved) {
      // Going back while saving already closed this page.
      if (ModalRoute.of(context)!.isCurrent) Navigator.pop(context);
    } else {
      _saving = false;
      showMessage(context, saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) =>
      FilledButton(onPressed: _save, child: const Text('Guardar'));
}
