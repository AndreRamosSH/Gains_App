import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../design_system/gains_splash_logo.dart';
import '../../../design_system/gains_theme.dart';

/// Profile gathered during onboarding. It lives in memory until persistence is added.
class OnboardingProfile {
  const OnboardingProfile({
    required this.name,
    required this.avatar,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.targetWeightKg,
    required this.trainingDays,
  });

  final String name;
  final String avatar;
  final int age;
  final int heightCm;
  final double weightKg;
  final double targetWeightKg;
  final int trainingDays;
}

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    required this.onCompleted,
    this.showSplash = true,
  });
  final ValueChanged<OnboardingProfile> onCompleted;
  final bool showSplash;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  // Splash, welcome, three tour screens, and seven profile screens.
  late int step = widget.showSplash ? 0 : 1;
  final name = TextEditingController();
  Timer? splashTimer;
  bool nameError = false;
  String avatar = 'Masculino';
  int age = 25, height = 170;
  int? days;
  double weight = 70.0, targetWeight = 70.0;
  bool _targetWeightEdited = false;

  @override
  void initState() {
    super.initState();
    if (widget.showSplash) {
      splashTimer = Timer(Duration(milliseconds: 1200), () {
        if (mounted && step == 0) setState(() => step = 1);
      });
    }
  }

  @override
  void dispose() {
    splashTimer?.cancel();
    name.dispose();
    super.dispose();
  }

  void _continue() {
    if (step == 5 && name.text.trim().isEmpty) {
      setState(() => nameError = true);
      return;
    }
    if (step == 11 && days == null) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    if (step == 11) {
      widget.onCompleted(
        OnboardingProfile(
          name: name.text.trim(),
          avatar: avatar,
          age: age,
          heightCm: height,
          weightKg: double.parse(weight.toStringAsFixed(1)),
          targetWeightKg: double.parse(targetWeight.toStringAsFixed(1)),
          trainingDays: days!,
        ),
      );
    } else {
      setState(() {
        if (step == 9 && !_targetWeightEdited) {
          targetWeight = weight;
        }
        step++;
      });
    }
  }

  void _back() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => step = math.max(1, step - 1));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _p(context).background,
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 393),
        child: SafeArea(
          child: switch (step) {
            0 => _Splash(),
            1 => _Welcome(onNext: _continue),
            >= 2 && <= 4 => _tour(),
            _ => _profile(),
          },
        ),
      ),
    ),
  );

  Widget _tour() {
    final index = step - 2;
    final titles = [
      'Visualiza cada kilo en vivo',
      'Detecta tus récords al instante',
      '100% offline, siempre listo',
    ];
    final subtitles = [
      'Configura barras, poleas y máquinas al instante con desglose automático de discos.',
      'Compara tu serie anterior y celebra automáticamente cada nuevo PR.',
      'Tus rutinas, historial y gráficas de volumen funcionan sin conexión en cualquier gimnasio.',
    ];
    return _ResponsivePage(
      header: _OnboardingHeader(
        progress: (index + 1) / 3,
        onBack: index > 0 ? _back : null,
        onSkip: () => setState(() => step = 5),
      ),
      center: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TourHero(index: index),
          SizedBox(height: 24),
          Text(
            titles[index],
            textAlign: TextAlign.center,
            style: _heading(context).copyWith(fontSize: 24, height: 30 / 24),
          ),
          SizedBox(height: 10),
          Text(
            subtitles[index],
            textAlign: TextAlign.center,
            style: _bodyText(context),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
              (i) => AnimatedContainer(
                duration: Duration(milliseconds: 180),
                margin: EdgeInsets.symmetric(horizontal: 3),
                width: i == index ? 24 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == index ? _p(context).primary : _p(context).muted,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
        ],
      ),
      footer: _PrimaryButton(
        label: index == 2 ? 'Configurar perfil' : 'Siguiente',
        onPressed: _continue,
      ),
    );
  }

  Widget _profile() {
    final titles = [
      '¿Cómo te llamamos?',
      'Elige tu avatar',
      '¿Cuántos años tienes?',
      '¿Cuál es tu estatura?',
      '¿Cuál es tu peso actual?',
      '¿Cuál es tu peso objetivo?',
      '¿Cuántos días entrenas por semana?',
    ];
    final subtitles = [
      'Usaremos tu nombre para personalizar tus saludos y perfil.',
      'Acompañará tu perfil y celebrará tus logros.',
      'Nos ayuda a calibrar tu perfil biométrico.',
      'Podrás actualizar este dato cuando quieras en Ajustes.',
      'Desliza la regla para ajustarlo con precisión.',
      'Lo seguiremos en tu pantalla principal y gráfica de tendencia.',
      'Definirá tu meta semanal de asistencia en Inicio.',
    ];
    final i = step - 5;
    return _ResponsivePage(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _OnboardingHeader(progress: (i + 1) / 7, onBack: _back),
          SizedBox(height: 24),
          Text(titles[i], style: _heading(context)),
          SizedBox(height: 8),
          Text(subtitles[i], style: _bodyText(context)),
          if (i == 0) ...[
            SizedBox(height: 28),
            Text(
              'NOMBRE',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: .6,
                color: _p(context).secondary,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: name,
              onChanged: (_) {
                if (nameError) setState(() => nameError = false);
              },
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _continue(),
              maxLength: 50,
              decoration: InputDecoration(
                counterText: '',
                hintText: 'Tu nombre',
                errorText: nameError
                    ? 'Escribe tu nombre para continuar'
                    : null,
                filled: true,
                fillColor: _p(context).input,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 17,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: _p(context).border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: _p(context).primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      center: switch (i) {
        0 => SizedBox.shrink(),
        1 => _AvatarPicker(
          selected: avatar,
          onChanged: (v) => setState(() => avatar = v),
        ),
        2 => _NumberWheel(
          key: ValueKey('age'),
          value: age,
          min: 13,
          max: 100,
          unit: 'años',
          onChanged: (v) => setState(() => age = v),
        ),
        3 => _NumberWheel(
          key: ValueKey('height'),
          value: height,
          min: 100,
          max: 250,
          unit: 'cm',
          onChanged: (v) => setState(() => height = v),
        ),
        4 => _WeightPicker(
          value: weight,
          onChanged: (v) => setState(() => weight = v),
        ),
        5 => _WeightPicker(
          value: targetWeight,
          onChanged: (v) => setState(() {
            _targetWeightEdited = true;
            targetWeight = v;
          }),
          delta: targetWeight - weight,
        ),
        _ => _DaysPicker(
          value: days,
          onChanged: (v) => setState(() => days = v),
        ),
      },
      footer: _PrimaryButton(
        label: i == 6 ? 'Comenzar a entrenar' : 'Continuar',
        onPressed: i == 6 && days == null ? null : _continue,
      ),
    );
  }
}

GainsPalette _p(BuildContext context) =>
    Theme.of(context).extension<GainsPalette>() ??
    (Theme.of(context).brightness == Brightness.dark
        ? GainsPalette.dark
        : GainsPalette.light);

TextStyle _heading(BuildContext context) => TextStyle(
  fontFamily: 'DM Sans',
  color: _p(context).text,
  fontSize: 28,
  height: 34 / 28,
  letterSpacing: -1,
  fontWeight: FontWeight.w600,
);
TextStyle _bodyText(BuildContext context) => TextStyle(
  fontFamily: 'DM Sans',
  color: _p(context).secondary,
  fontSize: 15,
  height: 20 / 15,
);
TextStyle _metric(BuildContext context) => TextStyle(
  fontFamily: 'Space Mono',
  color: _p(context).text,
  fontWeight: FontWeight.w700,
  decoration: TextDecoration.none,
);

ColorFilter? _logoColorFilter(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? ColorFilter.matrix([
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
      ])
    : null;

class _ResponsivePage extends StatelessWidget {
  const _ResponsivePage({
    required this.header,
    required this.center,
    required this.footer,
  });
  final Widget header, center, footer;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 56, 20, 28),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(0, constraints.maxHeight - 84),
        ),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: center),
                ),
              ),
              footer,
            ],
          ),
        ),
      ),
    ),
  );
}

class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader({required this.progress, this.onBack, this.onSkip});
  final double progress;
  final VoidCallback? onBack, onSkip;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        onBack == null
            ? SizedBox(width: 40)
            : Semantics(
                label: 'Volver',
                button: true,
                child: InkWell(
                  onTap: onBack,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _p(context).elevated,
                      border: Border.all(color: _p(context).border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedArrowLeft01,
                        size: 20,
                        color: _p(context).text,
                      ),
                    ),
                  ),
                ),
              ),
        Flexible(
          child: Container(
            width: 180,
            height: 4,
            decoration: BoxDecoration(
              color: _p(context).elevated,
              borderRadius: BorderRadius.circular(99),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  color: _p(context).primary,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
        ),
        onSkip == null
            ? SizedBox(width: 40)
            : TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  foregroundColor: _p(context).secondary,
                  padding: EdgeInsets.zero,
                  minimumSize: Size(48, 40),
                ),
                child: Text('Omitir', style: TextStyle(fontSize: 14)),
              ),
      ],
    ),
  );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final p = _p(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: p.elevated,
          disabledForegroundColor: isDark ? p.secondary : p.muted,
          elevation: onPressed == null ? 0 : 3,
          shadowColor: p.text.withValues(alpha: .12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: onPressed == null
                ? BorderSide(color: p.border)
                : BorderSide.none,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) => Center(
    child: Transform.translate(
      offset: Offset(0, -24),
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          color: _p(context).background,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .25),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              left: -70,
              top: -150,
              child: Transform.rotate(
                angle: math.pi / 4,
                child: Container(
                  width: 12,
                  height: 400,
                  color: Color(0xffffd700),
                ),
              ),
            ),
            Positioned(
              left: -58,
              top: -150,
              child: Transform.rotate(
                angle: math.pi / 4,
                child: Container(
                  width: 6,
                  height: 400,
                  color: Color(0xffffd700),
                ),
              ),
            ),
            const Center(child: GainsSplashLogo()),
          ],
        ),
      ),
    ),
  );
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.onNext});
  final VoidCallback onNext;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: IntrinsicHeight(
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: math.min(603, constraints.maxHeight * .72),
                child: Image.asset(
                  'assets/figma/welcome.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.topCenter,
                ),
              ),
              Positioned(
                top: constraints.maxHeight * .48,
                left: 0,
                right: 0,
                height: 200,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        _p(context).background.withValues(alpha: 0),
                        _p(context).background,
                      ],
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Spacer(),
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, 12, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _p(context).elevated,
                            border: Border.all(color: _p(context).border),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                'assets/figma/logo_welcome.svg',
                                width: 20,
                                height: 20,
                                colorFilter: _logoColorFilter(context),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'GAINS',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.4,
                                  color: _p(context).text,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Entrena con precisión.',
                          style: _heading(context),
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Registra tus cargas, supera tus marcas y sigue tu progreso sin distracciones.',
                          style: _bodyText(context),
                        ),
                        SizedBox(height: 36),
                        _PrimaryButton(label: 'Empezar', onPressed: onNext),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _TourHero extends StatelessWidget {
  const _TourHero({required this.index});
  final int index;
  @override
  Widget build(BuildContext context) => Container(
    height: 290,
    width: double.infinity,
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _p(context).card,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: _p(context).border),
      boxShadow: [
        BoxShadow(
          color: _p(context).text.withValues(alpha: .06),
          blurRadius: 16,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Center(
      child: switch (index) {
        0 => _TourBarbell(),
        1 => _TourRecord(),
        _ => _TourOffline(),
      },
    ),
  );
}

class _TourBarbell extends StatelessWidget {
  const _TourBarbell();
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        height: 152,
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _p(context).background,
          border: Border.all(color: _p(context).border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _p(context).elevated,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Barra 20 kg',
                    style: TextStyle(
                      color: _p(context).secondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '30.0 kg por lado',
                        style: _metric(
                          context,
                        ).copyWith(fontSize: 11, color: _p(context).secondary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: CustomPaint(
                painter: _BarbellPainter(_p(context)),
                child: SizedBox(width: double.infinity),
              ),
            ),
            Text(
              'Total: 80.0 kg',
              style: _metric(context).copyWith(fontSize: 16),
            ),
          ],
        ),
      ),
      SizedBox(height: 14),
      Row(
        children: [
          for (final (i, label) in const [
            '+20',
            '+10',
            '+5',
            '+2.5',
            '+1.25',
            '−',
          ].indexed) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: label == '−'
                      ? _p(context).card
                      : _p(context).elevated,
                  border: Border.all(color: _p(context).border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _p(context).secondary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ],
  );
}

class _BarbellPainter extends CustomPainter {
  const _BarbellPainter(this.palette);
  final GainsPalette palette;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = palette.muted
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    canvas.drawLine(Offset(14, y), Offset(size.width - 14, y), paint);
    for (final x in [size.width * .25, size.width * .75]) {
      final plate = Paint()..color = palette.primary;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: 14, height: 70),
          Radius.circular(3),
        ),
        plate,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x + (x < size.width / 2 ? -14 : 14), y),
            width: 9,
            height: 42,
          ),
          Radius.circular(3),
        ),
        plate,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TourRecord extends StatelessWidget {
  const _TourRecord();
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = _p(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? Color(0xff392815) : Color(0xfffff7ed),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? palette.gold.withValues(alpha: .6) : Color(0xffea580c),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '★ NUEVO RÉCORD PERSONAL',
                style: _metric(context).copyWith(
                  fontSize: 10,
                  color: isDark ? palette.gold : Color(0xffc75b00),
                ),
              ),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Jalón al pecho',
                        style: TextStyle(
                          color: palette.text,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        '45.0 kg',
                        style: _metric(
                          context,
                        ).copyWith(fontSize: 18, color: palette.gold),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                'Previo: 40.0 kg × 10  ·  +5.0 kg superado',
                style: TextStyle(fontSize: 12, color: palette.secondary),
              ),
            ],
          ),
        ),
        SizedBox(height: 18),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            key: const ValueKey('tour-record-row'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '1',
                style: TextStyle(
                  color: palette.secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '40 kg × 10',
                style: TextStyle(
                  color: isDark ? palette.secondary : palette.muted,
                  decoration: TextDecoration.lineThrough,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              _recordCell(context, '45.0'),
              const SizedBox(width: 8),
              _recordCell(context, '10'),
              const SizedBox(width: 8),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Color(0xff059669),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedTick01,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _recordCell(BuildContext context, String s) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: _p(context).background,
      border: Border.all(color: _p(context).border),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      s,
      maxLines: 1,
      style: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: _p(context).text,
        decoration: TextDecoration.none,
      ),
    ),
  );
}

class _TourOffline extends StatelessWidget {
  const _TourOffline();
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: _p(context).primary.withValues(alpha: .15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '100% OFFLINE · SIN CUENTA',
          style: TextStyle(
            color: _p(context).primary,
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
        ),
      ),
      SizedBox(height: 14),
      SizedBox(
        width: 246,
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: List.generate(
            21,
            (i) => Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: {0, 2, 3, 5, 7, 8, 10, 12, 14, 16, 17, 18}.contains(i)
                    ? _p(context).primary
                    : _p(context).elevated,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ),
      SizedBox(height: 14),
      Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _p(context).elevated,
          border: Border.all(color: _p(context).border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('32,450 kg', style: _metric(context).copyWith(fontSize: 14)),
              SizedBox(width: 12),
              Text(
                '· 4 DÍAS RACHA',
                style: TextStyle(
                  fontSize: 11,
                  color: _p(context).gold,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _AvatarPicker extends StatelessWidget {
  const _AvatarPicker({required this.selected, required this.onChanged});
  final String selected;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Row(
    children: ['Masculino', 'Femenino'].map((value) {
      final active = value == selected;
      return Expanded(
        child: Padding(
          padding: EdgeInsets.only(
            left: value == 'Femenino' ? 6 : 0,
            right: value == 'Masculino' ? 6 : 0,
          ),
          child: Semantics(
            button: true,
            selected: active,
            label: 'Avatar $value',
            child: InkWell(
              onTap: () => onChanged(value),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 386,
                decoration: BoxDecoration(
                  color: _p(context).card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: active ? _p(context).primary : _p(context).border,
                    width: active ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _p(context).text.withValues(alpha: .04),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(10, 38, 10, 48),
                        child: Opacity(
                          opacity: active ? 1 : .45,
                          child: Image.asset(
                            value == 'Masculino'
                                ? 'assets/figma/avatar_male.png'
                                : 'assets/figma/avatar_female.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: active
                              ? _p(context).primary
                              : _p(context).elevated,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: active
                                ? _p(context).primary
                                : _p(context).border,
                          ),
                        ),
                        child: active
                            ? HugeIcon(
                                icon: HugeIcons.strokeRoundedTick01,
                                color: Colors.white,
                                size: 16,
                              )
                            : null,
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 18,
                      child: Text(
                        value,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: active
                              ? _p(context).text
                              : (Theme.of(context).brightness == Brightness.dark
                                  ? _p(context).secondary
                                  : _p(context).muted),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }).toList(),
  );
}

class _NumberWheel extends StatefulWidget {
  const _NumberWheel({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.onChanged,
  });
  final int value, min, max;
  final String unit;
  final ValueChanged<int> onChanged;
  @override
  State<_NumberWheel> createState() => _NumberWheelState();
}

class _NumberWheelState extends State<_NumberWheel> {
  late FixedExtentScrollController controller;
  @override
  void initState() {
    super.initState();
    controller = FixedExtentScrollController(
      initialItem: widget.value - widget.min,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 250,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 66,
          decoration: BoxDecoration(
            color: _p(context).card,
            border: Border.all(color: _p(context).primary, width: 1.5),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _p(context).text.withValues(alpha: .05),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
        ),
        ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: 54,
          physics: FixedExtentScrollPhysics(),
          diameterRatio: 2.5,
          onSelectedItemChanged: (i) => widget.onChanged(i + widget.min),
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: widget.max - widget.min + 1,
            builder: (context, i) {
              final v = i + widget.min;
              final distance = (v - widget.value).abs();
              return GestureDetector(
                onTap: () => controller.animateToItem(
                  i,
                  duration: Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$v',
                        style: _metric(context).copyWith(
                          fontSize: distance == 0
                              ? 36
                              : distance == 1
                              ? 22
                              : 16,
                          color: distance == 0
                              ? _p(context).text
                              : Theme.of(context).brightness == Brightness.dark
                              ? (distance == 1
                                  ? _p(context).secondary
                                  : _p(context).secondary.withValues(alpha: .72))
                              : (distance == 1
                                  ? _p(context).secondary
                                  : _p(context).muted),
                        ),
                      ),
                      if (distance == 0) ...[
                        SizedBox(width: 8),
                        Text(
                          widget.unit,
                          style: TextStyle(
                            fontSize: 14,
                            color: _p(context).secondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _WeightPicker extends StatelessWidget {
  const _WeightPicker({
    required this.value,
    required this.onChanged,
    this.delta,
  });
  final double value;
  final ValueChanged<double> onChanged;
  final double? delta;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value.toStringAsFixed(1),
            style: _metric(context).copyWith(fontSize: 44, height: 1.2),
          ),
          SizedBox(width: 10),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _p(context).elevated,
              border: Border.all(color: _p(context).border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'KG',
              style: TextStyle(
                color: _p(context).secondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      if (delta != null) ...[
        SizedBox(height: 16),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _p(context).primary.withValues(alpha: .15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            () {
              final normalized = delta!.abs() < 0.05 ? 0.0 : delta!;
              return '${normalized > 0 ? '+' : ''}${normalized.toStringAsFixed(1)} kg respecto a tu peso actual';
            }(),
            style: TextStyle(
              color: _p(context).primary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
      SizedBox(height: 20),
      Semantics(
        label: 'Peso en kilogramos',
        value: '${value.toStringAsFixed(1)} kg',
        increasedValue: '${(value + .1).clamp(30, 300).toStringAsFixed(1)} kg',
        decreasedValue: '${(value - .1).clamp(30, 300).toStringAsFixed(1)} kg',
        onIncrease: () => onChanged((value + .1).clamp(30, 300)),
        onDecrease: () => onChanged((value - .1).clamp(30, 300)),
        child: Focus(
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent &&
                (event.logicalKey == LogicalKeyboardKey.arrowRight ||
                    event.logicalKey == LogicalKeyboardKey.arrowUp)) {
              onChanged((value + .1).clamp(30, 300));
              return KeyEventResult.handled;
            }
            if (event is KeyDownEvent &&
                (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
                    event.logicalKey == LogicalKeyboardKey.arrowDown)) {
              onChanged((value - .1).clamp(30, 300));
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: Container(
            height: 116,
            decoration: BoxDecoration(
              color: _p(context).card,
              border: Border.all(color: _p(context).border),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _p(context).text.withValues(alpha: .04),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Expanded(
                  child: GestureDetector(
                    key: ValueKey('weight-ruler'),
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragUpdate: (details) => onChanged(
                      (value - details.delta.dx / 40).clamp(30.0, 300.0),
                    ),
                    child: CustomPaint(
                      painter: _RulerPainter(
                        value,
                        _p(context),
                        isDark: Theme.of(context).brightness == Brightness.dark,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(10, 0, 10, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      5,
                      (i) => Text(
                        '${value.round() + i - 2}',
                        style: _metric(context).copyWith(
                          fontSize: 11,
                          color: i == 2
                              ? _p(context).primary
                              : (Theme.of(context).brightness == Brightness.dark
                                  ? _p(context).secondary
                                  : _p(context).muted),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class _RulerPainter extends CustomPainter {
  const _RulerPainter(this.value, this.palette, {required this.isDark});
  final GainsPalette palette;
  final double value;
  final bool isDark;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;
    final delta = value - value.round();
    final majorColor = palette.secondary;
    final minorColor = isDark
        ? palette.secondary.withValues(alpha: .45)
        : palette.muted;
    final p = Paint()..strokeCap = StrokeCap.round;
    for (int i = -10; i <= 10; i++) {
      final x = center + (i / 5 - delta) * (size.width / 4);
      if (x < 14 || x > size.width - 14) continue;
      final major = i % 5 == 0;
      p.color = major ? majorColor : minorColor;
      p.strokeWidth = major ? 2 : 1.5;
      canvas.drawLine(Offset(x, major ? 22 : 39), Offset(x, 55), p);
    }
    p.color = palette.primary;
    p.strokeWidth = 3;
    canvas.drawLine(Offset(center, 15), Offset(center, 60), p);
  }

  @override
  bool shouldRepaint(covariant _RulerPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.palette != palette ||
      oldDelegate.isDark != isDark;
}

class _DaysPicker extends StatelessWidget {
  const _DaysPicker({required this.value, required this.onChanged});
  final int? value;
  final ValueChanged<int> onChanged;

  static String _descriptionFor(int days) => switch (days) {
    1 => 'Ideal para crear el hábito semanal con sesiones completas sin presión.',
    2 => 'Buen equilibrio para rutinas Full Body con amplio tiempo de recuperación.',
    3 => 'Frecuencia clásica para progresar con fuerza y recuperación constante.',
    4 => 'Ritmo equilibrado para rutinas divididas como Upper / Lower.',
    5 => 'Volumen alto para trabajar cada grupo muscular con mayor detalle.',
    6 => 'Enfoque avanzado con alta frecuencia y sesiones bien distribuidas.',
    _ => 'Actividad diaria: combina fuerza con días de movilidad o cardio ligero.',
  };

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final row in [
        [1, 2, 3, 4],
        [5, 6, 7],
      ]) ...[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row
              .map(
                (day) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: 5),
                  child: Semantics(
                    button: true,
                    selected: day == value,
                    label: '$day ${day == 1 ? 'día' : 'días'} por semana',
                    child: InkWell(
                      onTap: () => onChanged(day),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: math.min(
                          76,
                          (MediaQuery.sizeOf(context).width - 100) / 4,
                        ),
                        height: 76,
                        decoration: BoxDecoration(
                          color: day == value
                              ? _p(context).primary
                              : _p(context).card,
                          border: Border.all(
                            color: day == value
                                ? _p(context).primary
                                : _p(context).border,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: _p(context).text.withValues(alpha: .06),
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$day',
                              style: _metric(context).copyWith(
                                color: day == value
                                    ? Colors.white
                                    : _p(context).text,
                                fontSize: 22,
                              ),
                            ),
                            Text(
                              day == 1 ? 'día' : 'días',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: day == value
                                    ? Colors.white
                                    : _p(context).secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        SizedBox(height: 16),
      ],
      Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _p(context).elevated,
          border: Border.all(color: _p(context).border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: value == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Elige cuántos días entrenarás por semana',
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _p(context).text,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Selecciona una opción de 1 a 7 días. Podrás cambiarla cuando quieras en Ajustes.',
                    style: TextStyle(
                      color: _p(context).secondary,
                      fontSize: 14,
                      height: 18 / 14,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$value ${value == 1 ? 'día' : 'días'} por semana',
                    style: _metric(context).copyWith(fontSize: 16),
                  ),
                  SizedBox(height: 4),
                  Text(
                    _descriptionFor(value!),
                    style: TextStyle(
                      color: _p(context).secondary,
                      fontSize: 14,
                      height: 18 / 14,
                    ),
                  ),
                ],
              ),
      ),
    ],
  );
}
