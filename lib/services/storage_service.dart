import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/plan_models.dart';

class StorageService {
  static const String keyExamName = 'selected_exam';
  static const String keySessionTitle = 'selected_session';
  static const String keyExamDate = 'exam_date';
  static const String keyCompletedTopics = 'completed_topics';
  static const String keyDailyStats = 'daily_stats';
  static const String keyStudyMode = 'study_mode';
  static const String keyDailyHours = 'daily_hours';
  static const String keyStartTime = 'start_time';
  static const String keyCurrentWeekOffset = 'current_week_offset';
  static const String keyStartDate = 'start_date';
  static const String keyWeeklyPlans = 'weekly_plans';

  static final StorageService _instance = StorageService._internal();

  factory StorageService() {
    return _instance;
  }

  StorageService._internal();

  Future<void> saveExamSelection(String examName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyExamName, examName);
  }

  Future<String?> getExamSelection() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyExamName);
  }

  Future<void> saveSessionTitle(String sessionTitle) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keySessionTitle, sessionTitle);
  }

  Future<String?> getSessionTitle() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keySessionTitle);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Session State Persistence
  Future<void> saveSessionState(SessionState state) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      keyCompletedTopics,
      state.completedTopics.toList(),
    );

    // Serialize daily stats
    final statsMap = <String, dynamic>{};
    state.dailyStats.forEach((k, v) {
      statsMap[k] = v.toJson();
    });
    await prefs.setString(keyDailyStats, jsonEncode(statsMap));

    await prefs.setString(keyStudyMode, state.studyMode.toString());

    if (state.examDate != null) {
      await prefs.setString(keyExamDate, state.examDate!.toIso8601String());
    } else {
      await prefs.remove(keyExamDate);
    }

    await prefs.setInt(keyDailyHours, state.dailyHours);

    final startTimeStr = '${state.startTime.hour}:${state.startTime.minute}';
    await prefs.setString(keyStartTime, startTimeStr);

    await prefs.setInt(keyCurrentWeekOffset, state.currentWeekOffset);
    await prefs.setString(keyStartDate, state.startDate.toIso8601String());

    // Serialize weekly plans
    // Using explicit loop to ensure valid Map<String, dynamic> for JSON
    final plansMap = <String, dynamic>{};
    state.weeklyPlans.forEach((k, v) {
      plansMap[k.toString()] = v.map((d) => d.toJson()).toList();
    });
    await prefs.setString(keyWeeklyPlans, jsonEncode(plansMap));
  }

  Future<SessionState?> getSessionState() async {
    final prefs = await SharedPreferences.getInstance();

    // Check if we have basic required data
    if (!prefs.containsKey(keyStartDate)) return null;

    try {
      final completedTopics =
          prefs.getStringList(keyCompletedTopics)?.toSet() ?? {};

      final statsJson = prefs.getString(keyDailyStats);
      Map<String, DailyStats> dailyStats = {};

      // Migration logic: if we have old data, we might want to discard or migrate.
      // For simplicity, we prioritize the new key.
      if (statsJson != null) {
        try {
          final decoded = jsonDecode(statsJson) as Map<String, dynamic>;
          decoded.forEach((key, value) {
            dailyStats[key] = DailyStats.fromJson(
              value as Map<String, dynamic>,
            );
          });
        } catch (e) {
          debugPrint('Error decoding dailyStats: $e');
        }
      } else {
        // Fallback check for old key if needed, or just start fresh.
        // If we want to support migration:
        final oldQuestionsJson = prefs.getString('question_counts');
        if (oldQuestionsJson != null) {
          // We could migrate old int counts to total with 0 correct/incorrect
          final oldCounts = Map<String, int>.from(jsonDecode(oldQuestionsJson));
          oldCounts.forEach((k, v) {
            dailyStats[k] = DailyStats(
              total: v,
              correct: 0,
              incorrect: 0,
              empty: 0,
            );
          });
        }
      }

      final studyModeStr = prefs.getString(keyStudyMode);
      StudyMode studyMode = StudyMode.classic;
      if (studyModeStr != null) {
        studyMode = StudyMode.values.firstWhere(
          (e) => e.toString() == studyModeStr,
          orElse: () => StudyMode.classic,
        );
      }

      final examDateStr = prefs.getString(keyExamDate);
      DateTime? examDate;
      if (examDateStr != null) {
        examDate = DateTime.parse(examDateStr);
      }

      final dailyHours = prefs.getInt(keyDailyHours) ?? 4;

      final startTimeStr = prefs.getString(keyStartTime) ?? '09:00';
      final parts = startTimeStr.split(':');
      final startTime = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );

      final currentWeekOffset = prefs.getInt(keyCurrentWeekOffset) ?? 0;
      final startDate = DateTime.parse(prefs.getString(keyStartDate)!);

      final weeklyPlansJson = prefs.getString(keyWeeklyPlans);
      Map<int, List<DayPlan>> weeklyPlans = {};
      if (weeklyPlansJson != null) {
        final decoded = jsonDecode(weeklyPlansJson) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          if (value is List) {
            final dayPlans = value
                .map((e) => DayPlan.fromJson(e as Map<String, dynamic>))
                .toList();
            weeklyPlans[int.parse(key)] = dayPlans;
          }
        });
      }

      return SessionState(
        completedTopics: completedTopics,
        weeklyPlans: weeklyPlans,
        dailyStats: dailyStats,
        startTime: startTime,
        dailyHours: dailyHours,
        currentWeekOffset: currentWeekOffset,
        startDate: startDate,
        studyMode: studyMode,
        examDate: examDate,
      );
    } catch (e) {
      debugPrint('Error loading session state: $e');
      return null;
    }
  }
}
