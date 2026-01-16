import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/plan_models.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  final String examName;
  final String sessionTitle;
  final SessionState sessionState;
  final Map<String, List<String>> curriculum;
  final VoidCallback onNavigateToSubjects;
  final VoidCallback onNavigateToStudyPlan;

  const HomeScreen({
    super.key,
    required this.examName,
    required this.sessionTitle,
    required this.sessionState,
    required this.curriculum,
    required this.onNavigateToSubjects,
    required this.onNavigateToStudyPlan,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _timer;
  DateTime _currentTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Map<String, int> _calculateTimeRemaining() {
    if (widget.sessionState.examDate == null) {
      return {'months': 0, 'weeks': 0, 'days': 0, 'hours': 0};
    }

    final examDate = widget.sessionState.examDate!;
    final difference = examDate.difference(_currentTime);

    if (difference.isNegative) {
      return {'months': 0, 'weeks': 0, 'days': 0, 'hours': 0};
    }

    final days = difference.inDays;
    final months = days ~/ 30;
    final weeks = (days % 30) ~/ 7;
    final remainingDays = days % 7;
    final hours = difference.inHours % 24;

    return {
      'months': months,
      'weeks': weeks,
      'days': remainingDays,
      'hours': hours,
    };
  }

  int _getTotalQuestions() {
    return widget.sessionState.dailyStats.values.fold(
      0,
      (sum, stats) => sum + stats.total,
    );
  }

  StudyBlock? _getNextStudyBlock() {
    final today = DateTime.now();
    final weekOffset = widget.sessionState.currentWeekOffset;

    if (!widget.sessionState.weeklyPlans.containsKey(weekOffset)) {
      return null;
    }

    final weekPlan = widget.sessionState.weeklyPlans[weekOffset]!;
    final dayIndex = today.weekday - 1; // Monday = 0

    if (dayIndex >= 0 && dayIndex < weekPlan.length) {
      final dayPlan = weekPlan[dayIndex];
      for (var block in dayPlan.blocks) {
        if (block.type == BlockType.study && block.startTime.isAfter(today)) {
          return block;
        }
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final timeRemaining = _calculateTimeRemaining();
    final totalQuestions = _getTotalQuestions();
    final nextBlock = _getNextStudyBlock();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [Color(0xFF0F172A), Color(0xFF1E293B)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildCountdownCard(timeRemaining),
                const SizedBox(height: 20),
                _buildProgressCard(),
                const SizedBox(height: 20),
                _buildCumulativeStatsDashboard(totalQuestions),
                const SizedBox(height: 20),
                if (nextBlock != null) _buildNextSessionCard(nextBlock),
                const SizedBox(height: 80), // Space for bottom nav
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Merhaba! 👋',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.examName,
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            Text(
              widget.sessionTitle,
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF3B82F6),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCountdownCard(Map<String, int> timeRemaining) {
    final hasExamDate = widget.sessionState.examDate != null;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B82F6).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text('⏰', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Text(
                'Sınava Kalan Süre',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (!hasExamDate)
            Text(
              'Sınav tarihi belirlenmedi',
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTimeUnit(timeRemaining['months']!, 'Ay'),
                _buildTimeUnit(timeRemaining['weeks']!, 'Hafta'),
                _buildTimeUnit(timeRemaining['days']!, 'Gün'),
                _buildTimeUnit(timeRemaining['hours']!, 'Saat'),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTimeUnit(int value, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            value.toString().padLeft(2, '0'),
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildCumulativeStatsDashboard(int totalQuestions) {
    int totalCorrect = 0;
    int totalIncorrect = 0;
    int totalEmpty = 0;

    for (var stat in widget.sessionState.dailyStats.values) {
      totalCorrect += stat.correct;
      totalIncorrect += stat.incorrect;
      totalEmpty += stat.empty;
    }

    // Recalculate total to be safe (though param totalQuestions should match)
    // Actually, passing totalQuestions is fine but let's be self-contained for clarity
    totalQuestions = totalCorrect + totalIncorrect + totalEmpty;

    double successRate = totalQuestions == 0
        ? 0
        : (totalCorrect / totalQuestions);
    int successPercentage = (successRate * 100).toInt();

    return Column(
      children: [
        // Success Rate Card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C3AED).withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BAŞARI ORANI',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withOpacity(0.8),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '%$successPercentage',
                      style: GoogleFonts.outfit(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Toplam $totalQuestions Soru',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.emoji_events_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Stats Grid
        Row(
          children: [
            Expanded(
              child: _buildValuesCard(
                'DOĞRU',
                '$totalCorrect',
                const Color(0xFF10B981),
                const Color(0xFFD1FAE5),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildValuesCard(
                'YANLIŞ',
                '$totalIncorrect',
                const Color(0xFFF43F5E),
                const Color(0xFFFFE4E6),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildValuesCard(
                'BOŞ',
                '$totalEmpty',
                const Color(0xFF64748B),
                const Color(0xFFF1F5F9),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildValuesCard(
    String label,
    String value,
    Color textColor,
    Color bgColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: textColor.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextSessionCard(StudyBlock block) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF3B82F6).withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📚', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Text(
                'Sıradaki Çalışma',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            block.subject,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF3B82F6),
            ),
          ),
          Text(
            block.topic,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${block.startTime.hour}:${block.startTime.minute.toString().padLeft(2, '0')} - ${block.durationMinutes} dakika',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white60,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    int totalTopics = 0;
    widget.curriculum.forEach((key, value) {
      totalTopics += value.length;
    });

    int completedCount = widget.sessionState.completedTopics.length;
    double progress = totalTopics == 0 ? 0 : completedCount / totalTopics;
    int percentage = (progress * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(24),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'KONU İLERLEMESİ',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF94A3B8),
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '$completedCount',
                        style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      Text(
                        ' / $totalTopics',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      value: progress,
                      backgroundColor: const Color(0xFFF1F5F9),
                      color: const Color(0xFF10B981),
                      strokeWidth: 6,
                    ),
                  ),
                  Text(
                    '%$percentage',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF10B981),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
