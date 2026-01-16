import 'package:flutter/material.dart';

enum BlockType { study, breakTime, longBreak }

enum StudyMode {
  pomodoro, // 25 min study + 5 min break
  classic, // 50 min study + 10 min break
  deepFocus, // 90 min study + 20 min break
}

class StudyBlock {
  final String subject;
  final String topic;
  final int durationMinutes;
  final BlockType type;
  final DateTime startTime;

  StudyBlock({
    required this.subject,
    required this.topic,
    required this.durationMinutes,
    required this.type,
    required this.startTime,
  });
  Map<String, dynamic> toJson() {
    return {
      'subject': subject,
      'topic': topic,
      'durationMinutes': durationMinutes,
      'type': type.index, // Storing enum index for simplicity
      'startTime': startTime.toIso8601String(),
    };
  }

  factory StudyBlock.fromJson(Map<String, dynamic> json) {
    return StudyBlock(
      subject: json['subject'],
      topic: json['topic'],
      durationMinutes: json['durationMinutes'],
      type: BlockType.values[json['type']],
      startTime: DateTime.parse(json['startTime']),
    );
  }
}

class DailyStats {
  final int total;
  final int correct;
  final int incorrect;
  final int empty;

  DailyStats({
    required this.total,
    required this.correct,
    required this.incorrect,
    required this.empty,
  });

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'correct': correct,
      'incorrect': incorrect,
      'empty': empty,
    };
  }

  factory DailyStats.fromJson(Map<String, dynamic> json) {
    return DailyStats(
      total: json['total'] ?? 0,
      correct: json['correct'] ?? 0,
      incorrect: json['incorrect'] ?? 0,
      empty: json['empty'] ?? 0,
    );
  }
}

class SessionState {
  final Set<String> completedTopics;
  final Map<int, List<DayPlan>> weeklyPlans;
  final Map<String, DailyStats> dailyStats; // Renamed from questionCounts
  final TimeOfDay startTime;
  final int dailyHours;
  final int currentWeekOffset;
  final DateTime startDate;
  final StudyMode studyMode;
  final DateTime? examDate;

  SessionState({
    required this.completedTopics,
    required this.weeklyPlans,
    required this.dailyStats,
    required this.startTime,
    required this.dailyHours,
    required this.currentWeekOffset,
    required this.startDate,
    this.studyMode = StudyMode.pomodoro,
    this.examDate,
  });

  factory SessionState.initial() {
    return SessionState(
      completedTopics: {},
      weeklyPlans: {},
      dailyStats: {},
      startTime: const TimeOfDay(hour: 9, minute: 0),
      dailyHours: 4,
      currentWeekOffset: 0,
      startDate: DateTime.now(),
      studyMode: StudyMode.pomodoro,
      examDate: null,
    );
  }
}

class DayPlan {
  final String dayName;
  final List<StudyBlock> blocks;

  DayPlan({required this.dayName, required this.blocks});
  Map<String, dynamic> toJson() {
    return {
      'dayName': dayName,
      'blocks': blocks.map((b) => b.toJson()).toList(),
    };
  }

  factory DayPlan.fromJson(Map<String, dynamic> json) {
    return DayPlan(
      dayName: json['dayName'],
      blocks: (json['blocks'] as List)
          .map((b) => StudyBlock.fromJson(b as Map<String, dynamic>))
          .toList(),
    );
  }
}
