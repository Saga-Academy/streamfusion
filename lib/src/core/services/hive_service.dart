import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

class HiveService {
  late Box _authBox;
  late Box _settingsBox;
  late Box _cacheBox;

  static const String _authBoxName = 'auth';
  static const String _settingsBoxName = 'settings';
  static const String _cacheBoxName = 'cache';

  Future<void> init() async {
    final appDocumentDir = await getApplicationDocumentsDirectory();
    Hive.init(appDocumentDir.path);

    // Open boxes
    _authBox = await Hive.openBox(_authBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
    _cacheBox = await Hive.openBox(_cacheBoxName);
  }

  // Auth related methods
  Future<void> saveUserProfile(Map<String, dynamic> profile) async {
    await _authBox.put('user_profile', profile);
  }

  Map<String, dynamic>? getUserProfile() {
    return _authBox.get('user_profile');
  }

  Future<void> saveSessionData(Map<String, dynamic> session) async {
    await _authBox.put('session_data', session);
  }

  Map<String, dynamic>? getSessionData() {
    return _authBox.get('session_data');
  }

  // Settings related methods
  Future<void> saveAppSettings(Map<String, dynamic> settings) async {
    await _settingsBox.put('app_settings', settings);
  }

  Map<String, dynamic>? getAppSettings() {
    return _settingsBox.get('app_settings');
  }

  Future<void> saveStreamingSettings(Map<String, dynamic> settings) async {
    await _settingsBox.put('streaming_settings', settings);
  }

  Map<String, dynamic>? getStreamingSettings() {
    return _settingsBox.get('streaming_settings');
  }

  Future<void> saveOBSSettings(Map<String, dynamic> settings) async {
    await _settingsBox.put('obs_settings', settings);
  }

  Map<String, dynamic>? getOBSSettings() {
    return _settingsBox.get('obs_settings');
  }

  // Cache related methods
  Future<void> cacheData(String key, dynamic data) async {
    final cacheEntry = {
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await _cacheBox.put(key, cacheEntry);
  }

  dynamic getCachedData(String key, {Duration? validity}) {
    final cacheEntry = _cacheBox.get(key);
    if (cacheEntry == null) return null;

    if (validity != null) {
      final timestamp = cacheEntry['timestamp'] as int;
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      if (DateTime.now().difference(cacheTime) > validity) {
        _cacheBox.delete(key);
        return null;
      }
    }

    return cacheEntry['data'];
  }

  Future<void> clearCache() async {
    await _cacheBox.clear();
  }

  Future<void> clearAuthData() async {
    await _authBox.clear();
  }

  Future<void> clearSettings() async {
    await _settingsBox.clear();
  }

  Future<void> clearAll() async {
    await Future.wait([
      _authBox.clear(),
      _settingsBox.clear(),
      _cacheBox.clear(),
    ]);
  }

  // Stream-related cache methods
  Future<void> cacheScenes(List<dynamic> scenes) async {
    await cacheData('obs_scenes', scenes, validity: Duration(minutes: 5));
  }

  List<dynamic>? getCachedScenes() {
    return getCachedData('obs_scenes', validity: Duration(minutes: 5));
  }

  Future<void> cacheStreamStats(Map<String, dynamic> stats) async {
    await cacheData('stream_stats', stats, validity: Duration(seconds: 10));
  }

  Map<String, dynamic>? getCachedStreamStats() {
    return getCachedData('stream_stats', validity: Duration(seconds: 10));
  }
}