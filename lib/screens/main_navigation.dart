import 'package:flutter/material.dart';
import '../models/plan_models.dart';
import 'home_screen.dart';
import 'subjects_screen.dart';
import 'study_plan_screen.dart';
import 'question_tracking_screen.dart';
import 'settings_screen.dart';

class MainNavigation extends StatefulWidget {
  final String examName;
  final String sessionTitle;
  final Map<String, List<String>> curriculum;
  final SessionState initialState;
  final Function(SessionState) onStateChanged;
  final int initialIndex;

  const MainNavigation({
    super.key,
    required this.examName,
    required this.sessionTitle,
    required this.curriculum,
    required this.initialState,
    required this.onStateChanged,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int _selectedIndex;
  late SessionState _currentState;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _currentState = widget.initialState;
  }

  void _updateState(SessionState newState) {
    setState(() {
      _currentState = newState;
    });
    widget.onStateChanged(newState);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        examName: widget.examName,
        sessionTitle: widget.sessionTitle,
        sessionState: _currentState,
        curriculum: widget.curriculum,
        onNavigateToSubjects: () => setState(() => _selectedIndex = 1),
        onNavigateToStudyPlan: () => setState(() => _selectedIndex = 2),
      ),
      SubjectsScreen(
        mainTitle: widget.examName,
        sessionTitle: widget.sessionTitle,
        curriculum: widget.curriculum,
        currentState: _currentState,
        onStateChanged: _updateState,
        onBackPressed: () => setState(() => _selectedIndex = 0),
        onNavigateToStudyPlan: () => setState(() => _selectedIndex = 2),
      ),

      StudyPlanScreen(
        mainTitle: widget.examName,
        studyMode: _currentState.studyMode,
        curriculum: widget.curriculum,
        completedTopics: _currentState.completedTopics.toList(),
        startDate: _currentState.startDate,
        weeklyPlans: _currentState.weeklyPlans,
        initialStartTime: _currentState.startTime,
        initialDailyHours: _currentState.dailyHours,
        initialWeekOffset: _currentState.currentWeekOffset,
        initialExamDate: _currentState.examDate,
        onPlanUpdated:
            (
              updatedPlans,
              newTime,
              newHours,
              newOffset,
              newExamDate,
              newStudyMode,
            ) {
              _updateState(
                SessionState(
                  completedTopics: _currentState.completedTopics,
                  weeklyPlans: updatedPlans,
                  dailyStats: _currentState.dailyStats,
                  startTime: newTime,
                  dailyHours: newHours,
                  currentWeekOffset: newOffset,
                  startDate: _currentState.startDate,
                  studyMode: newStudyMode,
                  examDate: newExamDate,
                ),
              );
            },
        onBackPressed: () => setState(() => _selectedIndex = 0),
      ),
      QuestionTrackingScreen(
        currentState: _currentState,
        onStateChanged: _updateState,
        onBackPressed: () => setState(() => _selectedIndex = 0),
      ),
      SettingsScreen(
        curriculum: widget.curriculum,
        currentState: _currentState,
        onStateChanged: _updateState,
        examName: widget.examName,
        sessionTitle: widget.sessionTitle,
        onBackPressed: () => setState(() => _selectedIndex = 0),
      ),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, '🏠'), // Home
                _buildNavItem(1, '📚'), // Subjects
                _buildNavItem(2, '📅'), // Study Plan
                _buildNavItem(3, '📝'), // Questions
                _buildNavItem(4, '⚙️'), // Settings
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, String emoji) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF3B82F6).withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          emoji,
          style: TextStyle(
            fontSize: isSelected ? 24 : 20,
            color: isSelected
                ? const Color(0xFF3B82F6)
                : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}
