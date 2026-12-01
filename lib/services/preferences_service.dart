import '../models/user_preferences_model.dart';
import 'supabase_service.dart';

class PreferencesService {
  dynamic get _db =>
      SupabaseService.client ??
      (throw StateError('Supabase is not configured.'));
  Future<UserPreferences> load() async {
    final row = await _db.from('user_preferences').select().single();
    return UserPreferences.fromJson(row);
  }

  Future<void> save(UserPreferences value) async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) throw StateError('Sign in to sync preferences.');
    await _db.from('user_preferences').upsert({
      ...value.toJson(),
      'user_id': uid,
    }, onConflict: 'user_id');
  }
}
