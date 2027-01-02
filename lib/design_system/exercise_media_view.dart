import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../core/media/exercise_media_cache.dart';
import '../core/media/exercise_media_providers.dart';
import 'gains_theme.dart';

/// Muestra una miniatura WebP o animación GIF de un ejercicio cargada a través
/// de [ExerciseMediaCache], con soporte 100% offline y respaldo visual elegante.
///
/// Funciona de forma segura tanto dentro como fuera de un [ProviderScope].
class ExerciseMediaView extends StatefulWidget {
  const ExerciseMediaView({
    super.key,
    required this.exerciseId,
    required this.kind,
    this.equipment,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.fit = BoxFit.contain,
    this.showOfflineHint = false,
    this.cache,
    this.allowNetwork = true,
  });

  /// Identificador canónico del ejercicio (ej. `pectorals/barbell-bench-press`).
  final String exerciseId;

  /// Tipo de medio: miniatura ligera o animación completa.
  final ExerciseMediaKind kind;

  /// Equipo del ejercicio para elegir un ícono de respaldo coherente.
  final String? equipment;

  /// Ancho opcional del contenedor.
  final double? width;

  /// Alto opcional del contenedor.
  final double? height;

  /// Radio de esquina del marco.
  final double borderRadius;

  /// Modo de ajuste de la imagen dentro del marco.
  final BoxFit fit;

  /// Cuando es `true`, muestra un aviso discreto si no hay conexión ni caché.
  final bool showOfflineHint;

  /// Instancia opcional de [ExerciseMediaCache] (si se omite, intenta leer
  /// [exerciseMediaCacheProvider] del [ProviderScope] más cercano).
  final ExerciseMediaCache? cache;

  /// Permite deshabilitar descargas de red para lecturas estrictamente offline.
  final bool allowNetwork;

  @override
  State<ExerciseMediaView> createState() => _ExerciseMediaViewState();
}

class _ExerciseMediaViewState extends State<ExerciseMediaView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  ExerciseMediaCache? _resolvedCache;
  ExerciseMediaCache? _ownedFallbackCache;

  Uint8List? _bytes;
  bool _isLoading = true;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextCache = _resolveCache(context);
    if (!identical(nextCache, _resolvedCache)) {
      _resolvedCache = nextCache;
      _startLoad();
    }
  }

  @override
  void didUpdateWidget(covariant ExerciseMediaView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextCache = _resolveCache(context);
    final cacheChanged = !identical(nextCache, _resolvedCache);
    final targetChanged =
        oldWidget.exerciseId != widget.exerciseId ||
        oldWidget.kind != widget.kind ||
        oldWidget.allowNetwork != widget.allowNetwork;
    if (cacheChanged || targetChanged) {
      _resolvedCache = nextCache;
      _startLoad();
    }
  }

  @override
  void dispose() {
    _loadGeneration++;
    _pulseController.dispose();
    _ownedFallbackCache?.dispose();
    super.dispose();
  }

  ExerciseMediaCache _resolveCache(BuildContext context) {
    if (widget.cache != null) return widget.cache!;
    final hasScope =
        context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() !=
        null;
    if (hasScope) {
      return ProviderScope.containerOf(
        context,
        listen: false,
      ).read(exerciseMediaCacheProvider);
    }
    return _ownedFallbackCache ??= ExerciseMediaCache();
  }

  void _startLoad() {
    final cache = _resolvedCache;
    if (cache == null) return;

    final generation = ++_loadGeneration;
    final memBytes = cache.peekMemory(widget.exerciseId, widget.kind);
    if (memBytes != null && memBytes.isNotEmpty) {
      _stopPulse();
      _bytes = memBytes;
      _isLoading = false;
      return;
    }

    _bytes = null;
    _isLoading = true;
    _startPulse();

    unawaited(
      cache
          .getMedia(
            widget.exerciseId,
            widget.kind,
            allowNetwork: widget.allowNetwork,
          )
          .then((bytes) {
            if (!mounted || generation != _loadGeneration) return;
            _stopPulse();
            setState(() {
              _bytes = (bytes != null && bytes.isNotEmpty) ? bytes : null;
              _isLoading = false;
            });
          }),
    );
  }

  void _startPulse() {
    if (!_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    }
  }

  void _stopPulse() {
    if (_pulseController.isAnimating) {
      _pulseController.stop();
    }
  }

  GainsPalette _palette(BuildContext context) {
    return Theme.of(context).extension<GainsPalette>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? GainsPalette.dark
            : GainsPalette.light);
  }

  List<List<dynamic>> _equipmentIcon() {
    final normalized = widget.equipment?.trim().toLowerCase() ?? '';
    return switch (normalized) {
      'barbell' ||
      'dumbbell' ||
      'ez-bar' ||
      'pesas' ||
      'barra' ||
      'mancuerna' => HugeIcons.strokeRoundedDumbbell01,
      'kettlebell' => HugeIcons.strokeRoundedKettlebell,
      'cable' || 'band' || 'polea' || 'banda' =>
        HugeIcons.strokeRoundedWorkoutBattleRopes,
      'lever' || 'machine' || 'smith' || 'sled' || 'máquina' || 'maquina' =>
        HugeIcons.strokeRoundedWeight,
      'cardio' => HugeIcons.strokeRoundedWorkoutRun,
      _ => HugeIcons.strokeRoundedBodyPartMuscle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = _palette(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(widget.borderRadius);

    Widget content;
    if (_bytes != null) {
      content = _buildImageContent(p, isDark, _bytes!);
    } else if (_isLoading) {
      content = _buildLoadingPlaceholder(p, isDark);
    } else {
      content = _buildFallbackContent(p, isDark);
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: isDark && _bytes != null
                ? Colors.white.withValues(alpha: 0.14)
                : p.border,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              (widget.borderRadius - 1).clamp(0, double.infinity),
            ),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _buildImageContent(GainsPalette p, bool isDark, Uint8List bytes) {
    // Los GIFs y miniaturas del catálogo tienen fondo claro. En modo oscuro se
    // utiliza un lienzo gris-hielo suave con marco sutil para evitar un parche
    // blanco estridente y conservar un contraste limpio de la ilustración.
    final mediaSurface = isDark ? const Color(0xffedf2f7) : Colors.white;
    final innerPad = widget.fit == BoxFit.contain
        ? (widget.kind == ExerciseMediaKind.animation ? 8.0 : 3.0)
        : 0.0;

    return ColoredBox(
      color: mediaSurface,
      child: Padding(
        padding: EdgeInsets.all(innerPad),
        child: Image.memory(
          bytes,
          fit: widget.fit,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          errorBuilder: (context, error, stackTrace) =>
              _buildFallbackContent(p, isDark),
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder(GainsPalette p, bool isDark) {
    final baseColor = p.elevated;
    final highlightColor = Color.lerp(
      p.elevated,
      isDark ? p.input : Colors.white,
      0.55,
    )!;
    final icon = _equipmentIcon();

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_pulseController.value);
        final bg = Color.lerp(baseColor, highlightColor, t)!;
        return ColoredBox(
          color: bg,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final iconSize = _resolveIconSize(constraints);
              return Center(
                child: Opacity(
                  opacity: 0.45 + (0.25 * t),
                  child: HugeIcon(icon: icon, size: iconSize, color: p.muted),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildFallbackContent(GainsPalette p, bool isDark) {
    final icon = _equipmentIcon();
    final tint = p.primary.withValues(alpha: isDark ? 0.09 : 0.05);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.elevated,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.elevated, Color.alphaBlend(tint, p.elevated)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shortest = _shortestFiniteSide(constraints);
          final iconSize = _resolveIconSize(constraints);
          final isLarge = shortest >= 110;

          final iconWidget = isLarge
              ? Container(
                  width: iconSize + 24,
                  height: iconSize + 24,
                  decoration: BoxDecoration(
                    color: p.card.withValues(alpha: isDark ? 0.72 : 0.9),
                    shape: BoxShape.circle,
                    border: Border.all(color: p.border),
                  ),
                  alignment: Alignment.center,
                  child: HugeIcon(
                    icon: icon,
                    size: iconSize,
                    color: p.secondary,
                  ),
                )
              : HugeIcon(icon: icon, size: iconSize, color: p.muted);

          if (!widget.showOfflineHint) {
            return Center(child: iconWidget);
          }

          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    iconWidget,
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: p.card.withValues(alpha: isDark ? 0.7 : 0.9),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: p.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedWifiOff01,
                            size: 14,
                            color: p.secondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Sin conexión · Se mostrará al descargar',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: p.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  double _shortestFiniteSide(BoxConstraints constraints) {
    final w = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : (widget.width ?? 64);
    final h = constraints.maxHeight.isFinite
        ? constraints.maxHeight
        : (widget.height ?? 64);
    return w < h ? w : h;
  }

  double _resolveIconSize(BoxConstraints constraints) {
    final shortest = _shortestFiniteSide(constraints);
    if (shortest >= 140) return 38;
    if (shortest >= 90) return 30;
    if (shortest >= 56) return 24;
    return 20;
  }
}
