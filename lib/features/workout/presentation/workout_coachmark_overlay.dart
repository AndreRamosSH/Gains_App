import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../design_system/gains_theme.dart';

/// Posición de la flecha del tooltip contextual (`Pointer=Top | Bottom`).
enum CoachmarkPointerPosition { top, bottom }

/// Tooltip contextual reutilizable basado en `Component / CoachmarkTooltip (324:271)`.
class CoachmarkTooltip extends StatelessWidget {
  const CoachmarkTooltip({
    super.key,
    required this.stepLabel,
    required this.title,
    required this.description,
    required this.onSkip,
    required this.onNext,
    this.skipLabel = 'Omitir',
    this.nextLabel = 'Siguiente',
    this.pointerPosition = CoachmarkPointerPosition.top,
    this.pointerHorizontalOffset,
    this.width = 300,
  });

  final String stepLabel;
  final String title;
  final String description;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final String skipLabel;
  final String nextLabel;
  final CoachmarkPointerPosition pointerPosition;
  final double? pointerHorizontalOffset;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final skipColor = isDark ? p.secondary : p.muted;
    final pointerCenterX = (pointerHorizontalOffset ?? (width / 2))
        .clamp(28.0, math.max(28.0, width - 28.0))
        .toDouble();

    final pointer = SizedBox(
      width: width,
      height: 10,
      child: CustomPaint(
        painter: _CoachmarkPointerPainter(
          color: p.primary,
          centerX: pointerCenterX,
          pointsUp: pointerPosition == CoachmarkPointerPosition.top,
        ),
      ),
    );

    final card = Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.card,
        border: Border.all(color: p.primary, width: 1.5),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x66000000) : const Color(0x330F172A),
            offset: const Offset(0, 16),
            blurRadius: 32,
            spreadRadius: -8,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: p.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  stepLabel,
                  style: TextStyle(
                    fontFamily: 'Space Mono',
                    fontSize: 12,
                    height: 14 / 12,
                    fontWeight: FontWeight.bold,
                    color: p.primary,
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const ValueKey('workout-coachmark-skip'),
                  onTap: onSkip,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      skipLabel,
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 14,
                        height: 18 / 14,
                        fontWeight: FontWeight.w400,
                        color: skipColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: 16,
              height: 22 / 16,
              fontWeight: FontWeight.w500,
              color: p.text,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: 14,
              height: 18 / 14,
              fontWeight: FontWeight.w400,
              color: p.secondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Material(
                color: p.primary,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  key: const ValueKey('workout-coachmark-next'),
                  onTap: onNext,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      nextLabel,
                      style: const TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 12,
                        height: 14 / 12,
                        letterSpacing: 0.6,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: pointerPosition == CoachmarkPointerPosition.top
            ? [pointer, card]
            : [card, pointer],
      ),
    );
  }
}

/// Overlay contextual de `Screen / ActiveWorkout · Coachmark (325:1680)`.
///
/// Recorta el backdrop desenfocado alrededor del objetivo real (spotlight) para
/// mantenerlo nítido e interactivo sin duplicar controles en el árbol de widgets.
class WorkoutCoachmarkOverlay extends StatelessWidget {
  const WorkoutCoachmarkOverlay({
    super.key,
    required this.targetRect,
    required this.onSkip,
    required this.onNext,
    this.stepLabel = '2 DE 3',
    this.title = 'Visualiza tu carga en vivo',
    this.description =
        'Cambia a Carga para armar tu barra o polea sincronizada con cada serie.',
    this.skipLabel = 'Omitir',
    this.nextLabel = 'Siguiente',
  });

  final Rect targetRect;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final String stepLabel;
  final String title;
  final String description;
  final String skipLabel;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final spotlightRect = targetRect.inflate(4);

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportWidth = constraints.maxWidth;
        final viewportHeight = constraints.maxHeight;
        final tooltipWidth = math.min(
          300.0,
          math.max(220.0, viewportWidth - 32),
        );
        final tooltipLeft = (spotlightRect.center.dx - tooltipWidth / 2)
            .clamp(16.0, math.max(16.0, viewportWidth - tooltipWidth - 16.0))
            .toDouble();
        const gap = 8.0;
        const estimatedTooltipHeight = 186.0;
        final placeAbove =
            spotlightRect.bottom + gap + estimatedTooltipHeight >
                viewportHeight - 16.0 &&
            spotlightRect.top > estimatedTooltipHeight + 24.0;

        final holeLeft = spotlightRect.left
            .clamp(0.0, viewportWidth)
            .toDouble();
        final holeTop = spotlightRect.top.clamp(0.0, viewportHeight).toDouble();
        final holeRight = spotlightRect.right
            .clamp(0.0, viewportWidth)
            .toDouble();
        final holeBottom = spotlightRect.bottom
            .clamp(0.0, viewportHeight)
            .toDouble();

        return Stack(
          key: const ValueKey('workout-coachmark-overlay'),
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: ClipPath(
                  clipper: _SpotlightCutoutClipper(
                    holeRect: spotlightRect,
                    radius: 16,
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: ColoredBox(
                      color: isDark
                          ? const Color(0x8A080C15)
                          : const Color(0x6B080C15),
                    ),
                  ),
                ),
              ),
            ),
            _CoachmarkBlockingBand(
              rect: Rect.fromLTRB(0, 0, viewportWidth, holeTop),
            ),
            _CoachmarkBlockingBand(
              rect: Rect.fromLTRB(0, holeBottom, viewportWidth, viewportHeight),
            ),
            _CoachmarkBlockingBand(
              rect: Rect.fromLTRB(0, holeTop, holeLeft, holeBottom),
            ),
            _CoachmarkBlockingBand(
              rect: Rect.fromLTRB(
                holeRight,
                holeTop,
                viewportWidth,
                holeBottom,
              ),
            ),
            Positioned.fromRect(
              rect: spotlightRect,
              child: IgnorePointer(
                child: CustomPaint(
                  key: const ValueKey('workout-coachmark-spotlight'),
                  painter: _SpotlightRingPainter(
                    borderColor: p.primary,
                    shadowColor: isDark
                        ? const Color(0x66000000)
                        : const Color(0x1F0F172A),
                    radius: 16,
                  ),
                ),
              ),
            ),
            Positioned(
              left: tooltipLeft,
              top: placeAbove ? null : spotlightRect.bottom + gap,
              bottom: placeAbove
                  ? viewportHeight - spotlightRect.top + gap
                  : null,
              child: CoachmarkTooltip(
                key: const ValueKey('workout-coachmark-tooltip'),
                width: tooltipWidth,
                stepLabel: stepLabel,
                title: title,
                description: description,
                skipLabel: skipLabel,
                nextLabel: nextLabel,
                pointerPosition: placeAbove
                    ? CoachmarkPointerPosition.bottom
                    : CoachmarkPointerPosition.top,
                pointerHorizontalOffset: spotlightRect.center.dx - tooltipLeft,
                onSkip: onSkip,
                onNext: onNext,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CoachmarkBlockingBand extends StatelessWidget {
  const _CoachmarkBlockingBand({required this.rect});

  final Rect rect;

  @override
  Widget build(BuildContext context) {
    if (rect.width <= 0 || rect.height <= 0) {
      return const SizedBox.shrink();
    }
    return Positioned.fromRect(
      rect: rect,
      child: MouseRegion(
        opaque: true,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerSignal: (event) {
            if (event is PointerScrollEvent) {
              GestureBinding.instance.pointerSignalResolver.register(
                event,
                (_) {},
              );
            }
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            onVerticalDragStart: (_) {},
            onVerticalDragUpdate: (_) {},
            onHorizontalDragStart: (_) {},
            onHorizontalDragUpdate: (_) {},
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _SpotlightCutoutClipper extends CustomClipper<Path> {
  const _SpotlightCutoutClipper({required this.holeRect, required this.radius});

  final Rect holeRect;
  final double radius;

  @override
  Path getClip(Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(RRect.fromRectAndRadius(holeRect, Radius.circular(radius)));
    return path;
  }

  @override
  bool shouldReclip(covariant _SpotlightCutoutClipper oldClipper) =>
      oldClipper.holeRect != holeRect || oldClipper.radius != radius;
}

class _SpotlightRingPainter extends CustomPainter {
  const _SpotlightRingPainter({
    required this.borderColor,
    required this.shadowColor,
    required this.radius,
  });

  final Color borderColor;
  final Color shadowColor;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final outerShadowPaint = Paint()
      ..color = shadowColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 12);
    canvas.drawRRect(rrect.shift(const Offset(0, 4)), outerShadowPaint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(rrect.deflate(1), borderPaint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightRingPainter oldDelegate) =>
      oldDelegate.borderColor != borderColor ||
      oldDelegate.shadowColor != shadowColor ||
      oldDelegate.radius != radius;
}

class _CoachmarkPointerPainter extends CustomPainter {
  const _CoachmarkPointerPainter({
    required this.color,
    required this.centerX,
    required this.pointsUp,
  });

  final Color color;
  final double centerX;
  final bool pointsUp;

  @override
  void paint(Canvas canvas, Size size) {
    const halfWidth = 9.0;
    final path = Path();
    if (pointsUp) {
      path
        ..moveTo(centerX, 0)
        ..lineTo(centerX - halfWidth, size.height)
        ..lineTo(centerX + halfWidth, size.height)
        ..close();
    } else {
      path
        ..moveTo(centerX - halfWidth, 0)
        ..lineTo(centerX + halfWidth, 0)
        ..lineTo(centerX, size.height)
        ..close();
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CoachmarkPointerPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.centerX != centerX ||
      oldDelegate.pointsUp != pointsUp;
}
