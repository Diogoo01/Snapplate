import 'package:material_ui/material_ui.dart';

import '../core/adaptive_page.dart';
import '../core/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => AdaptivePage(
    reserveForNav: true,
    lead: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Perfil', style: context.text.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Em breve: os teus dados, preferências e idioma.',
          style: context.text.bodyMedium,
        ),
      ],
    ),
    body: const SizedBox.shrink(),
  );
}
