import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class InfoCard extends StatelessWidget {
  final Widget child;

  const InfoCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }
}

class PageHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  const PageHeader({super.key, required this.title, this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          if (onBack != null)
            GestureDetector(
              onTap: onBack,
              child: const Icon(
                Icons.chevron_left_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          if (onBack != null) const SizedBox(width: 5),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class BottomNav extends StatelessWidget {
  final String selected;

  const BottomNav({super.key, required this.selected});

  void navigate(BuildContext context, String page) {
    String route = '';

    if (page == 'Home') {
      route = '/home';
    } else if (page == 'Search') {
      route = '/search';
    } else if (page == 'Map') {
      route = '/weather-map';
    } else if (page == 'Alerts') {
      route = '/weather-alerts';
    } else if (page == 'Profile') {
      route = '/profile';
    }

    if (route.isNotEmpty) {
      Navigator.pushReplacementNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      height: 47,
      decoration: BoxDecoration(
        color: const Color(0xFF283EA8),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _item(context, Icons.home_outlined, 'Home'),
          _item(context, Icons.search, 'Search'),
          _item(context, Icons.map_outlined, 'Map'),
          _item(context, Icons.notifications_none, 'Alerts'),
          _item(context, Icons.person_outline, 'Profile'),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String title) {
    final bool active = title == selected;

    return GestureDetector(
      onTap: () => navigate(context, title),
      child: SizedBox(
        width: 55,
        height: 47,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? AppColors.cyan : Colors.white70,
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 7,
                color: active ? AppColors.cyan : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
