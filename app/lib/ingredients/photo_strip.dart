import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/widgets.dart';
import 'ingredients_view_model.dart';

/// The photos of the list, the button for another one and what happened to the
/// last.
class PhotoStrip extends StatelessWidget {
  const PhotoStrip({super.key, required this.model, required this.onAdd});

  final IngredientsViewModel model;
  final VoidCallback onAdd;

  static const _size = 56.0;

  @override
  Widget build(BuildContext context) {
    final last = model.photos.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final index in Iterable<int>.generate(model.photos.length))
              _photo(
                context,
                index,
                index == last ? model.lastPhoto : PhotoStatus.read,
              ),
            if (model.status == LoadStatus.ready && !model.isFull)
              OutlinedButton.icon(
                onPressed: model.canAddPhoto ? onAdd : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colors.ink,
                  side: BorderSide(color: context.colors.muted, width: 1.5),
                  minimumSize: const Size(0, _size),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: context.text.labelLarge,
                ),
                icon: const Icon(Icons.add_a_photo_outlined, size: 22),
                label: const Text('Outra foto'),
              ),
          ],
        ),
        if (_message case final message?)
          BringIntoView(
            key: ValueKey(message),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Semantics(
                  container: true,
                  liveRegion: true, // screen readers announce it
                  child: Text(
                    message,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.ink,
                    ),
                  ),
                ),
                // Not next to a camera error, which it would not retry.
                if (model.lastPhoto == PhotoStatus.failed &&
                    model.pickError == null)
                  TextButton(
                    onPressed: model.retryLastPhoto,
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.navActive,
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('Tentar outra vez'),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  String? get _message {
    if (model.status != LoadStatus.ready) return null;
    if (model.pickError case final error?) return error;
    const full =
        'Já tens ${IngredientsViewModel.maxPhotos} fotos. '
        'O que faltar, adiciona à mão.';
    return switch (model.lastPhoto) {
      PhotoStatus.reading => 'A procurar ingredientes na nova foto',
      PhotoStatus.failed =>
        'Não foi possível ler a foto. A tua lista não se perdeu.',
      PhotoStatus.empty =>
        'Não encontrámos ingredientes na última foto.'
            '${model.isFull ? ' $full' : ''}',
      PhotoStatus.read when model.isFull => full,
      PhotoStatus.read when model.recovered && model.photos.length == 1 =>
        'O Android fechou a app. Só recuperámos a última foto.',
      PhotoStatus.read => null,
    };
  }

  Widget _photo(BuildContext context, int index, PhotoStatus status) {
    final colors = context.colors;
    final failed = status == PhotoStatus.failed;
    final label = 'Foto ${index + 1}';
    return Semantics(
      container: true,
      image: true,
      label: failed ? '$label, não foi lida' : label,
      child: Container(
        width: _size,
        height: _size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.line,
          borderRadius: BorderRadius.circular(14),
        ),
        foregroundDecoration: failed
            ? BoxDecoration(
                border: Border.all(color: colors.danger, width: 2),
                borderRadius: BorderRadius.circular(14),
              )
            : null,
        child: switch (status) {
          PhotoStatus.reading => const Center(
            child: SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                color: AppColors.accent,
                strokeWidth: 3,
              ),
            ),
          ),
          PhotoStatus.failed => Icon(
            Icons.error_outline_rounded,
            color: colors.danger,
          ),
          _ => Image.memory(
            model.photos[index],
            fit: BoxFit.cover,
            // Five full photos in memory would be a waste at this size.
            cacheWidth: (_size * MediaQuery.devicePixelRatioOf(context) * 1.5)
                .round(),
            gaplessPlayback: true,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        },
      ),
    );
  }
}
