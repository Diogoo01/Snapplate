import 'package:material_ui/material_ui.dart';

import 'adaptive_page.dart';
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
  const DividedColumn({super.key, required this.children, this.indent = 0});

  final List<Widget> children;

  /// Free space at both ends of the lines.
  final double indent;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, child) in children.indexed) ...[
        if (index > 0)
          Divider(
            height: 1,
            thickness: 1,
            indent: indent,
            endIndent: indent,
            color: context.colors.line,
          ),
        child,
      ],
    ],
  );
}

/// A short message at the bottom of a [MessagePage]. [aboveNav] keeps it off the floating
/// navigation.
void showMessage(BuildContext context, String text, {bool aboveNav = false}) {
  final landscape = isLandscape(context);
  const nav = AdaptivePage.navExtent;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        margin: EdgeInsets.fromLTRB(
          20,
          0,
          aboveNav && landscape ? nav + 20 : 20,
          aboveNav && !landscape ? nav : 16,
        ),
      ),
    );
}

/// A page whose messages stay on it, instead of following to the next page.
class MessagePage extends StatelessWidget {
  const MessagePage({
    super.key,
    required this.child,
    this.resizeForKeyboard = true,
  });

  final Widget child;
  final bool resizeForKeyboard;

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    child: Scaffold(resizeToAvoidBottomInset: resizeForKeyboard, body: child),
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

/// Scrolls until [child] shows. With large text a message can be off screen,
/// and nothing would seem to happen.
class BringIntoView extends StatefulWidget {
  const BringIntoView({
    super.key,
    required this.child,
    this.onEveryUpdate = false,
  });

  final Widget child;

  /// Otherwise only when it appears.
  final bool onEveryUpdate;

  @override
  State<BringIntoView> createState() => _BringIntoViewState();
}

class _BringIntoViewState extends State<BringIntoView> {
  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void didUpdateWidget(BringIntoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onEveryUpdate) _show();
  }

  void _show() => WidgetsBinding.instance.addPostFrameCallback((_) {
    // The top wins when it is taller than the screen, so it goes last.
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      if (mounted) Scrollable.ensureVisible(context, alignmentPolicy: policy);
    }
  });

  @override
  Widget build(BuildContext context) => widget.child;
}
