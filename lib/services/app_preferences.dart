import 'package:flutter/foundation.dart';
import '../models/user_preferences_model.dart';

final ValueNotifier<UserPreferences> appUserPreferences = ValueNotifier(
  const UserPreferences(),
);
