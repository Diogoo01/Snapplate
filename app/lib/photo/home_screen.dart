import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/adaptive_page.dart';
import '../core/app_theme.dart';
import '../core/widgets.dart';
import 'photo_service.dart';
import 'photo_view_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onPick});

  final ValueChanged<PhotoSource> onPick;

  @override
  Widget build(BuildContext context) {
    final error = context.watch<PhotoViewModel>().error;
    final tips = AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Para uma boa foto', style: context.text.titleMedium),
          const SizedBox(height: 4),
          const DividedColumn(
            children: [
              _Tip(Icons.door_front_door_outlined, 'Porta bem aberta'),
              _Tip(Icons.lightbulb_outline_rounded, 'Boa luz'),
              _Tip(Icons.visibility_outlined, 'Nada tapado'),
            ],
          ),
        ],
      ),
    );
    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: () => onPick(PhotoSource.camera),
          child: const Text('Tirar foto'),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => onPick(PhotoSource.gallery),
          child: const Text('Escolher da galeria'),
        ),
      ],
    );
    final landscape = isLandscape(context);
    return AdaptivePage(
      reserveForNav: true,
      lead: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('O que há para comer?', style: context.text.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Fotografa o frigorífico ou a despensa e recebe ideias com o que já tens.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.muted,
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(
                container: true,
                liveRegion: true, // screen readers announce it
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(error, style: context.text.bodyLarge)),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: landscape
          ? tips
          : Column(children: [tips, const SizedBox(height: 22), actions]),
      footer: landscape ? actions : null,
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 13),
    child: Row(
      children: [
        Icon(icon, size: 22),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: context.text.bodyLarge)),
      ],
    ),
  );
}
