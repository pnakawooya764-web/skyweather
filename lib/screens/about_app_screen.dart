import 'package:flutter/material.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  // Colors matched to the Figma screenshot
  static const Color background = Color(0xFF498CF3);
  static const Color topBlue = Color(0xFF1639C2);
  static const Color cardColor = Color(0xFF5595F5);
  static const Color cardBorder = Color(0xFF78ACFA);
  static const Color white = Colors.white;
  static const Color navColor = Color(0xFFF9F9FF);
  static const Color navGrey = Color(0xFF999DB8);
  static const Color darkText = Color(0xFF102B68);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              color: background,
              padding: const EdgeInsets.fromLTRB(12, 4, 16, 8),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        Navigator.pushReplacementNamed(context, '/profile');
                      }
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(3),
                      child: Icon(
                        Icons.chevron_left_rounded,
                        color: white,
                        size: 23,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'About App',
                    style: TextStyle(
                      color: white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Main content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 11),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // Weather logo
                    SizedBox(
                      width: 58,
                      height: 44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            top: 2,
                            right: 12,
                            child: Container(
                              width: 23,
                              height: 23,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    Color(0xFFFFE6A0),
                                    Color(0xFFFFA34C),
                                    Color(0xFFFF794D),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            left: 7,
                            child: Container(
                              width: 43,
                              height: 19,
                              decoration: BoxDecoration(
                                color: white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'SKY WEATHER',
                      style: TextStyle(
                        color: white,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.4,
                      ),
                    ),

                    const SizedBox(height: 4),

                    const Text(
                      'V 1.0.4 • Atmospheric Precision',
                      style: TextStyle(
                        color: white,
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 19),

                    // App description card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cardBorder),
                      ),
                      child: const Text(
                        'Sky Weather combines high-resolution '
                        'satellites with micro-level weather patterns '
                        'to offer global, hyper-accurate atmospheric '
                        'forecasts directly to your pocket.',
                        style: TextStyle(
                          color: white,
                          fontSize: 8,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Developer card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cardBorder),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DEVELOPED BY',
                            style: TextStyle(
                              color: darkText,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Meteorological Computing Lab',
                            style: TextStyle(
                              color: white,
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Becks International University',
                            style: TextStyle(
                              color: darkText,
                              fontSize: 8,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Privacy policy and terms
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cardBorder),
                      ),
                      child: Column(
                        children: [
                          _linkRow(
                            context,
                            'Privacy Policy',
                            'Learn how your information is handled.',
                          ),
                          Container(
                            height: 1,
                            margin: const EdgeInsets.symmetric(horizontal: 9),
                            color: cardBorder,
                          ),
                          _linkRow(
                            context,
                            'Terms of Service',
                            'Read the terms for using Sky Weather.',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Footer
                    Container(
                      width: double.infinity,
                      color: const Color(0xFFF8F8FF),
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: const Text(
                        'Crafted for weather enthusiasts by Sky Weather',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: darkText,
                          fontSize: 7,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            // Bottom navigation matching Figma
            _bottomNavigation(context),
          ],
        ),
      ),
    );
  }

  Widget _linkRow(BuildContext context, String title, String message) {
    return InkWell(
      onTap: () => _showMessage(context, title, message),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: white,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.open_in_new, color: Colors.white70, size: 11),
          ],
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: background,
        title: Text(
          title,
          style: const TextStyle(
            color: white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(color: white, fontSize: 12, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close', style: TextStyle(color: white)),
          ),
        ],
      ),
    );
  }

  Widget _bottomNavigation(BuildContext context) {
    return Container(
      height: 48,
      margin: const EdgeInsets.fromLTRB(9, 0, 9, 8),
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: navColor,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(context, Icons.home_outlined, 'Home', '/home'),
          _navItem(context, Icons.search, 'Search', '/search'),
          _navItem(context, Icons.location_on_outlined, 'Map', '/weather-map'),
          _navItem(
            context,
            Icons.notifications_none_outlined,
            'Alerts',
            '/weather-alerts',
          ),
          _navItem(
            context,
            Icons.person_outline,
            'Profile',
            '/profile',
            selected: true,
          ),
        ],
      ),
    );
  }

  Widget _navItem(
    BuildContext context,
    IconData icon,
    String title,
    String route, {
    bool selected = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () {
          if (ModalRoute.of(context)?.settings.name != route) {
            Navigator.pushReplacementNamed(context, route);
          }
        },
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 44,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? const Color(0xFF72A5A0) : navGrey,
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: TextStyle(
                  fontSize: 7,
                  color: selected ? const Color(0xFF72A5A0) : navGrey,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
