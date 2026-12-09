import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/cyber_colors.dart';
import '../../../core/utils/idr_formatter.dart';

class Cyber3dObjectSpec {
  const Cyber3dObjectSpec({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.priceIdr,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String label;
  final String subtitle;
  final int priceIdr;
  final IconData icon;
  final Color accentColor;
}

class Cyber3dPlazaHero extends StatefulWidget {
  const Cyber3dPlazaHero({
    super.key,
    required this.campusName,
    required this.canteenName,
    required this.onSelectCampus,
    required this.onSelectCanteen,
    this.lowPowerMode = false,
  });

  final String campusName;
  final String canteenName;
  final VoidCallback onSelectCampus;
  final VoidCallback onSelectCanteen;
  final bool lowPowerMode;

  static const List<Cyber3dObjectSpec> foodObjects = [
    Cyber3dObjectSpec(
      id: 'burger',
      label: 'PLASMA BURGER',
      subtitle: '3D Object • Grill Lab',
      priceIdr: 35000,
      icon: Icons.lunch_dining,
      accentColor: CyberColors.neonOrange,
    ),
    Cyber3dObjectSpec(
      id: 'ramen',
      label: 'CYBER RAMEN',
      subtitle: '3D Object • Neo-Noodle',
      priceIdr: 28000,
      icon: Icons.ramen_dining,
      accentColor: CyberColors.cyberRed,
    ),
    Cyber3dObjectSpec(
      id: 'pizza',
      label: 'GRID PIZZA',
      subtitle: '3D Object • Slice Bay',
      priceIdr: 32000,
      icon: Icons.local_pizza,
      accentColor: CyberColors.electricCyan,
    ),
    Cyber3dObjectSpec(
      id: 'coffee',
      label: 'VOLT ESPRESSO',
      subtitle: '3D Object • Synth Bar',
      priceIdr: 18000,
      icon: Icons.local_cafe,
      accentColor: CyberColors.cyberBlue,
    ),
    Cyber3dObjectSpec(
      id: 'dessert',
      label: 'NEON MOCHI',
      subtitle: '3D Object • Sweet Core',
      priceIdr: 16000,
      icon: Icons.icecream,
      accentColor: CyberColors.cyberPurple,
    ),
    Cyber3dObjectSpec(
      id: 'tray',
      label: 'COMBO TRAY',
      subtitle: '3D Object • Full Deck',
      priceIdr: 45000,
      icon: Icons.takeout_dining,
      accentColor: CyberColors.electricCyan,
    ),
  ];

  @override
  State<Cyber3dPlazaHero> createState() => _Cyber3dPlazaHeroState();
}

class _Cyber3dPlazaHeroState extends State<Cyber3dPlazaHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientCtrl;
  int _selectedIndex = 0;
  double _rotX = -0.14;
  double _rotY = 0.22;
  double _scrollParallax = 0;

  @override
  void initState() {
    super.initState();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _rotY = (_rotY + details.delta.dx * 0.012).clamp(-0.95, 0.95);
      _rotX = (_rotX - details.delta.dy * 0.010).clamp(-0.65, 0.65);
    });
  }

  void _onPanEnd(DragEndDetails _) {
    setState(() {
      _rotX = -0.14;
      _rotY = 0.22;
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) || widget.lowPowerMode;
    final activeSpec = Cyber3dPlazaHero.foodObjects[_selectedIndex];

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis == Axis.vertical) {
          final next = notification.metrics.pixels.clamp(0.0, 240.0);
          if ((next - _scrollParallax).abs() > 1.0) {
            setState(() => _scrollParallax = next);
          }
        }
        return false;
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: CyberColors.secondaryBlack,
          border: Border.all(
            color: CyberColors.electricCyan.withValues(alpha: 0.3),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Layer 1: Deep cyberpunk city & reflective floor
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _ambientCtrl,
                  builder: (context, _) {
                    final t = reduceMotion ? 0.0 : _ambientCtrl.value;
                    return CustomPaint(
                      painter: _PlazaBackdropPainter(
                        phase: t,
                        parallax: _scrollParallax,
                        accent: activeSpec.accentColor,
                        lowPower: reduceMotion,
                      ),
                    );
                  },
                ),
              ),
            ),

            // Layer 2: Content, holographic billboards, interactive 3D food stage & CTAs
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Campus & Canteen selector pills
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _SelectorChip(
                        icon: Icons.account_balance,
                        label: widget.campusName,
                        color: CyberColors.electricCyan,
                        onTap: widget.onSelectCampus,
                      ),
                      _SelectorChip(
                        icon: Icons.storefront,
                        label: widget.canteenName,
                        color: CyberColors.neonOrange,
                        onTap: widget.onSelectCanteen,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Angled holographic food billboard banner
                  Transform(
                    alignment: Alignment.centerLeft,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(reduceMotion ? 0 : -0.06),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: CyberColors.cyberBlue.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: CyberColors.electricCyan.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.sensors,
                            size: 15,
                            color: CyberColors.electricCyan,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'HOLO-BILLBOARD // PROMO KAMPUS HARI INI',
                            style: TextStyle(
                              color: CyberColors.primaryText,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),
                  Text(
                    'FUEL YOUR DAY.',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'YOUR CAMPUS. YOUR FOOD. YOUR UNIVERSE.',
                    style: TextStyle(
                      color: CyberColors.neonOrange,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Touch-responsive pseudo-3D object + floating food mascots + floor reflection
                  GestureDetector(
                    onPanUpdate: reduceMotion ? null : _onPanUpdate,
                    onPanEnd: reduceMotion ? null : _onPanEnd,
                    child: AnimatedBuilder(
                      animation: _ambientCtrl,
                      builder: (context, _) {
                        final bob = reduceMotion
                            ? 0.0
                            : math.sin(_ambientCtrl.value * math.pi * 2) * 7.0;

                        return Column(
                          children: [
                            SizedBox(
                              height: 168,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _FoodMascotBadge(
                                    label: 'BOT-CHEF',
                                    color: CyberColors.cyberBlue,
                                    bobOffset: -bob * 0.7,
                                  ),
                                  Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.0016)
                                      ..translateByDouble(0.0, bob, 0.0, 1.0)
                                      ..rotateX(_rotX)
                                      ..rotateY(_rotY),
                                    child: Container(
                                      width: 148,
                                      height: 148,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: [
                                            activeSpec.accentColor.withValues(
                                              alpha: 0.34,
                                            ),
                                            CyberColors.midnightBlack
                                                .withValues(alpha: 0.92),
                                          ],
                                        ),
                                        border: Border.all(
                                          color: activeSpec.accentColor,
                                          width: 1.8,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: activeSpec.accentColor
                                                .withValues(alpha: 0.42),
                                            blurRadius: 22,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            activeSpec.icon,
                                            size: 46,
                                            color: activeSpec.accentColor,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            activeSpec.label,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              color: CyberColors.primaryText,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            IdrFormatter.format(
                                              activeSpec.priceIdr,
                                            ),
                                            style: const TextStyle(
                                              color: CyberColors.neonOrange,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  _FoodMascotBadge(
                                    label: 'MISO-KIT',
                                    color: CyberColors.cyberRed,
                                    bobOffset: bob * 0.7,
                                  ),
                                ],
                              ),
                            ),
                            // Reflective deck glow strip beneath the 3D object
                            Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.002)
                                ..rotateX(1.05)
                                ..scaleByDouble(1.0, 0.35, 1.0, 1.0),
                              child: Container(
                                height: 22,
                                width: 170,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      activeSpec.accentColor.withValues(
                                        alpha: 0.35,
                                      ),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      'Usap untuk memutar objek 3D • Pilih model di bawah',
                      style: TextStyle(
                        color: CyberColors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 6 required 3D food model selector pills (Burger, Ramen, Pizza, Coffee, Dessert, Tray)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(
                        Cyber3dPlazaHero.foodObjects.length,
                        (index) {
                          final item = Cyber3dPlazaHero.foodObjects[index];
                          final selected = index == _selectedIndex;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              selected: selected,
                              label: Text(item.label),
                              selectedColor: CyberColors.cyberRed.withValues(
                                alpha: 0.28,
                              ),
                              backgroundColor: CyberColors.elevatedSurface,
                              side: BorderSide(
                                color: selected
                                    ? CyberColors.cyberRed
                                    : CyberColors.borderGlow,
                              ),
                              labelStyle: TextStyle(
                                color: selected
                                    ? CyberColors.primaryText
                                    : CyberColors.secondaryText,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedIndex = index),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Required primary and secondary CTAs
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () => context.go('/customer/explore'),
                          child: const Text('EXPLORE MENU'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(48, 50),
                            side: const BorderSide(
                              color: CyberColors.electricCyan,
                            ),
                            foregroundColor: CyberColors.electricCyan,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: widget.onSelectCanteen,
                          child: const Text('DISCOVER CANTEENS'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectorChip extends StatelessWidget {
  const _SelectorChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: CyberColors.midnightBlack.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.55)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: CyberColors.primaryText,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 3),
            Icon(Icons.expand_more, size: 14, color: color),
          ],
        ),
      ),
    );
  }
}

class _FoodMascotBadge extends StatelessWidget {
  const _FoodMascotBadge({
    required this.label,
    required this.color,
    required this.bobOffset,
  });

  final String label;
  final Color color;
  final double bobOffset;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, bobOffset),
      child: Container(
        width: 54,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: CyberColors.midnightBlack.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.65)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.smart_toy_outlined, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlazaBackdropPainter extends CustomPainter {
  _PlazaBackdropPainter({
    required this.phase,
    required this.parallax,
    required this.accent,
    required this.lowPower,
  });

  final double phase;
  final double parallax;
  final Color accent;
  final bool lowPower;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF070B14),
          CyberColors.midnightBlack,
          Color(0xFF120814),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Distant futuristic towers with parallax offset
    final towerShift = -parallax * 0.25;
    final towerPaint = Paint()..color = const Color(0xFF0E1524);
    final towerWidths = [34.0, 48.0, 28.0, 52.0, 38.0, 44.0];
    double xCursor = 12 + towerShift;
    final horizonY = size.height * 0.66;

    for (int i = 0; i < towerWidths.length; i++) {
      final w = towerWidths[i];
      final h = 75.0 + (i % 3) * 34.0;
      canvas.drawRect(Rect.fromLTWH(xCursor, horizonY - h, w, h), towerPaint);
      final neonStripe = Paint()
        ..color = (i.isEven ? CyberColors.electricCyan : CyberColors.cyberRed)
            .withValues(alpha: 0.35);
      canvas.drawLine(
        Offset(xCursor + 4, horizonY - h + 10),
        Offset(xCursor + 4, horizonY - 8),
        neonStripe,
      );
      xCursor += w + 18;
    }

    // Reflective digital floor & perspective grid
    final floorRect = Rect.fromLTWH(
      0,
      horizonY,
      size.width,
      size.height - horizonY,
    );
    final floorGrad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        accent.withValues(alpha: 0.16),
        CyberColors.cyberBlue.withValues(alpha: 0.08),
        CyberColors.midnightBlack,
      ],
    ).createShader(floorRect);
    canvas.drawRect(floorRect, Paint()..shader = floorGrad);

    final gridPaint = Paint()
      ..color = CyberColors.electricCyan.withValues(alpha: 0.14)
      ..strokeWidth = 1;

    for (int i = -6; i <= 6; i++) {
      final topX = size.width * 0.5 + i * 18;
      final botX = size.width * 0.5 + i * 54;
      canvas.drawLine(
        Offset(topX, horizonY),
        Offset(botX, size.height),
        gridPaint,
      );
    }

    // Atmospheric particles
    if (!lowPower) {
      final rand = math.Random(99);
      for (int i = 0; i < 18; i++) {
        final px = rand.nextDouble() * size.width;
        final baseY = rand.nextDouble() * size.height * 0.85;
        final dy = math.sin((phase * math.pi * 2) + i) * 8;
        final pPaint = Paint()
          ..color =
              (i % 3 == 0 ? CyberColors.neonOrange : CyberColors.electricCyan)
                  .withValues(alpha: 0.45);
        canvas.drawCircle(
          Offset(px, (baseY + dy).clamp(8, size.height - 8)),
          1.6,
          pPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PlazaBackdropPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.parallax != parallax ||
      oldDelegate.accent != accent ||
      oldDelegate.lowPower != lowPower;
}
