import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/adaptive_page.dart';
import '../core/app_theme.dart';
import '../core/widgets.dart';
import 'photo_service.dart';
import 'photo_view_model.dart';

/// Title on top, the photo tips next to the buttons, and a fridge in between
/// when there is room for it.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onPick});

  final ValueChanged<PhotoSource> onPick;

  @override
  Widget build(BuildContext context) {
    const nav = AdaptivePage.navExtent;
    final lead = _Lead(error: context.watch<PhotoViewModel>().error);
    final actions = _Actions(onPick: onPick);
    if (isLandscape(context)) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(right: nav),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: _Fill(
                  key: const PageStorageKey('landscape lead'),
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
                  children: [lead, const _Fridge()],
                ),
              ),
              Expanded(
                flex: 5,
                child: _Fill(
                  key: const PageStorageKey('landscape actions'),
                  padding: const EdgeInsets.fromLTRB(12, 16, 20, 16),
                  children: [actions],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.only(bottom: nav),
            child: _Fill(
              key: const PageStorageKey('portrait'),
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
              children: [lead, const _Fridge(), actions],
            ),
          ),
        ),
      ),
    );
  }
}

/// A column as tall as the space it has, which scrolls when it needs more.
class _Fill extends StatelessWidget {
  const _Fill({super.key, required this.padding, required this.children});

  final EdgeInsets padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(0, constraints.maxHeight - padding.vertical),
        ),
        child: IntrinsicHeight(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ),
  );
}

class _Lead extends StatelessWidget {
  const _Lead({required this.error});

  final String? error;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Cozinha com o que tens',
        style: context.text.headlineMedium,
        // On its side the column is narrow and a larger title breaks its words.
        textScaler: isLandscape(context)
            ? MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.6)
            : null,
      ),
      if (error case final error?) _Error(error),
      const SizedBox(height: 22),
    ],
  );
}

class _Error extends StatefulWidget {
  const _Error(this.text);

  final String text;

  @override
  State<_Error> createState() => _ErrorState();
}

class _ErrorState extends State<_Error> {
  @override
  void initState() {
    super.initState();
    _bringIntoView();
  }

  /// The same error again.
  @override
  void didUpdateWidget(_Error oldWidget) {
    super.didUpdateWidget(oldWidget);
    _bringIntoView();
  }

  /// With large text it can be off screen, and nothing would seem to happen.
  void _bringIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(context);
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Semantics(
      container: true,
      liveRegion: true, // screen readers announce it
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(widget.text, style: context.text.bodyLarge)),
        ],
      ),
    ),
  );
}

/// Takes the height left over, and shows nothing when that is too little.
class _Fridge extends StatelessWidget {
  const _Fridge();

  @override
  Widget build(BuildContext context) => Expanded(
    // A positioned child does not count for the height of the column.
    child: Stack(
      children: [
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = math.min(150.0, constraints.maxHeight - 22);
              if (size < 72) return const SizedBox.shrink();
              return Center(
                child: CircleAvatar(
                  radius: size / 2,
                  backgroundColor: context.colors.surface,
                  child: Icon(
                    Icons.kitchen_outlined,
                    size: size / 2,
                    color: context.colors.navActive,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _Actions extends StatelessWidget {
  const _Actions({required this.onPick});

  final ValueChanged<PhotoSource> onPick;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _Tips(),
      const SizedBox(height: 20),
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
}

class _Tips extends StatelessWidget {
  const _Tips();

  static const _tips = [
    (Icons.lightbulb_outline_rounded, 'Boa luz'),
    (Icons.door_front_door_outlined, 'Porta aberta'),
    (Icons.visibility_outlined, 'Nada tapado'),
  ];

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: 'Para uma boa foto',
    child: isLargeText(context)
        ? AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DividedColumn(
              children: [
                for (final (icon, label) in _tips)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Row(
                      children: [
                        Icon(icon, size: 22, color: context.colors.muted),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(label, style: context.text.bodyLarge),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, (icon, label)) in _tips.indexed) ...[
                  if (index > 0) const SizedBox(width: 10),
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 16,
                      ),
                      child: Column(
                        children: [
                          Icon(icon, size: 26, color: context.colors.muted),
                          const SizedBox(height: 6),
                          Text(
                            label,
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.ink,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
  );
}
