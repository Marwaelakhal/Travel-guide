// The opening animation: the Rihla medallion pops in on deep teal, a gold
// ring ripples out, the name rises up, then everything fades into the app.
import "dart:math" as math;

import "package:material_ui/material_ui.dart";

import "../theme.dart";

/// Turned off in tests so they start straight in the app.
bool showSplash = true;

/// Shows the opening animation once, then [child] (the app).
class SplashGate extends StatefulWidget {
  final Widget child;
  const SplashGate({super.key, required this.child});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  late bool _splash = showSplash;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 650),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeInCubic,
    transitionBuilder: (child, a) => FadeTransition(
      opacity: a,
      child: ScaleTransition(
        scale: Tween(begin: 1.04, end: 1.0).animate(a),
        child: child,
      ),
    ),
    child: _splash
        ? SplashScreen(onDone: () => setState(() => _splash = false))
        : KeyedSubtree(key: const ValueKey("app"), child: widget.child),
  );
}

class SplashScreen extends StatefulWidget {
  final VoidCallback onDone;
  const SplashScreen({super.key, required this.onDone});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2300),
  );

  // Pieces of the timeline (0 → 1 over 2.3 s).
  late final _logoIn = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.38, curve: Curves.elasticOut),
  );
  late final _logoFade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.15, curve: Curves.easeOut),
  );
  late final _ring = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.18, 0.75, curve: Curves.easeOutCubic),
  );
  late final _name = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.32, 0.6, curve: Curves.easeOutCubic),
  );
  late final _tagline = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.5, 0.78, curve: Curves.easeOut),
  );
  late final _shine = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.55, 0.9, curve: Curves.easeInOut),
  );

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logo = math.min(150.0, size.shortestSide * 0.36);
    return Material(
      key: const ValueKey("splash"),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            radius: 1.1,
            colors: [Color(0xFF17827A), Color(0xFF0F5F59), Color(0xFF0A3F3C)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: logo * 2,
                  height: logo * 2,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Gold ripple behind the medallion.
                      for (final delay in const [0.0, 0.25])
                        _Ripple(
                          t: ((_ring.value - delay) / (1 - delay)).clamp(0, 1),
                          size: logo,
                        ),
                      // Soft glow.
                      Container(
                        width: logo * 1.25,
                        height: logo * 1.25,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.gold.withValues(
                                alpha: 0.28 * _logoFade.value,
                              ),
                              blurRadius: 60,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      Opacity(
                        opacity: _logoFade.value,
                        child: Transform.scale(
                          scale: 0.55 + 0.45 * _logoIn.value,
                          child: _Shine(
                            t: _shine.value,
                            child: Image.asset(
                              "assets/brand/medallion.png",
                              width: logo,
                              height: logo,
                              semanticLabel: "Rihla",
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Opacity(
                  opacity: _name.value,
                  child: Transform.translate(
                    offset: Offset(0, 24 * (1 - _name.value)),
                    child: Text(
                      "RIHLA",
                      style: serif(
                        size: 44,
                        weight: FontWeight.w700,
                        color: const Color(0xFFF7EBD3),
                      ).copyWith(letterSpacing: 10 + 6 * (1 - _name.value)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Opacity(
                  opacity: _tagline.value,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _line(_tagline.value),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          "DISCOVER EGYPT",
                          style: TextStyle(
                            color: AppColors.gold,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 4,
                          ),
                        ),
                      ),
                      _line(_tagline.value),
                    ],
                  ),
                ),
                SizedBox(height: logo * 0.5),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(double t) => Container(
    width: 34 * t,
    height: 1.5,
    color: AppColors.gold.withValues(alpha: 0.8),
  );
}

/// A gold ring that grows and fades.
class _Ripple extends StatelessWidget {
  final double t;
  final double size;
  const _Ripple({required this.t, required this.size});

  @override
  Widget build(BuildContext context) {
    if (t <= 0 || t >= 1) return const SizedBox.shrink();
    final d = size * (1 + t * 0.95);
    return Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.55 * (1 - t)),
          width: 2,
        ),
      ),
    );
  }
}

/// A light sweep across the medallion.
class _Shine extends StatelessWidget {
  final double t;
  final Widget child;
  const _Shine({required this.t, required this.child});

  @override
  Widget build(BuildContext context) {
    if (t <= 0 || t >= 1) return child;
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (r) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0),
        ],
        stops: [(t - 0.2).clamp(0.0, 1.0), t, (t + 0.2).clamp(0.0, 1.0)],
      ).createShader(r),
      child: child,
    );
  }
}
