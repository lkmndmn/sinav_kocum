import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/plan_models.dart';

class QuestionTrackingScreen extends StatefulWidget {
  final SessionState currentState;
  final Function(SessionState) onStateChanged;

  const QuestionTrackingScreen({
    super.key,
    required this.currentState,
    required this.onStateChanged,
    this.onBackPressed,
  });

  final VoidCallback? onBackPressed;

  @override
  State<QuestionTrackingScreen> createState() => _QuestionTrackingScreenState();
}

class _QuestionTrackingScreenState extends State<QuestionTrackingScreen> {
  late DateTime _selectedDate;
  late int _total;
  late int _correct;
  late int _incorrect;
  late int _empty;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadStatsForDate(_selectedDate);
  }

  @override
  void didUpdateWidget(QuestionTrackingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentState != widget.currentState) {
      _loadStatsForDate(_selectedDate);
    }
  }

  void _loadStatsForDate(DateTime date) {
    final key = DateFormat('yyyy-MM-dd').format(date);
    final stats = widget.currentState.dailyStats[key];
    setState(() {
      _total = stats?.total ?? 0;
      _correct = stats?.correct ?? 0;
      _incorrect = stats?.incorrect ?? 0;
      _empty = stats?.empty ?? 0;
    });
  }

  void _updateStats() {
    final key = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final newStats = DailyStats(
      total: _total,
      correct: _correct,
      incorrect: _incorrect,
      empty: _empty,
    );

    final newDailyStats = Map<String, DailyStats>.from(
      widget.currentState.dailyStats,
    );
    newDailyStats[key] = newStats;

    final newState = SessionState(
      completedTopics: widget.currentState.completedTopics,
      weeklyPlans: widget.currentState.weeklyPlans,
      dailyStats: newDailyStats,
      startTime: widget.currentState.startTime,
      dailyHours: widget.currentState.dailyHours,
      currentWeekOffset: widget.currentState.currentWeekOffset,
      startDate: widget.currentState.startDate,
      studyMode: widget.currentState.studyMode,
      examDate: widget.currentState.examDate,
    );

    widget.onStateChanged(newState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE0E7FF), Color(0xFFF1F5F9)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                        color: Color(0xFF1E293B),
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Soru Takibi 📝',
                      style: GoogleFonts.outfit(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Günlük soru çözüm istatistiklerini gir.',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),
                _buildSuccessRateCard(),
                const SizedBox(height: 24),
                _buildDatePicker(),
                const SizedBox(height: 24),
                _buildStatCard('Toplam Soru', _total, (val) {
                  setState(() {
                    _total = val;
                    if (_correct + _incorrect + _empty > _total) {
                      // If components exceed new total, we could warn or adjust.
                      // For now, let's just allow it or auto-increase total?
                      // Let's not auto-decrease components to avoid data loss.
                    }
                  });
                  _updateStats();
                }, const Color(0xFF3B82F6)),
                const SizedBox(height: 16),
                _buildStatCard('Doğru Sayısı', _correct, (val) {
                  setState(() {
                    _correct = val;
                    if (_correct + _incorrect + _empty > _total)
                      _total = _correct + _incorrect + _empty;
                  });
                  _updateStats();
                }, const Color(0xFF10B981)),
                const SizedBox(height: 16),
                _buildStatCard('Yanlış Sayısı', _incorrect, (val) {
                  setState(() {
                    _incorrect = val;
                    if (_correct + _incorrect + _empty > _total)
                      _total = _correct + _incorrect + _empty;
                  });
                  _updateStats();
                }, const Color(0xFFF43F5E)),
                const SizedBox(height: 16),
                _buildStatCard('Boş Sayısı', _empty, (val) {
                  setState(() {
                    _empty = val;
                    if (_correct + _incorrect + _empty > _total)
                      _total = _correct + _incorrect + _empty;
                  });
                  _updateStats();
                }, const Color(0xFF94A3B8)),
                const SizedBox(height: 32),
                _buildSummaryChart(),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2024),
          lastDate: DateTime.now(),
          builder: (context, child) {
            return Theme(
              data: ThemeData.light().copyWith(
                colorScheme: const ColorScheme.light(
                  primary: Color(0xFF3B82F6),
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          setState(() {
            _selectedDate = picked;
            _loadStatsForDate(picked);
          });
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TARİH',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
                Text(
                  DateFormat('d MMMM yyyy', 'tr_TR').format(_selectedDate),
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            const Icon(Icons.calendar_today_rounded, color: Color(0xFF3B82F6)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    int value,
    Function(int) onChanged,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          // Label and Value
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF64748B),
                  ),
                ),
                Text(
                  value.toString(),
                  style: GoogleFonts.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          // Controls
          Row(
            children: [
              _buildCircleBtn(
                Icons.remove,
                () => onChanged((value - 1).clamp(0, 9999)),
              ),
              const SizedBox(width: 12),
              _buildCircleBtn(
                Icons.add,
                () => onChanged((value + 1).clamp(0, 9999)),
              ),
              const SizedBox(width: 12),
              Container(
                height: 32,
                width: 1,
                color: Colors.grey.withOpacity(0.2),
              ),
              const SizedBox(width: 12),
              Column(
                children: [
                  _buildQuickBtn('+5', () => onChanged(value + 5), color),
                  const SizedBox(height: 4),
                  _buildQuickBtn('+10', () => onChanged(value + 10), color),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCircleBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: const Color(0xFF64748B)),
      ),
    );
  }

  Widget _buildQuickBtn(String text, VoidCallback onTap, Color color) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: GoogleFonts.outfit(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryChart() {
    if (_total == 0) return const SizedBox.shrink();

    final empty = (_total - (_correct + _incorrect)).clamp(0, 99999);
    // Simple visual bar
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 12,
            child: Row(
              children: [
                if (_correct > 0)
                  Expanded(
                    flex: _correct,
                    child: Container(color: const Color(0xFF10B981)),
                  ),
                if (_incorrect > 0)
                  Expanded(
                    flex: _incorrect,
                    child: Container(color: const Color(0xFFF43F5E)),
                  ),
                if (empty > 0)
                  Expanded(
                    flex: empty,
                    child: Container(color: const Color(0xFFE2E8F0)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Doğru: $_correct',
              style: GoogleFonts.outfit(
                color: const Color(0xFF10B981),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Yanlış: $_incorrect',
              style: GoogleFonts.outfit(
                color: const Color(0xFFF43F5E),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Boş: ${empty > 0 ? empty : 0}',
              style: GoogleFonts.outfit(
                color: const Color(0xFF94A3B8),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSuccessRateCard() {
    // Current day stats
    int totalForDay = _correct + _incorrect + _empty;
    double rate = totalForDay == 0 ? 0 : (_correct / totalForDay);
    int percentage = (rate * 100).toInt();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GÜNLÜK BAŞARI',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '%$percentage',
                style: GoogleFonts.outfit(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.done_all_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}
