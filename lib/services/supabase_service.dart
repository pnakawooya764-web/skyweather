import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static String? _initializationError;
  static String? get initializationError => _initializationError;
  static Map<String, String> get _environment {
    try {
      return dotenv.env;
    } on NotInitializedError {
      return const {};
    }
  }

  static String? get _key {
    final configured = _environment['SUPABASE_PUBLISHABLE_KEY']?.trim();
    final legacy = _environment['SUPABASE_ANON_KEY']?.trim();
    final value = configured?.isNotEmpty == true ? configured : legacy;
    if (value == null || value.isEmpty) return null;
    final normalized = value.toLowerCase();
    if (normalized.contains('your-') ||
        normalized.contains('placeholder') ||
        normalized.contains('example') ||
        normalized.contains('service_role') ||
        normalized.startsWith('sb_secret_')) {
      return null;
    }
    final tokenParts = value.split('.');
    if (tokenParts.length == 3) {
      try {
        final payload =
            jsonDecode(
                  utf8.decode(
                    base64Url.decode(base64Url.normalize(tokenParts[1])),
                  ),
                )
                as Map<String, dynamic>;
        if (payload['role'] == 'service_role') return null;
      } catch (_) {
        // Publishable keys are not JWTs; Supabase will validate their format.
      }
    }
    return value;
  }

  static bool get isConfigured {
    final url = _environment['SUPABASE_URL']?.trim() ?? '';
    return url.startsWith('https://') &&
        !url.toLowerCase().contains('your-project-id') &&
        _key != null;
  }

  static Future<void> initialize() async {
    if (!isConfigured) return;
    if (_initialized) return;
    try {
      await Supabase.initialize(
        url: _environment['SUPABASE_URL']!,
        publishableKey: _key!,
      );
      _initialized = true;
      _initializationError = null;
    } catch (_) {
      _initializationError =
          'Supabase could not initialize. Check the project URL and public key.';
    }
  }

  static bool _initialized = false;

  static SupabaseClient? get client {
    if (!_initialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
}
