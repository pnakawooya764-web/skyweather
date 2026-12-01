import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int currentPage = 0;

  // Screen colors
  static const Color screen2Color = Color(0xFF071D70);
  static const Color screen3Color = Color(0xFF080B5C);
  static const Color screen4Color = Color(0xFF21076F);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void nextPage() {
    if (currentPage < 2) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void skip() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: screen2Color,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      body: PageView(
        controller: _controller,
        onPageChanged: (index) {
          setState(() => currentPage = index);
        },
        children: [_screenTwo(), _screenThree(), _screenFour()],
      ),
    );
  }

  // SCREEN 2: REAL-TIME WEATHER UPDATES
  // No cloud icon on this screen.
  Widget _screenTwo() {
    return Container(
      color: screen2Color,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final h = constraints.maxHeight;

            return Stack(
              children: [
                Positioned(
                  left: 12,
                  right: 12,
                  top: h * 0.315,
                  child: _infoCard(
                    height: h * 0.278,
                    title: 'Real-Time\nWeather Updates',
                    description:
                        'Real-time forecasts, wherever\n'
                        'you go. Sky Weather keeps you\n'
                        'one step ahead of the storm.',
                  ),
                ),
                _bottomControls(
                  top: h * 0.665,
                  buttonText: 'Next',
                  onPressed: nextPage,
                ),
                _homeIndicator(),
              ],
            );
          },
        ),
      ),
    );
  }

  // SCREEN 3: ACCURATE FORECASTS ANYWHERE
  Widget _screenThree() {
    return Container(
      color: screen3Color,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final h = constraints.maxHeight;

            return Stack(
              children: [
                Positioned(
                  top: h * 0.15,
                  left: 4,
                  right: 4,
                  height: h * 0.255,
                  child: CustomPaint(
                    painter: SunsetCityPainter(),
                    child: const SizedBox.expand(),
                  ),
                ),
                Positioned(
                  top: h * 0.415,
                  left: 28,
                  right: 28,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(
                        Icons.cloud_queue,
                        size: 17,
                        color: Color(0xFFD8D9FF),
                      ),
                      Icon(
                        Icons.wb_cloudy_outlined,
                        size: 17,
                        color: Color(0xFFD8D9FF),
                      ),
                      Icon(
                        Icons.nightlight_round,
                        size: 16,
                        color: Color(0xFFFFD75D),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: h * 0.465,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  top: h * 0.495,
                  child: _infoCard(
                    height: h * 0.265,
                    title: 'Accurate Forecasts\nAnywhere',
                    description:
                        'Sky Weather tracks local\n'
                        'conditions to give you exact\n'
                        'current and upcoming forecasts.',
                  ),
                ),
                _bottomControls(
                  top: h * 0.825,
                  buttonText: 'Next',
                  onPressed: nextPage,
                ),
                _homeIndicator(),
              ],
            );
          },
        ),
      ),
    );
  }

  // SCREEN 4: SEVERE WEATHER ALERTS
  Widget _screenFour() {
    return Container(
      color: screen4Color,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final h = constraints.maxHeight;

            return Stack(
              children: [
                Positioned(
                  top: h * 0.105,
                  left: 30,
                  child: const _Star(size: 8),
                ),
                Positioned(
                  top: h * 0.145,
                  left: 54,
                  child: const _Star(size: 12),
                ),
                Positioned(
                  top: h * 0.125,
                  right: 38,
                  child: const _Star(size: 8),
                ),
                Positioned(
                  top: h * 0.185,
                  right: 65,
                  child: const _Star(size: 7),
                ),
                Positioned(
                  top: h * 0.235,
                  left: 75,
                  child: const _Star(size: 8),
                ),
                Positioned(
                  top: h * 0.105,
                  right: 100,
                  child: const Icon(
                    Icons.wb_sunny_outlined,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                Positioned(
                  top: h * 0.165,
                  left: 27,
                  child: const Icon(
                    Icons.wb_sunny_outlined,
                    color: Color(0xFFFFA34A),
                    size: 16,
                  ),
                ),
                Positioned(
                  top: h * 0.17,
                  left: 0,
                  right: 0,
                  child: const Center(
                    child: CustomPaint(
                      size: Size(75, 75),
                      painter: CrescentMoonPainter(),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  top: h * 0.535,
                  child: _infoCard(
                    height: h * 0.235,
                    title: 'Severe Weather\nAlerts',
                    description:
                        'Stay protected with real-time\n'
                        'severe weather notifications.',
                  ),
                ),
                Positioned(
                  top: h * 0.805,
                  left: 0,
                  right: 0,
                  child: _pageIndicators(),
                ),
                Positioned(
                  top: h * 0.845,
                  left: 12,
                  right: 12,
                  child: _gradientButton(
                    text: 'Get Started',
                    onPressed: nextPage,
                    fullWidth: true,
                  ),
                ),
                _homeIndicator(),
              ],
            );
          },
        ),
      ),
    );
  }

  // SHARED TEXT CARD
  Widget _infoCard({
    required double height,
    required String title,
    required String description,
  }) {
    return Container(
      height: height,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      decoration: BoxDecoration(
        color: const Color(0xFF302878).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF6666A4).withValues(alpha: 0.55),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.35,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              color: Color(0xFFD9D9F2),
              fontSize: 10.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  // SHARED BOTTOM CONTROLS
  Widget _bottomControls({
    required double top,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    return Positioned(
      left: 12,
      right: 12,
      top: top,
      child: Row(
        children: [
          GestureDetector(
            onTap: skip,
            child: const SizedBox(
              width: 50,
              child: Text(
                'Skip',
                style: TextStyle(color: Colors.white, fontSize: 8),
              ),
            ),
          ),
          const Spacer(),
          _pageIndicators(),
          const Spacer(),
          _gradientButton(text: buttonText, onPressed: onPressed),
        ],
      ),
    );
  }

  Widget _pageIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: currentPage == index ? 17 : 5,
          height: 4,
          decoration: BoxDecoration(
            color: currentPage == index
                ? Colors.white
                : Colors.white.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ),
    );
  }

  Widget _gradientButton({
    required String text,
    required VoidCallback onPressed,
    bool fullWidth = false,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: fullWidth ? double.infinity : null,
        height: 27,
        padding: EdgeInsets.symmetric(horizontal: fullWidth ? 20 : 17),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF9954FF), Color(0xFFEC3EAB)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _homeIndicator() {
    return Positioned(
      bottom: 4,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          width: 56,
          height: 3,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

// STAR DECORATION FOR SCREEN 4
class _Star extends StatelessWidget {
  final double size;

  const _Star({required this.size});

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.auto_awesome, size: size, color: const Color(0xFFFFECA6));
  }
}

// SUNSET CITY ILLUSTRATION FOR SCREEN 3
class SunsetCityPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(rect, Paint()..color = const Color(0xFF241018));

    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF1B1019),
          Color(0xFF8B281B),
          Color(0xFFFF5428),
          Color(0xFF241018),
        ],
      ).createShader(rect);

    canvas.drawRect(rect, skyPaint);

    final center = Offset(size.width * 0.54, size.height * 0.56);
    final radius = size.height * 0.37;

    canvas.drawCircle(
      center,
      radius * 1.4,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFF7131).withValues(alpha: 0.75),
            const Color(0xFFFF3F20).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 1.4)),
    );

    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFFF7931));

    final skylinePaint = Paint()..color = const Color(0xFF160D1B);

    final buildings = [
      Rect.fromLTWH(
        size.width * .02,
        size.height * .67,
        size.width * .08,
        size.height * .33,
      ),
      Rect.fromLTWH(
        size.width * .11,
        size.height * .55,
        size.width * .07,
        size.height * .45,
      ),
      Rect.fromLTWH(
        size.width * .20,
        size.height * .70,
        size.width * .09,
        size.height * .30,
      ),
      Rect.fromLTWH(
        size.width * .31,
        size.height * .61,
        size.width * .06,
        size.height * .39,
      ),
      Rect.fromLTWH(
        size.width * .40,
        size.height * .70,
        size.width * .08,
        size.height * .30,
      ),
      Rect.fromLTWH(
        size.width * .49,
        size.height * .64,
        size.width * .07,
        size.height * .36,
      ),
      Rect.fromLTWH(
        size.width * .60,
        size.height * .68,
        size.width * .09,
        size.height * .32,
      ),
      Rect.fromLTWH(
        size.width * .71,
        size.height * .52,
        size.width * .07,
        size.height * .48,
      ),
      Rect.fromLTWH(
        size.width * .80,
        size.height * .66,
        size.width * .08,
        size.height * .34,
      ),
      Rect.fromLTWH(
        size.width * .90,
        size.height * .57,
        size.width * .10,
        size.height * .43,
      ),
    ];

    for (final building in buildings) {
      canvas.drawRect(building, skylinePaint);
    }

    final foreground = Path()
      ..moveTo(0, size.height * .88)
      ..lineTo(size.width * .10, size.height * .84)
      ..lineTo(size.width * .17, size.height * .90)
      ..lineTo(size.width * .25, size.height * .83)
      ..lineTo(size.width * .34, size.height * .91)
      ..lineTo(size.width * .46, size.height * .84)
      ..lineTo(size.width * .58, size.height * .92)
      ..lineTo(size.width * .72, size.height * .84)
      ..lineTo(size.width * .85, size.height * .91)
      ..lineTo(size.width, size.height * .85)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(foreground, skylinePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// CRESCENT MOON FOR SCREEN 4
class CrescentMoonPainter extends CustomPainter {
  const CrescentMoonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final moonPaint = Paint()..color = const Color(0xFFFFE58A);

    final path = Path()
      ..moveTo(size.width * .66, size.height * .04)
      ..cubicTo(
        size.width * .24,
        size.height * .02,
        size.width * .08,
        size.height * .51,
        size.width * .40,
        size.height * .80,
      )
      ..cubicTo(
        size.width * .56,
        size.height * .98,
        size.width * .79,
        size.height * .88,
        size.width * .96,
        size.height * .68,
      )
      ..cubicTo(
        size.width * .73,
        size.height * .70,
        size.width * .51,
        size.height * .53,
        size.width * .54,
        size.height * .32,
      )
      ..cubicTo(
        size.width * .55,
        size.height * .18,
        size.width * .59,
        size.height * .09,
        size.width * .66,
        size.height * .04,
      )
      ..close();

    canvas.drawPath(path, moonPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
