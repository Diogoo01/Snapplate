import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

/// Spike S6 (#9): in-app camera with the `camera` plugin (CameraX on Android).
/// Pops with the photo taken, or null if the user goes back.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open();
  }

  // The plugin leaves the lifecycle to the app: release the camera in background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      final controller = _controller;
      if (controller == null) return;
      setState(() => _controller = null);
      controller.dispose();
    } else if (state == AppLifecycleState.resumed && _controller == null) {
      _open();
    }
  }

  Future<void> _open() async {
    final watch = Stopwatch()..start();
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        back,
        ResolutionPreset.veryHigh,
        enableAudio: false,
      );
      await controller.initialize();
      debugPrint('S6 camera ready in ${watch.elapsedMilliseconds} ms');
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _error = null;
      });
    } on CameraException catch (error) {
      await controller?.dispose();
      debugPrint('S6 camera error ${error.code}');
      if (mounted) {
        setState(() => _error = '${error.code}: ${error.description}');
      }
    }
  }

  Future<void> _take() async {
    setState(() => _busy = true);
    final watch = Stopwatch()..start();
    try {
      final file = await _controller!.takePicture();
      debugPrint('S6 camera took photo in ${watch.elapsedMilliseconds} ms');
      if (mounted) Navigator.pop(context, file);
    } on CameraException catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = '${error.code}: ${error.description}';
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(title: const Text('Câmara na app')),
      body: Center(
        child: _error != null
            ? Text(_error!)
            : controller == null
            ? const CircularProgressIndicator()
            : CameraPreview(controller),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: controller == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _busy ? null : _take,
              label: const Text('Fotografar'),
            ),
    );
  }
}
