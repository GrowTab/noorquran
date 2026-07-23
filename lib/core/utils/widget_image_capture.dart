import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Renders whatever is wrapped in a [RepaintBoundary] (identified by
/// [boundaryKey]) to PNG bytes, for image sharing/export features.
class WidgetImageCapture {
  const WidgetImageCapture._();

  static Future<Uint8List> capturePng(GlobalKey boundaryKey, {double pixelRatio = 3}) async {
    final boundary = boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('No RepaintBoundary found for the given key.');
    }
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Failed to encode the captured image.');
    }
    return byteData.buffer.asUint8List();
  }
}
