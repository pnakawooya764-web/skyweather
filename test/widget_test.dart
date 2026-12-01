import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_weather_app/main.dart';

void main() {
  testWidgets('App launches and shows splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SkyWeatherApp());

    // Splash screen should show the app name
    expect(find.text('SKY WEATHER'), findsOneWidget);
    // Let the splash timer elapse so the test binding has no pending timer.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
