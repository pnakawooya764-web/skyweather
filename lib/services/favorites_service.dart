import '../models/favorite_city_model.dart';
import 'supabase_service.dart';

class FavoritesService {
  dynamic get _db =>
      SupabaseService.client ??
      (throw StateError('Supabase is not configured.'));
  Future<List<FavoriteCity>> list() async =>
      (await _db.from('favorite_cities').select().order('created_at'))
          .map<FavoriteCity>((e) => FavoriteCity.fromJson(e))
          .toList();
  Future<void> add(FavoriteCity city) async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) throw StateError('Sign in to save cities.');
    await _db
        .from('favorite_cities')
        .upsert(
          {...city.toJson(), 'user_id': uid},
          onConflict: 'user_id,city_name,country',
          ignoreDuplicates: true,
        );
  }

  Future<void> remove(String id) async =>
      _db.from('favorite_cities').delete().eq('id', id);
}
