import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/plan_models.dart';
import 'session_selection_screen.dart';
import 'yks_session_selection_screen.dart';
import 'kpss_session_selection_screen.dart';
import 'exam_selection_screen.dart';

class SettingsScreen extends StatelessWidget {
  final Map<String, List<String>> curriculum;
  final SessionState currentState;
  final Function(SessionState) onStateChanged;
  final String examName;
  final String sessionTitle;

  const SettingsScreen({
    super.key,
    required this.curriculum,
    required this.currentState,
    required this.onStateChanged,
    required this.examName,
    required this.sessionTitle,
    this.onBackPressed,
  });

  final VoidCallback? onBackPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [Color(0xFFE0E7FF), Color(0xFFF1F5F9)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    _buildSectionHeader('Görünüm & Sistem'),
                    _buildSettingsTile(
                      icon: Icons.timer_outlined,
                      title: 'Çalışma Sistemi',
                      subtitle: _getModeName(currentState.studyMode),
                      onTap: () => _showModeSelector(context),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Text(
                          _getModeIcon(currentState.studyMode),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildSectionHeader('Oturum Yönetimi'),
                    _buildSettingsTile(
                      icon: Icons.swap_horiz_rounded,
                      title: 'Oturumu Değiştir',
                      subtitle: 'Farklı bir bölüme geçiş yap',
                      onTap: () {
                        _navigateToSessionSelection(context);
                      },
                      isDestructive: false,
                    ),
                    const SizedBox(height: 12),
                    _buildSettingsTile(
                      icon: Icons.logout_rounded,
                      title: 'Sınav Seçimine Dön',
                      subtitle: 'Ana sınav seçim ekranına dön',
                      onTap: () {
                        // Navigate to Exam Selection (root)
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ExamSelectionScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      isDestructive: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToSessionSelection(BuildContext context) {
    if (examName == 'LGS') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const SessionSelectionScreen()),
        (route) => false,
      );
    } else if (['TYT', 'AYT', 'YDT'].contains(examName) || examName == 'YKS') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const YksSessionSelectionScreen(),
        ),
        (route) => false,
      );
    } else if (examName == 'KPSS') {
      // Check type from session title
      final type =
          sessionTitle.contains('LİSANS') && !sessionTitle.contains('ÖN')
          ? 'LİSANS'
          : 'ÖN LİSANS';
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => KpssSessionSelectionScreen(type: type),
        ),
        (route) => false,
      );
    } else {
      // Fallback to Exam Selection
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const ExamSelectionScreen()),
        (route) => false,
      );
    }
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              if (onBackPressed != null) {
                onBackPressed!();
              } else {
                Navigator.pop(context);
              }
            },
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Ayarlar',
            style: GoogleFonts.outfit(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.outfit(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF94A3B8),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            const BoxShadow(
              color: Color(0x08000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDestructive
                    ? const Color(0xFFFEF2F2)
                    : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: isDestructive
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF3B82F6),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing],
            if (trailing == null)
              Icon(Icons.chevron_right_rounded, color: Colors.grey.shade300),
          ],
        ),
      ),
    );
  }

  void _showModeSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Çalışma Modunu Seç',
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 24),
            _buildModeSelectorOption(
              context,
              StudyMode.pomodoro,
              '🍅',
              'Pomodoro',
              '25dk Çalışma + 5dk Mola',
            ),
            const SizedBox(height: 12),
            _buildModeSelectorOption(
              context,
              StudyMode.classic,
              '📚',
              'Klasik Blok',
              '50dk Çalışma + 10dk Mola',
            ),
            const SizedBox(height: 12),
            _buildModeSelectorOption(
              context,
              StudyMode.deepFocus,
              '🎯',
              'Derin Odaklanma',
              '90dk Çalışma + 20dk Mola',
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSelectorOption(
    BuildContext context,
    StudyMode mode,
    String icon,
    String title,
    String desc,
  ) {
    final bool isSelected = currentState.studyMode == mode;
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        if (!isSelected) {
          // Update global state
          final newState = SessionState(
            completedTopics: currentState.completedTopics,
            weeklyPlans: currentState.weeklyPlans,
            dailyStats: currentState.dailyStats,
            startTime: currentState.startTime,
            dailyHours: currentState.dailyHours,
            currentWeekOffset: currentState.currentWeekOffset,
            startDate: currentState.startDate,
            studyMode: mode,
            examDate: currentState.examDate,
          );
          onStateChanged(newState);
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF3B82F6)
                : const Color(0xFFE2E8F0),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? const Color(0xFF3B82F6)
                          : const Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    desc,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded, color: Color(0xFF3B82F6)),
          ],
        ),
      ),
    );
  }

  String _getModeName(StudyMode mode) {
    switch (mode) {
      case StudyMode.pomodoro:
        return 'Pomodoro';
      case StudyMode.classic:
        return 'Klasik';
      case StudyMode.deepFocus:
        return 'Derin Odak';
    }
  }

  String _getModeIcon(StudyMode mode) {
    switch (mode) {
      case StudyMode.pomodoro:
        return '🍅';
      case StudyMode.classic:
        return '📚';
      case StudyMode.deepFocus:
        return '🎯';
    }
  }
}
