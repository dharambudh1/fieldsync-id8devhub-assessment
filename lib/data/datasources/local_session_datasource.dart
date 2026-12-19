import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Persists lightweight app preferences (active agent session, theme, locale,
/// and network simulator mode) without ever wiping offline visit queues.
class LocalSessionDataSource {
  LocalSessionDataSource(this._prefs);

  static const String _localeKey = 'app_locale_code';

  final SharedPreferences _prefs;

  String? getActiveAgentId() => _prefs.getString(AppConstants.activeAgentIdKey);

  Future<void> setActiveAgentId(String agentId) async =>
      _prefs.setString(AppConstants.activeAgentIdKey, agentId);

  /// Clears ONLY the active session pointer. Never touches any agent's
  /// persisted visits, outbox queue, photos, or Firestore cache.
  Future<void> clearActiveAgentId() async =>
      _prefs.remove(AppConstants.activeAgentIdKey);

  String? getThemeMode() => _prefs.getString(AppConstants.themeModeKey);

  Future<void> setThemeMode(String mode) async =>
      _prefs.setString(AppConstants.themeModeKey, mode);

  String? getNetworkMode() => _prefs.getString(AppConstants.networkModeKey);

  Future<void> setNetworkMode(String mode) async =>
      _prefs.setString(AppConstants.networkModeKey, mode);

  String? getLocaleCode() => _prefs.getString(_localeKey);

  Future<void> setLocaleCode(String code) async =>
      _prefs.setString(_localeKey, code);
}
