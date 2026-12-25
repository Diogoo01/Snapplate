import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/adaptive_page.dart';
import '../core/app_theme.dart';
import '../core/widgets.dart';
import 'avatar.dart';
import 'profile_view_model.dart';
import 'save_button.dart';

class PersonalDataScreen extends StatefulWidget {
  const PersonalDataScreen({super.key});

  @override
  State<PersonalDataScreen> createState() => _PersonalDataScreenState();
}

class _PersonalDataScreenState extends State<PersonalDataScreen> {
  late final _name = TextEditingController(
    text: context.read<ProfileViewModel>().profile.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MessagePage(
    child: AdaptivePage(
      onBack: () => Navigator.pop(context),
      lead: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Dados pessoais', style: context.text.headlineMedium),
          const SizedBox(height: 24),
          Center(
            child: ValueListenableBuilder(
              valueListenable: _name,
              builder: (_, value, _) =>
                  Avatar(name: value.text.trim(), size: 88),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.givenName],
            inputFormatters: [LengthLimitingTextInputFormatter(40)],
            decoration: const InputDecoration(labelText: 'Nome'),
          ),
          const SizedBox(height: 8),
          Text(
            'Fica guardado só neste telemóvel.',
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: 24),
          SaveButton(
            change: (profile) => profile.copyWith(name: _name.text.trim()),
          ),
        ],
      ),
    ),
  );
}
