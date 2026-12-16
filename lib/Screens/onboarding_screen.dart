// FRONTEND 1 – Intro slides shown before the login, with Skip.
import "dart:async";

import "package:material_ui/material_ui.dart";

import "../navigation.dart";
import "../theme.dart";
import "../widgets/figma.dart";

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _slides = [
    (
      Photos.camelPyramids,
      "Welcome to Rihla",
      "Explore Egypt!",
      "Every destination tells a story. 25 places across Cairo, Giza, Alexandria, Luxor and Aswan.",
    ),
    (
      Photos.muizzNight,
      "Feel the streets",
      "Walk Al-Muizz at night",
      "Medieval mosques, lanterns and the smell of fresh bread in Old Cairo.",
    ),
    (
      Photos.tanoura,
      "Travel safely",
      "Help is one tap away",
      "Enjoy the Tanoura, the souks and the Nile, and reach the Tourist Police on 126 any time.",
    ),
  ];

  final _pages = PageController();
  int _page = 0;
  Timer? _auto;

  @override
  void initState() {
    super.initState();
    // Move to the next slide by itself every 6 seconds.
    _auto = Timer.periodic(const Duration(seconds: 6), (_) {
      if (_page < _slides.length - 1) _next();
    });
  }

  @override
  void dispose() {
    _auto?.cancel();
    _pages.dispose();
    super.dispose();
  }

  void _next() => _pages.nextPage(
    duration: const Duration(milliseconds: 450),
    curve: Curves.easeOut,
  );

  void _finish() => introSeen.value = true;

  @override
  Widget build(BuildContext context) {
    final last = _page == _slides.length - 1;
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pages,
            itemCount: _slides.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) {
              final s = _slides[i];
              return Stack(
                fit: StackFit.expand,
                children: [
                  // Slow zoom makes the photo feel alive.
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 1, end: 1.12),
                    duration: const Duration(seconds: 8),
                    builder: (_, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: NetPhoto(
                      s.$1.url,
                      fallback: const Color(0xFF7A4A3C),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: MediaQuery.paddingOf(context).top + 64,
                    child: Text(
                      "Photo: ${s.$1.credit}",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 9,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Container(
                          height: 290,
                          padding: const EdgeInsets.fromLTRB(28, 30, 28, 0),
                          decoration: const BoxDecoration(
                            color: AppColors.mint,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(34),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.$2.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  letterSpacing: 1.4,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                s.$3,
                                style: serif(size: 30, weight: FontWeight.w700),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                s.$4,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.55,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton.tonal(
                  onPressed: _finish,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.ink,
                    minimumSize: const Size(72, 40),
                  ),
                  child: const Text("Skip"),
                ),
              ),
            ),
          ),
          // Dots and button sit inside the (centred) card on big screens.
          Positioned(
            left: 0,
            right: 0,
            bottom: 34,
            child: Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Row(
                    children: [
                      for (var i = 0; i < _slides.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 6),
                          width: i == _page ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page
                                ? AppColors.ink
                                : const Color(0xFF8FBDB5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      const Spacer(),
                      SizedBox(
                        width: 150,
                        child: FilledButton(
                          onPressed: last ? _finish : _next,
                          child: Text(last ? "Get started" : "Next"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
