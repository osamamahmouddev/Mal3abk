import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';

/// Below this, a text is not just faint (a disabled one may be) but lost.
const double _minimumContrast = 2;

/// Reads what is really painted: the background of every text and icon is the
/// commonest colour inside its box on a picture of the screen.
Future<List<String>> findHardToRead(RenderRepaintBoundary boundary) async {
  final image = await boundary.toImage();
  final data = (await image.toByteData())!;
  final width = image.width;
  final height = image.height;
  image.dispose();

  final found = <String>[];
  void visit(RenderObject node, double opacity, Rect window) {
    if (node is RenderOffstage && node.offstage) return;
    final visible = switch (node) {
      RenderOpacity() => opacity * node.opacity,
      RenderAnimatedOpacity() => opacity * node.opacity.value,
      _ => opacity,
    };
    // Dimmed on purpose: a disabled control.
    if (visible < 0.5) return;
    // Everything painted so far is behind an open sheet or dialog.
    if (node is RenderBlockSemantics && node.blocking) found.clear();
    // What is scrolled out of a list is not on the picture.
    final inside = node is RenderAbstractViewport && node is RenderBox
        ? window.intersect(
            MatrixUtils.transformRect(
              node.getTransformTo(boundary),
              node.paintBounds,
            ),
          )
        : window;
    if (node is RenderParagraph && node.hasSize) {
      final style = _firstStyle(node.text);
      final text = node.text.toPlainText().trim();
      final color = style?.color;
      final box = MatrixUtils.transformRect(
        node.getTransformTo(boundary),
        Offset.zero & node.size,
      );
      if (text.isNotEmpty && color != null && window.contains(box.center)) {
        final background = _commonest(data, width, height, box);
        if (background != null) {
          final shown = Color.alphaBlend(
            color.withValues(alpha: color.a * visible),
            background,
          );
          final contrast = _contrast(shown, background);
          if (contrast < _minimumContrast) {
            final label = style?.fontFamily?.contains('Icons') ?? false
                ? 'icon U+${text.runes.first.toRadixString(16)}'
                : text.replaceAll('\n', ' ');
            found.add(
              '${contrast.toStringAsFixed(1)} '
              '${_hex(shown)} on ${_hex(background)} '
              '"${label.length > 40 ? label.substring(0, 40) : label}"',
            );
          }
        }
      }
    }
    // Semantics order skips pages and tabs that are not on screen, but also
    // every icon, which sits in an ExcludeSemantics.
    if (node is RenderExcludeSemantics) {
      node.visitChildren((child) => visit(child, visible, inside));
    } else {
      node.visitChildrenForSemantics((child) => visit(child, visible, inside));
    }
  }

  visit(boundary, 1, Offset.zero & boundary.size);
  return found.toSet().toList();
}

TextStyle? _firstStyle(InlineSpan span) {
  TextStyle? result;
  void walk(InlineSpan node, TextStyle? inherited) {
    if (result != null || node is! TextSpan) return;
    final style = inherited?.merge(node.style) ?? node.style;
    if ((node.text ?? '').trim().isNotEmpty) {
      result = style;
      return;
    }
    for (final child in node.children ?? const <InlineSpan>[]) {
      walk(child, style);
    }
  }

  walk(span, null);
  return result;
}

Color? _commonest(ByteData data, int width, int height, Rect box) {
  final area = box.intersect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
  );
  if (area.width < 2 || area.height < 2) return null;
  // Close shades count together, so a gradient is still one background.
  final counts = <int, int>{};
  final samples = <int, int>{};
  // A margin of 2 keeps the background ahead of a bold glyph's own pixels.
  final left = math.max(0, area.left.floor() - 2);
  final top = math.max(0, area.top.floor() - 2);
  final right = math.min(width, area.right.ceil() + 2);
  final bottom = math.min(height, area.bottom.ceil() + 2);
  for (var y = top; y < bottom; y++) {
    for (var x = left; x < right; x++) {
      final pixel = data.getUint32((y * width + x) * 4);
      final shade = pixel & 0xE0E0E000;
      counts[shade] = (counts[shade] ?? 0) + 1;
      samples[shade] ??= pixel;
    }
  }
  final shade = counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  final rgba = samples[shade]!;
  return Color.fromARGB(
    255,
    (rgba >> 24) & 0xFF,
    (rgba >> 16) & 0xFF,
    (rgba >> 8) & 0xFF,
  );
}

double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

String _hex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
