import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/adaptive_page.dart';
import '../core/app_theme.dart';
import '../core/widgets.dart';
import 'profile.dart';
import 'profile_view_model.dart';
import 'save_button.dart';

class RestrictionsScreen extends StatefulWidget {
  const RestrictionsScreen({super.key});

  @override
  State<RestrictionsScreen> createState() => _RestrictionsScreenState();
}

class _RestrictionsScreenState extends State<RestrictionsScreen> {
  late Set<Restriction> _chosen = context
      .read<ProfileViewModel>()
      .profile
      .restrictions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MessagePage(
      child: AdaptivePage(
        onBack: () => Navigator.pop(context),
        lead: Text('Restrições', style: context.text.headlineMedium),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 4,
              children: [
                for (final item in Restriction.values)
                  FilterChip(
                    label: Text(item.label),
                    selected: _chosen.contains(item),
                    onSelected: (_) => setState(
                      () => _chosen = toggleRestriction(_chosen, item),
                    ),
                    showCheckmark: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    backgroundColor: colors.background,
                    selectedColor: colors.ink,
                    labelStyle: context.text.bodyLarge?.copyWith(
                      height: 1.25,
                      color: _chosen.contains(item)
                          ? colors.background
                          : colors.ink,
                    ),
                    side: BorderSide(
                      width: 1.5,
                      color: _chosen.contains(item) ? colors.ink : colors.line,
                    ),
                    shape: const StadiumBorder(),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'As sugestões podem conter erros. Em caso de alergia, confirma '
              'sempre os ingredientes.',
              style: context.text.bodyMedium,
            ),
            const SizedBox(height: 24),
            SaveButton(
              change: (profile) => profile.copyWith(restrictions: _chosen),
            ),
          ],
        ),
      ),
    );
  }
}
