import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_theme.dart';
import '../../profile/domain/user_profile.dart';
import 'progress_helpers.dart';

/// Color de texto atenuado legible en ambos temas (eleva `p.muted` a
/// `p.secondary` en modo oscuro para mantener buen contraste sobre tarjetas).
Color progressMutedColor(BuildContext context) {
  final p = context.gains;
  return Theme.of(context).brightness == Brightness.dark
      ? p.secondary
      : p.muted;
}

/// Contenedor estándar de tarjetas en Progreso y sus pantallas de detalle.
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.gradient,
    this.backgroundColor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Gradient? gradient;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardDecoration = BoxDecoration(
      color: gradient == null ? (backgroundColor ?? p.card) : null,
      gradient: gradient,
      border: Border.all(color: borderColor ?? p.border),
      borderRadius: BorderRadius.circular(16),
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: const Color(0xff0f172a).withValues(alpha: .06),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
    );

    if (onTap == null) {
      return Container(
        padding: padding,
        decoration: cardDecoration,
        child: child,
      );
    }

    return Container(
      decoration: cardDecoration,
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Barra superior reutilizable para las 4 pantallas de detalle de estadísticas.
class ProgressAppBar extends StatelessWidget {
  const ProgressAppBar({
    super.key,
    required this.title,
    this.onBack,
  });

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Row(
      children: [
        Semantics(
          container: true,
          button: true,
          label: 'Volver',
          child: Tooltip(
            message: 'Volver',
            excludeFromSemantics: true,
            child: Material(
              color: p.elevated,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: p.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedArrowLeft01,
                    size: 20,
                    color: p.text,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

/// Selector segmentado pill (p. ej. Semana / Mes).
class SegmentedPeriodToggle extends StatelessWidget {
  const SegmentedPeriodToggle({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.elevated,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            Material(
              color: i == selectedIndex ? p.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => onChanged(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 7,
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 13,
                      height: 16 / 13,
                      fontWeight: i == selectedIndex
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: i == selectedIndex
                          ? Colors.white
                          : progressMutedColor(context),
                    ),
                  ),
                ),
              ),
            ),
            if (i < labels.length - 1) const SizedBox(width: 2),
          ],
        ],
      ),
    );
  }
}

/// Barra de progreso horizontal tipo pill (usada en Peso Corporal y Balance muscular).
class ProgressGoalBar extends StatelessWidget {
  const ProgressGoalBar({
    super.key,
    required this.fraction,
    this.height = 10,
    this.fillColor,
  });

  final double fraction;
  final double height;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final clamped = fraction.clamp(0.0, 1.0);
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.elevated,
        borderRadius: BorderRadius.circular(999),
      ),
      clipBehavior: Clip.antiAlias,
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: clamped,
          heightFactor: 1,
          child: Container(
            decoration: BoxDecoration(
              color: fillColor ?? p.primary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gráfica de barras con pista vertical (`ProgressScreen` — Volumen Semanal/Mensual).
class TrackVolumeBarsChart extends StatelessWidget {
  const TrackVolumeBarsChart({
    super.key,
    required this.bars,
    required this.selectedIndex,
    required this.onSelect,
    required this.unit,
    this.trackHeight = 112,
  });

  final List<VolumeBarDatum> bars;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final WeightUnit unit;
  final double trackHeight;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    if (bars.isEmpty) {
      return const SizedBox.shrink();
    }
    final maxVal = bars.fold<double>(0, (m, b) => math.max(m, b.value));
    final safeIndex = selectedIndex.clamp(0, bars.length - 1);
    final selectedBar = bars[safeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (selectedBar.value > 0)
          Align(
            alignment: Alignment.center,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: p.elevated,
                border: Border.all(color: p.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${selectedBar.tooltipLabel} · ${formatVolume(selectedBar.value, unit)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Space Mono',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: p.text,
                ),
              ),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < bars.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(i),
                  child: _TrackBarColumn(
                    label: bars[i].label,
                    fraction: maxVal <= 0 ? 0 : bars[i].value / maxVal,
                    selected: i == safeIndex,
                    trackHeight: trackHeight,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TrackBarColumn extends StatelessWidget {
  const _TrackBarColumn({
    required this.label,
    required this.fraction,
    required this.selected,
    required this.trackHeight,
  });

  final String label;
  final double fraction;
  final bool selected;
  final double trackHeight;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final clamped = fraction.clamp(0.0, 1.0);
    final fillHeight = clamped <= 0
        ? 0.0
        : math.max(14.0, trackHeight * clamped);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: trackHeight,
          decoration: BoxDecoration(
            color: p.elevated,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.antiAlias,
          child: fillHeight > 0
              ? Container(
                  width: 20,
                  height: fillHeight,
                  decoration: BoxDecoration(
                    color: p.primary,
                    borderRadius: BorderRadius.circular(8),
                    border: selected
                        ? Border.all(color: p.text, width: 1.5)
                        : null,
                  ),
                )
              : null,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            height: 16 / 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? p.text : progressMutedColor(context),
          ),
        ),
      ],
    );
  }
}

/// Punto genérico para la gráfica de línea de peso corporal.
class WeightChartPoint {
  const WeightChartPoint({
    required this.label,
    required this.weightKg,
  });

  final String label;
  final double weightKg;
}

/// Gráfica de línea con guías punteadas (`ProgressScreen` — Peso Promedio).
class WeightTrendLineChart extends StatelessWidget {
  const WeightTrendLineChart({
    super.key,
    required this.points,
    required this.unit,
    this.height = 148,
  });

  final List<WeightChartPoint> points;
  final WeightUnit unit;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    if (points.isEmpty) return const SizedBox.shrink();
    final values = points.map((e) => convertWeight(e.weightKg, unit)).toList();
    final rawMin = values.reduce(math.min);
    final rawMax = values.reduce(math.max);
    final span = math.max(1.0, rawMax - rawMin);
    final pad = span * 0.25;
    final minY = (rawMin - pad).floorToDouble();
    final maxY = (rawMax + pad).ceilToDouble();
    final midY = (minY + maxY) / 2;
    final last = points.last;

    return SizedBox(
      height: height,
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _WeightTrendPainter(
                            values: values,
                            minY: minY,
                            maxY: maxY,
                            lineColor: p.primary,
                            dotBorderColor: p.card,
                            gridColor: p.border,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 4,
                        bottom: 22,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: p.elevated,
                            border: Border.all(color: p.border),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            formatWeight(
                              last.weightKg,
                              unit,
                              decimals: 1,
                              trimTrailingZero: false,
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              height: 13 / 11,
                              fontWeight: FontWeight.w600,
                              color: p.text,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 34,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final y in [maxY, midY, minY])
                        Text(
                          y.toStringAsFixed(y == y.roundToDouble() ? 0 : 1),
                          style: TextStyle(
                            fontFamily: 'Space Mono',
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: progressMutedColor(context),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(right: 42),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final point in points)
                  Flexible(
                    child: Text(
                      point.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 16 / 12,
                        color: progressMutedColor(context),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightTrendPainter extends CustomPainter {
  const _WeightTrendPainter({
    required this.values,
    required this.minY,
    required this.maxY,
    required this.lineColor,
    required this.dotBorderColor,
    required this.gridColor,
  });

  final List<double> values;
  final double minY;
  final double maxY;
  final Color lineColor;
  final Color dotBorderColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final guidePaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (final t in const [0.0, 0.5, 1.0]) {
      final y = size.height * t;
      _drawDashedLine(
        canvas,
        Offset(0, y),
        Offset(size.width, y),
        guidePaint,
        dashWidth: 4,
        dashGap: 4,
      );
    }

    if (values.isEmpty) return;
    final range = math.max(0.1, maxY - minY);
    final coords = <Offset>[];
    final horizontalPad = 8.0;
    final usableW = math.max(1.0, size.width - horizontalPad * 2);
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : horizontalPad + (usableW * i / (values.length - 1));
      final normalized = ((values[i] - minY) / range).clamp(0.0, 1.0);
      final y = size.height * (1 - normalized);
      coords.add(Offset(x, y));
    }

    if (coords.length > 1) {
      final path = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (var i = 1; i < coords.length; i++) {
        path.lineTo(coords[i].dx, coords[i].dy);
      }
      final linePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(path, linePaint);
    }

    final fillPaint = Paint()..color = lineColor;
    final borderPaint = Paint()
      ..color = dotBorderColor
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    for (final point in coords) {
      canvas.drawCircle(point, 4.2, fillPaint);
      canvas.drawCircle(point, 4.2, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightTrendPainter old) =>
      old.values != values ||
      old.minY != minY ||
      old.maxY != maxY ||
      old.lineColor != lineColor ||
      old.dotBorderColor != dotBorderColor ||
      old.gridColor != gridColor;
}

/// Gráfica de evolución vs. meta con línea punteada verde (`BodyWeightStatsScreen`).
class BodyWeightGoalChart extends StatelessWidget {
  const BodyWeightGoalChart({
    super.key,
    required this.valuesKg,
    required this.targetKg,
    required this.unit,
    this.height = 136,
  });

  final List<double> valuesKg;
  final double targetKg;
  final WeightUnit unit;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final targetDisplay = convertWeight(targetKg, unit);
    final values = valuesKg.map((v) => convertWeight(v, unit)).toList();
    final all = [...values, targetDisplay];
    final minVal = all.reduce(math.min);
    final maxVal = all.reduce(math.max);
    final span = math.max(2.0, maxVal - minVal);
    final minY = minVal - span * 0.25;
    final maxY = maxVal + span * 0.2;

    final targetNorm = ((targetDisplay - minY) / (maxY - minY)).clamp(0.0, 1.0);
    final labelTop = ((1 - targetNorm) * (height - 20)).clamp(6.0, height - 24);

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.background,
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _BodyWeightGoalPainter(
                values: values,
                target: targetDisplay,
                minY: minY,
                maxY: maxY,
                lineColor: p.primary,
                goalColor: p.success,
              ),
            ),
          ),
          Positioned(
            left: 14,
            top: (labelTop - 16).clamp(6.0, height - 22),
            child: Text(
              'META ${formatWeight(targetKg, unit, decimals: 1, trimTrailingZero: false)}',
              style: TextStyle(
                fontFamily: 'Space Mono',
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: p.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyWeightGoalPainter extends CustomPainter {
  const _BodyWeightGoalPainter({
    required this.values,
    required this.target,
    required this.minY,
    required this.maxY,
    required this.lineColor,
    required this.goalColor,
  });

  final List<double> values;
  final double target;
  final double minY;
  final double maxY;
  final Color lineColor;
  final Color goalColor;

  @override
  void paint(Canvas canvas, Size size) {
    final range = math.max(0.1, maxY - minY);
    double yFor(double v) {
      final norm = ((v - minY) / range).clamp(0.0, 1.0);
      return size.height * (1 - norm);
    }

    final goalY = yFor(target);
    _drawDashedLine(
      canvas,
      Offset(12, goalY),
      Offset(size.width - 12, goalY),
      Paint()
        ..color = goalColor
        ..strokeWidth = 1.6,
      dashWidth: 5,
      dashGap: 4,
    );

    if (values.isEmpty) return;
    final horizontalPad = 18.0;
    final usableW = math.max(1.0, size.width - horizontalPad * 2);
    final coords = <Offset>[
      for (var i = 0; i < values.length; i++)
        Offset(
          values.length == 1
              ? size.width / 2
              : horizontalPad + (usableW * i / (values.length - 1)),
          yFor(values[i]),
        ),
    ];

    if (coords.length > 1) {
      final path = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (var i = 1; i < coords.length; i++) {
        path.lineTo(coords[i].dx, coords[i].dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = lineColor
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
    }
    canvas.drawCircle(coords.last, 5, Paint()..color = lineColor);
  }

  @override
  bool shouldRepaint(covariant _BodyWeightGoalPainter old) =>
      old.values != values ||
      old.target != target ||
      old.minY != minY ||
      old.maxY != maxY ||
      old.lineColor != lineColor ||
      old.goalColor != goalColor;
}

void _drawDashedLine(
  Canvas canvas,
  Offset start,
  Offset end,
  Paint paint, {
  required double dashWidth,
  required double dashGap,
}) {
  final dx = end.dx - start.dx;
  final dy = end.dy - start.dy;
  final distance = math.sqrt(dx * dx + dy * dy);
  if (distance <= 0) return;
  final ux = dx / distance;
  final uy = dy / distance;
  var current = 0.0;
  while (current < distance) {
    final next = math.min(current + dashWidth, distance);
    canvas.drawLine(
      Offset(start.dx + ux * current, start.dy + uy * current),
      Offset(start.dx + ux * next, start.dy + uy * next),
      paint,
    );
    current += dashWidth + dashGap;
  }
}
