import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// White card (dark grey in the dark theme) that groups related rows.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Rows separated by a thin line.
class DividedColumn extends StatelessWidget {
  const DividedColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, child) in children.indexed) ...[
        if (index > 0)
          Divider(height: 1, thickness: 1, color: context.colors.line),
        child,
      ],
    ],
  );
}

/// Until the app talks to the backend, results do not depend on the photo.
class SampleDataNote extends StatelessWidget {
  const SampleDataNote({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(
      'Dados de exemplo: a foto ainda não é analisada.',
      style: context.text.bodyMedium,
    ),
  );
}

/// Shown while loading, and when something fails, with a way to try again.
class LoadStateView extends StatelessWidget {
  const LoadStateView.loading(this.message, {super.key}) : onRetry = null;
  const LoadStateView.error(
    this.message, {
    super.key,
    required VoidCallback this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        if (onRetry == null)
          const CircularProgressIndicator(color: AppColors.accent)
        else
          const Icon(Icons.error_outline_rounded),
        const SizedBox(height: 16),
        Semantics(
          container: true,
          liveRegion: onRetry != null, // screen readers announce errors
          child: Text(
            message,
            style: context.text.bodyLarge,
            textAlign: .center,
          ),
        ),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('Tentar outra vez')),
      ],
    ),
  );
}
