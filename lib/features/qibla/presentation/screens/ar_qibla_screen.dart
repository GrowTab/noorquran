import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/localization/app_strings.dart';
import '../providers/qibla_providers.dart';

/// Signed smallest angle from [heading] to [target], in degrees (-180 to 180).
/// Positive means the target is to the right.
double signedAngleDelta(double heading, double target) {
  var d = (target - heading) % 360;
  if (d > 180) d -= 360;
  if (d < -180) d += 360;
  return d;
}

/// Camera view that shows where the Kaaba is. The overlay marker slides
/// sideways as you turn; hold the phone upright, facing out.
class ArQiblaScreen extends ConsumerStatefulWidget {
  const ArQiblaScreen({super.key});

  @override
  ConsumerState<ArQiblaScreen> createState() => _ArQiblaScreenState();
}

class _ArQiblaScreenState extends ConsumerState<ArQiblaScreen> {
  CameraController? _camera;
  String? _cameraError;
  bool _aligned = false;

  // Approximate horizontal field of view of a phone camera.
  static const double _fov = 60;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (mounted) setState(() => _cameraError = 'permission');
        return;
      }
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _cameraError = 'none');
        return;
      }
      final back = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cameras.first);
      final controller = CameraController(back, ResolutionPreset.medium, enableAudio: false);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _camera = controller);
    } catch (_) {
      if (mounted) setState(() => _cameraError = 'error');
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  void _onAlignment(bool aligned) {
    if (aligned && !_aligned) HapticFeedback.mediumImpact();
    _aligned = aligned;
  }

  @override
  Widget build(BuildContext context) {
    final direction = ref.watch(qiblaDirectionProvider);
    final heading = ref.watch(compassHeadingProvider);
    final camera = _camera;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(context.tr('AR Qibla')),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (camera != null && camera.value.isInitialized)
            ClipRect(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: camera.value.previewSize?.height ?? 1,
                  height: camera.value.previewSize?.width ?? 1,
                  child: CameraPreview(camera),
                ),
              ),
            )
          else
            Center(
              child: _cameraError == null
                  ? const CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _cameraError == 'permission'
                            ? context.tr('Camera permission is needed for AR. You can still use the compass view.')
                            : context.tr('Camera is not available on this device. You can still use the compass view.'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
            ),
          direction.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => Align(
              alignment: Alignment.bottomCenter,
              child: _Banner(text: context.tr('Could not determine your location for Qibla.')),
            ),
            data: (dir) => heading.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => Align(
                alignment: Alignment.bottomCenter,
                child: _Banner(text: context.tr('Compass sensor unavailable on this device.')),
              ),
              data: (event) {
                final h = event.heading;
                if (h == null) {
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: _Banner(text: context.tr('Compass sensor unavailable on this device.')),
                  );
                }
                final delta = signedAngleDelta((h + 360) % 360, dir.bearingDegrees);
                final aligned = delta.abs() <= 4;
                WidgetsBinding.instance.addPostFrameCallback((_) => _onAlignment(aligned));
                return _Overlay(delta: delta, aligned: aligned, fov: _fov, distanceKm: dir.distanceKm);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Overlay extends StatelessWidget {
  final double delta;
  final bool aligned;
  final double fov;
  final double distanceKm;

  const _Overlay({required this.delta, required this.aligned, required this.fov, required this.distanceKm});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final half = fov / 2;
    final inView = delta.abs() <= half;
    final x = size.width / 2 + (delta / fov) * size.width;
    final color = aligned ? Colors.greenAccent : Colors.amber;
    final turn = delta > 0 ? context.tr('Turn right') : context.tr('Turn left');

    return Stack(
      children: [
        // Center line to aim at.
        Positioned(
          left: size.width / 2 - 1,
          top: size.height * 0.25,
          bottom: size.height * 0.25,
          child: Container(width: 2, color: Colors.white24),
        ),
        if (inView)
          Positioned(
            left: x - 40,
            top: size.height * 0.34,
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle, border: Border.all(color: color, width: 3)),
                  child: Icon(Icons.location_on, color: color, size: 44),
                ),
                const SizedBox(height: 6),
                Text(context.tr('Kaaba'), style: TextStyle(color: color, fontWeight: FontWeight.w700, shadows: const [Shadow(blurRadius: 4)])),
              ],
            ),
          )
        else
          Positioned(
            top: size.height * 0.4,
            left: delta > 0 ? null : 12,
            right: delta > 0 ? 12 : null,
            child: Transform.rotate(
              angle: delta > 0 ? 0 : math.pi,
              child: Icon(Icons.arrow_forward_ios_rounded, color: color, size: 56),
            ),
          ),
        Align(
          alignment: Alignment.bottomCenter,
          child: _Banner(
            text: aligned
                ? context.tr('You are facing the Qibla')
                : '$turn ${delta.abs().round()}°  ·  ${distanceKm.toStringAsFixed(0)} km',
            highlight: aligned,
          ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  final String text;
  final bool highlight;

  const _Banner({required this.text, this.highlight = false});

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: highlight ? Colors.green.shade700 : Colors.black54,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      );
}
