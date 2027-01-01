import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'gains_theme.dart';

/// Presentación compartida de cargas. El peso de las mancuernas es por unidad.
class GainsLoadGraphic extends StatelessWidget {
  const GainsLoadGraphic({
    super.key,
    required this.equipment,
    required this.weight,
    this.isPersonalRecord = false,
  });
  final String equipment;
  final double weight;
  final bool isPersonalRecord;

  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final color = isPersonalRecord ? p.gold : p.primary;
    return Container(
      height: 152,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isPersonalRecord ? color.withValues(alpha: .11) : p.background,
        border: Border.all(color: isPersonalRecord ? color : p.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: equipment == 'Polea'
          ? _CableGraphic(
              weight: weight,
              color: color,
              isPersonalRecord: isPersonalRecord,
            )
          : _HorizontalGraphic(
              equipment: equipment,
              weight: weight,
              color: color,
              isPersonalRecord: isPersonalRecord,
            ),
    );
  }
}

class _CableGraphic extends StatelessWidget {
  const _CableGraphic({
    required this.weight,
    required this.color,
    required this.isPersonalRecord,
  });
  final double weight;
  final Color color;
  final bool isPersonalRecord;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final selected = (weight / 5).floor().clamp(0, 10);
    final fraction = weight - (weight / 5).floor() * 5;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 112,
          height: 130,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                left: 25,
                top: 2,
                bottom: 2,
                child: Container(width: 2, color: p.border),
              ),
              Positioned(
                right: 25,
                top: 2,
                bottom: 2,
                child: Container(width: 2, color: p.border),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  10,
                  (i) => AnimatedContainer(
                    duration: Duration(milliseconds: 220 + i * 25),
                    width: 92,
                    height: 8,
                    margin: const EdgeInsets.only(bottom: 3),
                    decoration: BoxDecoration(
                      color: i < selected ? color : p.border,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isPersonalRecord ? '¡NUEVO PR!' : 'TORRE POLEA',
                style: TextStyle(
                  fontSize: 10,
                  fontFamily: 'Space Mono',
                  fontWeight: FontWeight.bold,
                  color: isPersonalRecord ? p.gold : p.secondary,
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${weight.toStringAsFixed(1)} kg',
                  style: TextStyle(
                    fontFamily: 'Space Mono',
                    color: p.text,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                weight == 0
                    ? 'Sin carga'
                    : weight > 50
                    ? 'Vista limitada a 10 placas'
                    : '${(weight / 5).floor()} placas × 5 kg${fraction == 2.5
                          ? ' + 2.5 kg'
                          : fraction != 0
                          ? ' (aprox.)'
                          : ''}',
                style: TextStyle(color: p.secondary, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HorizontalGraphic extends StatelessWidget {
  const _HorizontalGraphic({
    required this.equipment,
    required this.weight,
    required this.color,
    required this.isPersonalRecord,
  });
  final String equipment;
  final double weight;
  final Color color;
  final bool isPersonalRecord;
  @override
  Widget build(BuildContext context) {
    final p = context.gains;
    final dumbbell = equipment == 'Mancuernas';
    final machine = equipment == 'Máquina';
    final perSide = machine
        ? weight / 2
        : dumbbell
        ? math.max(0.0, (weight - 2) / 2)
        : math.max(0.0, (weight - 20) / 2);
    final base = dumbbell ? 2.0 : 20.0;
    var remaining = perSide;
    final plateSizes = <double>[];
    for (final size in [25.0, 20.0, 15.0, 10.0, 5.0, 2.5, 1.25]) {
      while (remaining + 0.0001 >= size && plateSizes.length < 7) {
        plateSizes.add(size);
        remaining -= size;
      }
    }
    final title = machine
        ? 'MÁQUINA · 2 PIVOTES'
        : dumbbell
        ? 'Par (×2) · Mango 2 kg'
        : 'Barra 20 kg';
    final detail = machine
        ? 'Total: ${weight.toStringAsFixed(1)} kg'
        : weight == 0
        ? 'Sin carga configurada'
        : weight < base
        ? 'Carga inferior ${dumbbell ? 'al mango' : 'a la barra'}'
        : '${perSide.toStringAsFixed(1)} kg por lado${remaining > .001 ? ' ≈' : ''}';
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.secondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isPersonalRecord ? p.gold : p.text,
                  fontFamily: 'Space Mono',
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        Expanded(
          child: Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final graphicWidth = math.min(260.0, constraints.maxWidth);
                return SizedBox(
                  width: graphicWidth,
                  height: 74,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: p.secondary.withValues(alpha: .28),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      if (machine)
                        Container(
                          width: 60,
                          height: 52,
                          decoration: BoxDecoration(
                            color: p.elevated,
                            border: Border.all(
                              color: p.secondary.withValues(alpha: .35),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Container(
                              width: 7,
                              height: 30,
                              decoration: BoxDecoration(
                                color: p.secondary.withValues(alpha: .3),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      if (dumbbell)
                        Container(
                          width: 72,
                          height: 10,
                          decoration: BoxDecoration(
                            color: p.secondary.withValues(alpha: .5),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      for (var i = 0; i < plateSizes.length; i++) ...[
                        Positioned(
                          left: math.max(2, graphicWidth / 2 - 45 - i * 10),
                          child: _Plate(
                            color: color,
                            size: plateSizes[i],
                            index: i,
                          ),
                        ),
                        Positioned(
                          right: math.max(2, graphicWidth / 2 - 45 - i * 10),
                          child: _Plate(
                            color: color,
                            size: plateSizes[i],
                            index: i,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        Text(
          dumbbell
              ? '${weight.toStringAsFixed(1)} kg c/u · Total: ${(weight * 2).toStringAsFixed(1)} kg'
              : '${!machine && weight < base ? 'Carga configurada' : 'Total'}: ${weight.toStringAsFixed(1)} kg',
          style: TextStyle(
            fontFamily: 'Space Mono',
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isPersonalRecord ? p.gold : p.text,
          ),
        ),
      ],
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate({required this.color, required this.size, required this.index});
  final Color color;
  final double size;
  final int index;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Duration(milliseconds: 200 + index * 25),
    width: 9,
    height: (27 + size * 1.5).clamp(30.0, 64.0),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(2),
    ),
  );
}
