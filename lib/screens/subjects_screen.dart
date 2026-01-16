import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/plan_models.dart';
import '../services/plan_engine.dart';

class SubjectsScreen extends StatefulWidget {
  final String mainTitle;
  final String sessionTitle;
  final Map<String, List<String>> curriculum;
  final SessionState currentState;
  final Function(SessionState) onStateChanged;
  final VoidCallback? onNavigateToStudyPlan;
  final VoidCallback? onBackPressed;

  const SubjectsScreen({
    super.key,
    required this.mainTitle,
    required this.sessionTitle,
    required this.curriculum,
    required this.currentState,
    required this.onStateChanged,
    this.onBackPressed,
    this.onNavigateToStudyPlan,
  });

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  // ... (keep existing state logic)
  late SessionState localState;

  @override
  void initState() {
    super.initState();
    localState = widget.currentState;
  }

  // ... (keep _syncState, _toggleTopic, _generatePlanForWeek)
  void _syncState({
    Set<String>? completedTopics,
    Map<int, List<DayPlan>>? weeklyPlans,
    Map<String, DailyStats>? dailyStats,
    TimeOfDay? startTime,
    int? dailyHours,
    int? currentWeekOffset,
    DateTime? startDate,
    StudyMode? studyMode,
    DateTime? examDate,
  }) {
    final newState = SessionState(
      completedTopics: completedTopics ?? localState.completedTopics,
      weeklyPlans: weeklyPlans ?? localState.weeklyPlans,
      dailyStats: dailyStats ?? localState.dailyStats,
      startTime: startTime ?? localState.startTime,
      dailyHours: dailyHours ?? localState.dailyHours,
      currentWeekOffset: currentWeekOffset ?? localState.currentWeekOffset,
      startDate: startDate ?? localState.startDate,
      studyMode: studyMode ?? localState.studyMode,
      examDate: examDate ?? localState.examDate,
    );

    setState(() {
      localState = newState;
    });

    // Notify parent immediately
    widget.onStateChanged(newState);
  }

  void _toggleTopic(String topic) {
    Set<String> newTopics = Set.from(localState.completedTopics);
    if (newTopics.contains(topic)) {
      newTopics.remove(topic);
    } else {
      newTopics.add(topic);
    }

    // If we have a plan for the current week, regenerate it to reflect changes
    Map<int, List<DayPlan>>? updatedPlans;
    if (localState.weeklyPlans.containsKey(localState.currentWeekOffset)) {
      Map<int, List<DayPlan>> newPlans = Map.from(localState.weeklyPlans);
      newPlans[localState.currentWeekOffset] = PlanEngine.generateWeeklyPlan(
        widget.curriculum,
        startHour: localState.startTime.hour,
        startMinute: localState.startTime.minute,
        totalHours: localState.dailyHours,
        startDate: localState.startDate,
        weekOffset: localState.currentWeekOffset,
        completedTopics: newTopics.toList(),
        studyMode: localState.studyMode,
      );
      updatedPlans = newPlans;
    }

    _syncState(completedTopics: newTopics, weeklyPlans: updatedPlans);
  }

  void _generatePlanForWeek(int offset) {
    Map<int, List<DayPlan>> newPlans = Map.from(localState.weeklyPlans);
    newPlans[offset] = PlanEngine.generateWeeklyPlan(
      widget.curriculum,
      startHour: localState.startTime.hour,
      startMinute: localState.startTime.minute,
      totalHours: localState.dailyHours,
      startDate: localState.startDate,
      weekOffset: offset,
      completedTopics: localState.completedTopics.toList(),
      studyMode: localState.studyMode,
    );
    _syncState(weeklyPlans: newPlans);
  }

  // ... (skip to build method part? No, replace specifically the constructor and the button area)
  // Actually, I can use replace content more surgically.

  @override
  Widget build(BuildContext context) {
    final bool isSozel = widget.sessionTitle.contains('Sözel');
    final List<Color> headerGradient = isSozel
        ? const [Color(0xFF3B82F6), Color(0xFF2563EB)]
        : const [Color(0xFFF97316), const Color(0xFFEA580C)];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _buildProfessionalHeader(context, headerGradient),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
              physics: const BouncingScrollPhysics(),
              itemCount: widget.curriculum.keys.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildPlannerSection();
                }
                final subject = widget.curriculum.keys.elementAt(index - 1);
                final topics = widget.curriculum[subject]!;
                return _buildSubjectSection(subject, topics);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalHeader(BuildContext context, List<Color> gradient) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      if (widget.onBackPressed != null) {
                        widget.onBackPressed!();
                      } else {
                        Navigator.pop(context);
                      }
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.mainTitle,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              widget.sessionTitle,
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Konularını Takip Et ve Planla',
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlannerSection() {
    return _buildStudyConfigSection();
  }

  Widget _buildStudyConfigSection() {
    bool hasPlans = localState.weeklyPlans.isNotEmpty;
    return Container(
      margin: const EdgeInsets.only(top: 12, bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Çalışma Sistemi',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 12),
          // Mode Selector
          Row(
            children: [
              Expanded(
                child: _buildModeOption(
                  StudyMode.pomodoro,
                  'Pomodoro',
                  '🍅 25+5 dk',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildModeOption(
                  StudyMode.classic,
                  'Klasik Blok',
                  '📚 50+10 dk',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildModeOption(
                  StudyMode.deepFocus,
                  'Derin Odaklanma',
                  '🎯 90+20 dk',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Create/View Button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                if (!hasPlans)
                  _generatePlanForWeek(localState.currentWeekOffset);
                widget.onNavigateToStudyPlan?.call();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: hasPlans
                    ? const Color(0xFFEFF6FF)
                    : const Color(0xFF3B82F6),
                foregroundColor: hasPlans
                    ? const Color(0xFF3B82F6)
                    : Colors.white,
                elevation: hasPlans ? 0 : 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    hasPlans
                        ? Icons.calendar_month_rounded
                        : Icons.auto_awesome_rounded,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    hasPlans ? 'Programı Görüntüle' : 'Programı Oluştur',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeOption(StudyMode mode, String title, String subtitle) {
    bool isSelected = localState.studyMode == mode;
    return InkWell(
      onTap: () => _syncState(studyMode: mode),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF1F5F9) : Colors.white,
          border: Border.all(
            color: isSelected
                ? const Color(0xFF3B82F6)
                : const Color(0xFFE2E8F0),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? const Color(0xFF3B82F6)
                    : const Color(0xFF64748B),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF94A3B8),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectSection(String title, List<String> topics) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, top: 24, bottom: 12),
          child: Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: const Color(0xFFF97316),
              letterSpacing: 1.2,
            ),
          ),
        ),
        ...topics.map((topic) => _buildTopicCard(topic)),
      ],
    );
  }

  Widget _buildTopicCard(String topicName) {
    final bool isCompleted = localState.completedTopics.contains(topicName);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isCompleted
            ? const Color(0xFFFEF2F2) // Light red for completed
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isCompleted
            ? Border.all(color: const Color(0xFFEF4444).withOpacity(0.2))
            : null,
        boxShadow: [
          if (!isCompleted)
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              topicName,
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isCompleted
                    ? const Color(0xFFEF4444) // Red text if completed
                    : const Color(0xFF334155),
                decoration: isCompleted ? TextDecoration.lineThrough : null,
                decorationColor: const Color(0xFFEF4444),
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            height: 36,
            child: ElevatedButton(
              onPressed: () => _toggleTopic(topicName),
              style: ElevatedButton.styleFrom(
                backgroundColor: isCompleted
                    ? const Color(0xFFEF4444) // Red if completed
                    : const Color(0xFF10B981), // Green if not
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                isCompleted ? 'İPTAL' : 'BİTTİ',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
