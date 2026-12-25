import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/adaptive_page.dart';
import '../core/app_theme.dart';
import '../core/widgets.dart';
import 'avatar.dart';
import 'personal_data_screen.dart';
import 'profile_view_model.dart';
import 'restrictions_screen.dart';
import 'save_button.dart';
import 'theme_sheet.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.version});

  final String version;

  void _open(BuildContext context, Widget screen) =>
      Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));

  Future<void> _chooseTheme(BuildContext context) async {
    final model = context.read<ProfileViewModel>();
    final theme = await showThemeSheet(context, model.profile.theme);
    if (theme == null) return;
    final saved = await model.update((p) => p.copyWith(theme: theme));
    if (!saved && context.mounted) {
      showMessage(context, saveFailed, aboveNav: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>().profile;
    final chosen = profile.restrictions.length;
    final landscape = isLandscape(context);
    // Shortcut: only a message; revisit when the app has accounts.
    final signOut = OutlinedButton.icon(
      onPressed: () =>
          showMessage(context, 'Disponível em breve', aboveNav: true),
      style: OutlinedButton.styleFrom(
        foregroundColor: context.colors.danger,
        side: BorderSide(color: context.colors.danger, width: 1.5),
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: context.text.labelLarge,
      ),
      icon: const Icon(Icons.logout_rounded),
      label: const Text('Terminar sessão'),
    );
    return AdaptivePage(
      reserveForNav: true,
      footer: landscape ? signOut : null, // the right column is full
      lead: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Perfil', style: context.text.headlineMedium),
          const SizedBox(height: 16),
          MergeSemantics(
            child: Semantics(
              button: true,
              child: AppCard(
                onTap: () => _open(context, const PersonalDataScreen()),
                child: Row(
                  children: [
                    Avatar(name: profile.name, size: 52),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name.isEmpty
                                ? 'Adiciona o teu nome'
                                : profile.name,
                            style: context.text.labelLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Editar dados pessoais',
                            style: context.text.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const _Chevron(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: DividedColumn(
              indent: 16,
              children: [
                _Row(
                  icon: Icons.restaurant_rounded,
                  label: 'Restrições',
                  value: chosen == 0 ? 'Nenhuma' : '$chosen',
                  onTap: () => _open(context, const RestrictionsScreen()),
                ),
                // Not a choice until the app is translated.
                const _Row(
                  icon: Icons.language_rounded,
                  label: 'Idioma',
                  value: 'Português',
                ),
                _Row(
                  icon: Icons.contrast_rounded,
                  label: 'Tema',
                  value: themeLabels[profile.theme]!,
                  onTap: () => _chooseTheme(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: EdgeInsets.zero,
            child: _Row(
              icon: Icons.info_outline_rounded,
              label: 'Sobre',
              value: version.isEmpty ? '' : 'Versão $version',
            ),
          ),
          if (!landscape) ...[const SizedBox(height: 16), signOut],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 22),
              const SizedBox(width: 12),
              Expanded(
                // The value moves to a second line when the text is large.
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    Text(label, style: context.text.bodyLarge),
                    Text(value, style: context.text.bodyMedium),
                  ],
                ),
              ),
              if (onTap != null) const _Chevron(),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4),
    child: Icon(
      Icons.chevron_right_rounded,
      size: 20,
      color: context.colors.muted,
    ),
  );
}
