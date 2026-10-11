import 'dart:convert';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/daily_plan.dart';
import '../../models/habit_item.dart';
import '../../models/user_stats.dart';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  static const String keyCurrentPlan = 'p2p_current_plan';
  static const String keySavedPlans = 'p2p_saved_plans';
  static const String keyHabits = 'p2p_habits';
  static const String keyUserStats = 'p2p_user_stats';
  static const String keyGeminiApiKey = 'p2p_gemini_api_key';
  static const String keyThemeMode = 'p2p_theme_mode';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    log("LocalStorageService initialized");
  }

  // Current Active Plan
  Future<void> saveCurrentPlan(DailyPlan plan) async {
    final jsonStr = jsonEncode(plan.toJson());
    await _prefs.setString(keyCurrentPlan, jsonStr);
  }

  DailyPlan? loadCurrentPlan() {
    final str = _prefs.getString(keyCurrentPlan);
    if (str == null || str.isEmpty) return null;
    try {
      final map = jsonDecode(str) as Map<String, dynamic>;
      return DailyPlan.fromJson(map);
    } catch (e) {
      log("Error loading current plan: $e");
      return null;
    }
  }

  // All Saved Plans
  Future<void> savePlansList(List<DailyPlan> plans) async {
    final list = plans.map((p) => p.toJson()).toList();
    await _prefs.setString(keySavedPlans, jsonEncode(list));
  }

  List<DailyPlan> loadSavedPlans() {
    final str = _prefs.getString(keySavedPlans);
    if (str == null || str.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(str);
      return list.map((item) => DailyPlan.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      log("Error loading saved plans: $e");
      return [];
    }
  }

  // Habits
  Future<void> saveHabits(List<HabitItem> habits) async {
    final list = habits.map((h) => h.toJson()).toList();
    await _prefs.setString(keyHabits, jsonEncode(list));
  }

  List<HabitItem> loadHabits() {
    final str = _prefs.getString(keyHabits);
    if (str == null || str.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(str);
      return list.map((item) => HabitItem.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      log("Error loading habits: $e");
      return [];
    }
  }

  // User Stats & XP
  Future<void> saveUserStats(UserStats stats) async {
    await _prefs.setString(keyUserStats, jsonEncode(stats.toJson()));
  }

  UserStats loadUserStats() {
    final str = _prefs.getString(keyUserStats);
    if (str == null || str.isEmpty) return UserStats();
    try {
      final map = jsonDecode(str) as Map<String, dynamic>;
      return UserStats.fromJson(map);
    } catch (e) {
      return UserStats();
    }
  }

  // Gemini API Key
  Future<void> saveApiKey(String key) async => await _prefs.setString(keyGeminiApiKey, key);
  String loadApiKey() => _prefs.getString(keyGeminiApiKey) ?? '';
}
