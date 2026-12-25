import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// True when the phone is on its side (or the window is wide and short).
bool isLandscape(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.width > size.height && size.width >= 560;
}

/// True when side by side texts would break in the middle of a word.
bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 20;

/// One column in portrait: [lead], [body], then [footer] pinned at the bottom.
/// Two columns in landscape: [lead] and [footer] on the left, [body] on the right.
///
/// The scroll keys keep each layout's position when the phone turns and comes
/// back. Pages that share a route need their own [PageStorageKey].
class AdaptivePage extends StatelessWidget {
  const AdaptivePage({
    super.key,
    required this.lead,
    required this.body,
    this.footer,
    this.onBack,
    this.reserveForNav = false,
  });

  final Widget lead;
  final Widget body;
  final Widget? footer;
  final VoidCallback? onBack;

  /// Leaves room for the floating navigation, which draws over the page.
  final bool reserveForNav;

  static const navExtent = 96.0;

  @override
  Widget build(BuildContext context) {
    final back = onBack == null
        ? null
        : Align(
            alignment: AlignmentDirectional.centerStart,
            // Lines the arrow up with the text; the touch area stays 48 px.
            child: Transform.translate(
              offset: const Offset(-12, 0),
              child: IconButton(
                onPressed: onBack,
                tooltip: 'Voltar',
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
          );
    return SafeArea(
      child: isLandscape(context) ? _landscape(back) : _portrait(back),
    );
  }

  Widget _portrait(Widget? back) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              key: const PageStorageKey('portrait'),
              padding: EdgeInsets.fromLTRB(
                20,
                back == null ? 28 : 8,
                20,
                reserveForNav ? navExtent + 16 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?back,
                  if (back != null) const SizedBox(height: 8),
                  lead,
                  const SizedBox(height: 22),
                  body,
                ],
              ),
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: footer,
            ),
        ],
      ),
    ),
  );

  Widget _landscape(Widget? back) => Padding(
    padding: EdgeInsets.only(right: reserveForNav ? navExtent : 0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          // Fills the height so the footer sits at the bottom, but still
          // scrolls when the text is large or the screen is very short.
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              key: const PageStorageKey('landscape lead'),
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(0, constraints.maxHeight - 32),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [?back, lead],
                    ),
                    if (footer != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: footer,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: SingleChildScrollView(
            key: const PageStorageKey('landscape body'),
            padding: const EdgeInsets.fromLTRB(12, 16, 20, 16),
            child: body,
          ),
        ),
      ],
    ),
  );
}
