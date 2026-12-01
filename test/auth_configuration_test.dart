import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather_app/services/auth_service.dart';
import 'package:flutter_weather_app/services/supabase_service.dart';

void main() {
  test(
    'Supabase remains safely unavailable when dotenv is not initialized',
    () async {
      await SupabaseService.initialize();

      expect(SupabaseService.client, isNull);
      expect(AuthService().currentUser, isNull);
      expect(
        () => AuthService().login(
          email: 'test@example.com',
          password: 'password',
        ),
        throwsA(isA<StateError>()),
      );
    },
  );
}
