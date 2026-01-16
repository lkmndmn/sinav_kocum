import '../models/plan_models.dart';
import 'dart:math';

class PlanEngine {
  static List<DayPlan> generateWeeklyPlan(
    Map<String, List<String>> curriculum, {
    required int startHour,
    required int startMinute,
    required int totalHours,
    required DateTime startDate,
    int weekOffset = 0,
    List<String> completedTopics = const [],
    StudyMode studyMode = StudyMode.pomodoro,
    bool randomize = false,
  }) {
    final List<String> dayNames = [
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi',
      'Pazar',
    ];
    final List<DayPlan> weeklyPlan = [];

    // Calculate actual start date for the given weekOffset
    DateTime weekStartDate = startDate.add(Duration(days: weekOffset * 7));

    // Build subject-wise topic lists (maintaining order within each subject)
    Map<String, List<String>> subjectTopics = {};
    Map<String, int> subjectIndices = {};

    curriculum.forEach((subject, topics) {
      List<String> availableTopics = [];
      for (var topic in topics) {
        if (!completedTopics.contains(topic)) {
          availableTopics.add(topic);
        }
      }
      if (availableTopics.isNotEmpty) {
        subjectTopics[subject] = availableTopics;
        subjectIndices[subject] = 0;
      }
    });

    if (subjectTopics.isEmpty) {
      subjectTopics['Tebrikler'] = ['Tüm konular bitti!'];
      subjectIndices['Tebrikler'] = 0;
    }

    // Get mode-specific durations
    final modeDurations = _getModeDurations(studyMode);
    final int studyDuration = modeDurations['study']!;
    final int shortBreak = modeDurations['shortBreak']!;
    final int longBreak = modeDurations['longBreak']!;
    final int sessionsBeforeLongBreak =
        modeDurations['sessionsBeforeLongBreak']!;

    final int targetStudyMinutes = totalHours * 60;
    List<String> subjectOrder = subjectTopics.keys.toList();
    if (randomize) {
      subjectOrder.shuffle(Random());
    }
    int currentSubjectIndex = 0;

    for (int d = 0; d < 7; d++) {
      List<StudyBlock> dailyBlocks = [];
      DateTime dayDate = weekStartDate.add(Duration(days: d));
      DateTime currentTime = DateTime(
        dayDate.year,
        dayDate.month,
        dayDate.day,
        startHour,
        startMinute,
      );
      int currentStudyMinutes = 0;
      int sessionCount = 0;

      while (currentStudyMinutes < targetStudyMinutes) {
        // Rotate through subjects, picking next topic from each subject in order
        String currentSubject =
            subjectOrder[currentSubjectIndex % subjectOrder.length];
        int topicIndex = subjectIndices[currentSubject]!;
        List<String> topics = subjectTopics[currentSubject]!;

        String currentTopic = topics[topicIndex % topics.length];

        // Move to next topic in this subject
        subjectIndices[currentSubject] = topicIndex + 1;

        // Move to next subject
        currentSubjectIndex++;

        // Study Block
        dailyBlocks.add(
          StudyBlock(
            subject: currentSubject,
            topic: currentTopic,
            durationMinutes: studyDuration,
            type: BlockType.study,
            startTime: currentTime,
          ),
        );
        currentTime = currentTime.add(Duration(minutes: studyDuration));
        currentStudyMinutes += studyDuration;
        sessionCount++;

        if (currentStudyMinutes >= targetStudyMinutes) break;

        // Break logic
        if (sessionCount % sessionsBeforeLongBreak == 0) {
          // Long Break
          dailyBlocks.add(
            StudyBlock(
              subject: 'Uzun Mola',
              topic: 'Büyük Dinlenme',
              durationMinutes: longBreak,
              type: BlockType.longBreak,
              startTime: currentTime,
            ),
          );
          currentTime = currentTime.add(Duration(minutes: longBreak));
        } else {
          // Short Break
          dailyBlocks.add(
            StudyBlock(
              subject: 'Mola',
              topic: 'Dinlenme',
              durationMinutes: shortBreak,
              type: BlockType.breakTime,
              startTime: currentTime,
            ),
          );
          currentTime = currentTime.add(Duration(minutes: shortBreak));
        }
      }
      weeklyPlan.add(DayPlan(dayName: dayNames[d], blocks: dailyBlocks));
    }
    return weeklyPlan;
  }

  static Map<String, int> _getModeDurations(StudyMode mode) {
    switch (mode) {
      case StudyMode.pomodoro:
        return {
          'study': 25,
          'shortBreak': 5,
          'longBreak': 20,
          'sessionsBeforeLongBreak': 4,
        };
      case StudyMode.classic:
        return {
          'study': 50,
          'shortBreak': 10,
          'longBreak': 30,
          'sessionsBeforeLongBreak': 3,
        };
      case StudyMode.deepFocus:
        return {
          'study': 90,
          'shortBreak': 20,
          'longBreak': 30,
          'sessionsBeforeLongBreak': 2,
        };
    }
  }
}
