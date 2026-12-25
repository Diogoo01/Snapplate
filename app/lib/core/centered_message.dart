import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'adaptive_page.dart';
import 'app_theme.dart';

/// Fills a tab with a message in the middle of the space that the floating
/// navigation leaves free.
class CenteredMessage extends StatelessWidget {
  const CenteredMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.action,
    this.onAction,
    this.announce = false,
  });

  /// Usually an [Icon]; a progress indicator while loading.
  final Widget icon;
  final String title;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  /// Screen readers say it as soon as it appears.
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final landscape = isLandscape(context);
    const nav = AdaptivePage.navExtent;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          right: landscape ? nav : 0,
          bottom: landscape ? 0 : nav,
        ),
        child: LayoutBuilder(
          // Centred when it fits; scrolls when the text is large.
          builder: (context, constraints) => SingleChildScrollView(
            key: PageStorageKey(title), // each message starts at the top
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(0, constraints.maxHeight - 32),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: landscape ? 36 : 44,
                        backgroundColor: context.colors.surface,
                        child: IconTheme.merge(
                          data: IconThemeData(
                            size: landscape ? 34 : 40,
                            color: context.colors.muted,
                          ),
                          child: icon,
                        ),
                      ),
                      SizedBox(height: landscape ? 14 : 20),
                      Semantics(
                        container: true,
                        liveRegion: announce,
                        child: Column(
                          children: [
                            Text(
                              title,
                              style: context.text.headlineMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              text,
                              style: context.text.bodyLarge?.copyWith(
                                color: context.colors.muted,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      if (action case final action?) ...[
                        const SizedBox(height: 22),
                        FilledButton(
                          onPressed: onAction,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(160, 56),
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                          ),
                          child: Text(action, textAlign: TextAlign.center),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
