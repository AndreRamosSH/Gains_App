import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'gains_theme.dart';

/// Logotipo animado de la pantalla Splash con un brillo diagonal suave
/// recortado exactamente a la silueta del SVG.
class GainsSplashLogo extends StatefulWidget {
  const GainsSplashLogo({
    super.key,
    this.size = 150,
    this.duration = const Duration(milliseconds: 1350),
    this.repeat = true,
    this.assetPath = 'assets/figma/logo_splash.svg',
  });

  final double size;
  final Duration duration;
  final bool repeat;
  final String assetPath;

  static const ColorFilter darkInvertFilter = ColorFilter.matrix(<double>[
    -1,
    0,
    0,
    0,
    255,
    0,
    -1,
    0,
    0,
    255,
    0,
    0,
    -1,
    0,
    255,
    0,
    0,
    0,
    1,
    0,
  ]);

  /// Construye el degradado diagonal de barrido para un progreso [progress]
  /// en `[0.0, 1.0]`, calibrado para modo claro y modo oscuro.
  @visibleForTesting
  static LinearGradient buildSheenGradient({
    required double progress,
    required bool isDark,
    required GainsPalette palette,
  }) {
    final t = progress.clamp(0.0, 1.0);
    final center = lerpDouble(-1.18, 1.18, t)!;
    const halfSpan = 0.38;

    final colors = isDark
        ? <Color>[
            palette.primary.withValues(alpha: 0),
            palette.primary.withValues(alpha: .52),
            Colors.white.withValues(alpha: .94),
            palette.primary.withValues(alpha: .52),
            palette.primary.withValues(alpha: 0),
          ]
        : <Color>[
            Colors.white.withValues(alpha: 0),
            const Color(0xffe0f2fe).withValues(alpha: .24),
            Colors.white.withValues(alpha: .70),
            const Color(0xffe0f2fe).withValues(alpha: .24),
            Colors.white.withValues(alpha: 0),
          ];

    return LinearGradient(
      begin: Alignment(center - halfSpan, center - halfSpan),
      end: Alignment(center + halfSpan, center + halfSpan),
      colors: colors,
      stops: const <double>[0.0, 0.26, 0.50, 0.74, 1.0],
      tileMode: TileMode.clamp,
    );
  }

  @override
  State<GainsSplashLogo> createState() => _GainsSplashLogoState();
}

class _GainsSplashLogoState extends State<GainsSplashLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _sweep;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _sweep = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.04, 0.84, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant GainsSplashLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.repeat != widget.repeat) {
      _syncAnimation(restart: true);
    }
  }

  void _syncAnimation({bool restart = false}) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      _controller.value = 0;
      return;
    }

    if (restart || !_controller.isAnimating) {
      if (widget.repeat) {
        _controller.repeat();
      } else if (restart || !_controller.isCompleted) {
        _controller.forward(from: restart ? 0 : null);
      }
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette =
        Theme.of(context).extension<GainsPalette>() ??
        (isDark ? GainsPalette.dark : GainsPalette.light);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final logo = SvgPicture.asset(
      widget.assetPath,
      width: widget.size,
      height: widget.size,
      colorFilter: isDark ? GainsSplashLogo.darkInvertFilter : null,
    );

    if (disableAnimations) {
      return SizedBox.square(dimension: widget.size, child: logo);
    }

    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _sweep,
          child: logo,
          builder: (context, child) => ShaderMask(
            key: const ValueKey('gains-splash-logo-sheen'),
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => GainsSplashLogo.buildSheenGradient(
              progress: _sweep.value,
              isDark: isDark,
              palette: palette,
            ).createShader(bounds),
            child: child,
          ),
        ),
      ),
    );
  }
}
