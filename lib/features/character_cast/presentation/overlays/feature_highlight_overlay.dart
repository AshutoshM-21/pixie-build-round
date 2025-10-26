import 'dart:ui';
import 'package:flutter/material.dart';

class FeatureHighlightOverlay extends StatelessWidget {
  final String message;
  final Rect highlightRect;
  final VoidCallback onDismiss;
  final bool visible;

  const FeatureHighlightOverlay({
    Key? key,
    required this.message,
    required this.highlightRect,
    required this.onDismiss,
    required this.visible,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final radius = _getHighlightRadius(message);

    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 400),
      child: Stack(
        children: [
          GestureDetector(
            onTap: onDismiss,
            child: Stack(
              children: [
               
                CustomPaint(
      size: MediaQuery.of(context).size,
      painter: _GlowPainter(highlightRect, radius),
    ),
                _BlurredBackgroundWithCutout(
                  highlightRect: highlightRect,
                  borderRadius: radius,
                ),
              ],
            ),
          ),

          // Message bubble
          Positioned(
            bottom: 100,
            left: 20,
            right: 20,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: Container(
                key: ValueKey(message),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getHighlightRadius(String message) {
    if (message.contains("search")) return 25; // matches search bar
    if (message.contains("character")) return 30; // matches chip
    return 20;
  }
}

class _BlurredBackgroundWithCutout extends StatelessWidget {
  final Rect highlightRect;
  final double borderRadius;

  const _BlurredBackgroundWithCutout({
    Key? key,
    required this.highlightRect,
    required this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _HoleClipper(highlightRect, borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          color: Colors.black.withOpacity(0.55),
        ),
      ),
    );
  }
}

// Hole clipper
class _HoleClipper extends CustomClipper<Path> {
  final Rect rect;
  final double radius;

  _HoleClipper(this.rect, this.radius);

  @override
  Path getClip(Size size) {
    final outer = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final inner = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    return Path.combine(PathOperation.difference, outer, inner);
  }

  @override
  bool shouldReclip(_HoleClipper oldClipper) =>
      rect != oldClipper.rect || radius != oldClipper.radius;
}
class _GlowPainter extends CustomPainter {
  final Rect highlightRect;
  final double borderRadius;

  _GlowPainter(this.highlightRect, this.borderRadius);

  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25);

    final glowRect = highlightRect.inflate(10);
    final glowRRect = RRect.fromRectAndRadius(glowRect, Radius.circular(borderRadius + 4));
    canvas.drawRRect(glowRRect, glowPaint);
  }

  @override
  bool shouldRepaint(_GlowPainter oldDelegate) =>
      highlightRect != oldDelegate.highlightRect;
}
