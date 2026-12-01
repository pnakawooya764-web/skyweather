import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class AlertsService {
  SupabaseClient get _client =>
      SupabaseService.client ??
      (throw StateError('Supabase is not configured.'));

  Future<List<Map<String, dynamic>>> list() async {
    final rows = await _client
        .from('weather_alerts')
        .select()
        .order('created_at', ascending: false);
    return rows.cast<Map<String, dynamic>>();
  }

  Future<void> markRead(String id) async {
    await _client.from('weather_alerts').update({'is_read': true}).eq('id', id);
  }
}
