import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'camera_screen.dart';
import 'ingredients.dart';

/// Spike S13 (#26): photo -> App Check -> Worker -> ingredients, in Flutter.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    runApp(const SpikeApp(service: SampleIngredientService()));
    return;
  }
  await Firebase.initializeApp();
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
  );
  runApp(const SpikeApp(service: WorkerIngredientService()));
}

class SpikeApp extends StatelessWidget {
  const SpikeApp({super.key, required this.service});

  final IngredientService service;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Snapplate spike S13',
    theme: ThemeData(colorSchemeSeed: Colors.green),
    home: SpikeScreen(service: service),
  );
}

class SpikeScreen extends StatefulWidget {
  const SpikeScreen({super.key, required this.service});

  final IngredientService service;

  @override
  State<SpikeScreen> createState() => _SpikeScreenState();
}

class _SpikeScreenState extends State<SpikeScreen> {
  // Long side and quality from the S6 measurements so far.
  static const _maxSide = 1024.0;
  static const _quality = 85;

  final _picker = ImagePicker();
  Uint8List? _photo;
  List<Ingredient> _ingredients = const [];
  String _status = 'Escolhe ou tira uma foto.';
  bool _busy = false;

  Future<void> _run(ImageSource source, {bool withAppCheck = true}) async {
    final XFile? file;
    try {
      file = await _picker.pickImage(
        source: source,
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: _quality,
      );
    } catch (error) {
      _finish('ERRO na captura: $error');
      return;
    }
    if (file == null) return;
    await _send(file, withAppCheck: withAppCheck);
  }

  /// Spike S6: same flow with the in-app camera, which does not shrink the photo.
  Future<void> _runInAppCamera() async {
    final file = await Navigator.push<XFile>(
      context,
      MaterialPageRoute(builder: (_) => const CameraScreen()),
    );
    if (file != null) await _send(file);
  }

  Future<void> _send(XFile file, {bool withAppCheck = true}) async {
    final photo = await file.readAsBytes();
    final image = await decodeImageFromList(photo);
    debugPrint(
      'S6 photo ${image.width}x${image.height}, ${photo.length ~/ 1024} KB',
    );
    image.dispose();
    if (!mounted) return;
    setState(() {
      _photo = photo;
      _ingredients = const [];
      _busy = true;
      _status = 'A identificar (${photo.length ~/ 1024} KB)…';
    });
    final watch = Stopwatch()..start();
    try {
      final found = await widget.service.identify(
        photo,
        file.mimeType ?? 'image/jpeg',
        withAppCheck: withAppCheck,
      );
      _finish(
        'OK: ${found.length} ingredientes, ${photo.length ~/ 1024} KB, '
        '${watch.elapsedMilliseconds} ms',
        found,
      );
    } catch (error) {
      _finish('ERRO: $error');
    }
  }

  void _finish(String status, [List<Ingredient> found = const []]) {
    debugPrint('S13 $status ${found.map((i) => i.name).join(', ')}');
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = status;
      _ingredients = found;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Snapplate — spike S13')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: _busy ? null : () => _run(ImageSource.gallery),
              child: const Text('Escolher foto'),
            ),
            FilledButton(
              onPressed: _busy ? null : () => _run(ImageSource.camera),
              child: const Text('Tirar foto'),
            ),
            FilledButton.tonal(
              onPressed: _busy ? null : _runInAppCamera,
              child: const Text('Câmara na app'),
            ),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => _run(ImageSource.gallery, withAppCheck: false),
              child: const Text('Sem token'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(_status),
        if (_busy) const LinearProgressIndicator(),
        if (_photo case final photo?)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Image.memory(photo, height: 220),
          ),
        for (final item in _ingredients)
          ListTile(
            title: Text(item.name),
            subtitle: Text('${item.amount} ${item.unit}'),
            trailing: item.confidence < 0.7
                ? const Chip(label: Text('Confirmar'))
                : null,
          ),
      ],
    ),
  );
}
