import 'dart:io';

import 'package:image/image.dart' as img;

// Package the unchanged logo with safe margins for rounded launcher masks.
void main() {
  final source = img.decodePng(
    File('assets/branding/solidrecord.png').readAsBytesSync(),
  )!;
  void package(String name, int size, int markSize, {bool opaque = false}) {
    final canvas = img.Image(width: size, height: size, numChannels: 4);
    img.fill(
      canvas,
      color: opaque
          ? img.ColorRgba8(249, 249, 243, 255)
          : img.ColorRgba8(0, 0, 0, 0),
    );
    final mark = img.copyResize(
      source,
      width: markSize,
      height: markSize,
      interpolation: img.Interpolation.cubic,
    );
    img.compositeImage(
      canvas,
      mark,
      dstX: (size - markSize) ~/ 2,
      dstY: (size - markSize) ~/ 2,
    );
    File('assets/branding/$name.png').writeAsBytesSync(img.encodePng(canvas));
  }

  package('launcher', 1024, 704, opaque: true);
  package('android12_splash', 1152, 600);
}
