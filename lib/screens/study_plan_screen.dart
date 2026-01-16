import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/plan_models.dart';
import '../services/plan_engine.dart';
import 'package:intl/intl.dart';

class StudyPlanScreen extends StatefulWidget {
  final String mainTitle;
  final StudyMode studyMode;
  final Map<String, List<String>> curriculum;
  final List<String> completedTopics;
  final DateTime startDate;
  final Map<int, List<DayPlan>> weeklyPlans;
  final TimeOfDay initialStartTime;
  final int initialDailyHours;
  final int initialWeekOffset;
  final DateTime? initialExamDate;
  final Function(
    Map<int, List<DayPlan>>,
    TimeOfDay,
    int,
    int,
    DateTime?,
    StudyMode, // Added StudyMode
  )
  onPlanUpdated;
  final VoidCallback? onBackPressed;

  const StudyPlanScreen({
    super.key,
    required this.mainTitle,
    required this.studyMode,
    required this.curriculum,
    this.completedTopics = const [],
    required this.startDate,
    required this.weeklyPlans,
    required this.initialStartTime,
    required this.initialDailyHours,
    required this.initialWeekOffset,
    this.initialExamDate,

    required this.onPlanUpdated,
    this.onBackPressed,
  });

  @override
  State<StudyPlanScreen> createState() => _StudyPlanScreenState();
}

class _StudyPlanScreenState extends State<StudyPlanScreen> {
  int selectedDayIndex = 0;
  late TimeOfDay startTime;
  late int dailyHours;
  late int currentWeekOffset;
  DateTime? examDate;
  late StudyMode currentMode; // Local state for mode
  late Map<int, List<DayPlan>> localWeeklyPlans;

  @override
  void initState() {
    super.initState();
    startTime = widget.initialStartTime;
    dailyHours = widget.initialDailyHours;
    currentWeekOffset = widget.initialWeekOffset;
    examDate = widget.initialExamDate;
    currentMode = widget.studyMode; // Initialize local mode
    localWeeklyPlans = Map.from(widget.weeklyPlans);

    // _ensurePlanForCurrentWeek(); // Removed auto-generation
  }

  @override
  void didUpdateWidget(StudyPlanScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weeklyPlans != widget.weeklyPlans) {
      setState(() {
        localWeeklyPlans = Map.from(widget.weeklyPlans);
      });
    }
    if (oldWidget.studyMode != widget.studyMode) {
      setState(() {
        currentMode = widget.studyMode;
      });
    }
  }

  void _ensurePlanForCurrentWeek() {
    if (!localWeeklyPlans.containsKey(currentWeekOffset)) {
      _generatePlanForCurrentWeek();
    }
  }

  void _generatePlanForCurrentWeek({bool randomize = false}) {
    setState(() {
      localWeeklyPlans[currentWeekOffset] = PlanEngine.generateWeeklyPlan(
        widget.curriculum,
        startHour: startTime.hour,
        startMinute: startTime.minute,
        totalHours: dailyHours,
        startDate: widget.startDate,
        weekOffset: currentWeekOffset,
        completedTopics: widget.completedTopics,
        studyMode: currentMode, // Use local mode
        randomize: randomize,
      );
      _syncToParent();
    });
  }

  void _syncToParent() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onPlanUpdated(
          localWeeklyPlans,
          startTime,
          dailyHours,
          currentWeekOffset,
          examDate,
          currentMode, // Pass local mode
        );
      }
    });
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

  String _getModeName(StudyMode mode) {
    switch (mode) {
      case StudyMode.pomodoro:
        return 'POMODORO';
      case StudyMode.classic:
        return 'KLASİK BLOK';
      case StudyMode.deepFocus:
        return 'DERİN ODAKLANMA';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if plan exists for current week
    if (!localWeeklyPlans.containsKey(currentWeekOffset)) {
      return Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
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
                _buildAppBar(context),
                Expanded(child: _buildEmptyState()),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE0E7FF), Color(0xFFF1F5F9)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              _buildAppBar(context),
              _buildSettingsSection(),
              _buildDaySelector(),
              _buildActionButtons(),
              Expanded(child: _buildPlanTable()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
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
              color: Color(0xFF1E293B),
            ),
          ),

          Expanded(
            child: Column(
              children: [
                Text(
                  'Çalışma Programı',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                Text(
                  '${widget.mainTitle} - ${currentWeekOffset + 1}. HAFTA',
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF3B82F6),
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => _showModeSelector(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              constraints: const BoxConstraints(
                maxWidth: 160,
              ), // Constraint width
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _getModeIcon(currentMode), // Use local mode
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _getModeName(currentMode), // Use local mode
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 11, // Slightly smaller font
                        fontWeight: FontWeight.w800, // Bolder
                        color: const Color(0xFF3B82F6), // Blue color
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: Color(0xFF3B82F6),
                  ),
                ],
              ),
            ),
          ),
          // Removed SizedBox(width: 48) here as it was causing layout issues with the new InkWell structure.
          // The original code had a SizedBox(width: 48) after the InkWell, which is now inside the InkWell.
          // Re-adding a SizedBox(width: 48) at the end of the Row to balance the back button.
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildSettingChip(
            icon: Icons.access_time_rounded,
            label: startTime.format(context),
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: startTime,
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
              if (time != null) {
                setState(() {
                  startTime = time;
                  if (localWeeklyPlans.containsKey(currentWeekOffset)) {
                    _generatePlanForCurrentWeek();
                  } else {
                    _syncToParent();
                  }
                });
              }
            },
          ),
          const SizedBox(width: 12),
          _buildSettingChip(
            icon: Icons.hourglass_top_rounded,
            label: '$dailyHours Saat/Gün',
            onTap: () {
              // Simple dialog for hours
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Günlük Çalışma Süresi'),
                  content: DropdownButton<int>(
                    value: dailyHours,
                    items: List.generate(12, (i) => i + 1)
                        .map(
                          (h) => DropdownMenuItem(
                            value: h,
                            child: Text('$h Saat'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          dailyHours = val;
                          if (localWeeklyPlans.containsKey(currentWeekOffset)) {
                            _generatePlanForCurrentWeek();
                          } else {
                            _syncToParent();
                          }
                        });
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          _buildSettingChip(
            icon: Icons.calendar_today_rounded,
            label: examDate != null
                ? DateFormat('d MMM', 'tr_TR').format(examDate!)
                : 'Sınav Tarihi',
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: examDate ?? now.add(const Duration(days: 30)),
                firstDate: now,
                lastDate: now.add(const Duration(days: 365 * 2)),
                builder: (context, child) => Theme(
                  data: ThemeData.light().copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: Color(0xFF3B82F6),
                    ),
                  ),
                  child: child!,
                ),
              );
              if (picked != null) {
                setState(() {
                  examDate = picked;
                  _syncToParent();
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: const Color(0xFF64748B)),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDaySelector() {
    final List<String> shortDays = [
      'Pzt',
      'Sal',
      'Çar',
      'Per',
      'Cum',
      'Cmt',
      'Paz',
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      margin: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (index) {
          bool isSelected = selectedDayIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedDayIndex = index),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF3B82F6) : Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: const Color(0xFF3B82F6).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  shortDays[index],
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildPillButton(
                  onTap: () {
                    if (currentWeekOffset > 0) {
                      setState(() {
                        currentWeekOffset--;
                        _ensurePlanForCurrentWeek();
                        _syncToParent();
                      });
                    }
                  },
                  icon: Icons.arrow_back_rounded,
                  text: 'ÖNCEKİ HAFTA',
                  color: const Color(0xFF64748B),
                  enabled: currentWeekOffset > 0,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildPillButton(
                  onTap: () {
                    setState(() {
                      currentWeekOffset++;
                      _ensurePlanForCurrentWeek();
                      _syncToParent();
                    });
                  },
                  icon: Icons.arrow_forward_rounded,
                  text: 'SONRAKİ HAFTA',
                  color: const Color(0xFFF97316),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildPillButton(
            onTap: () {
              _generatePlanForCurrentWeek(randomize: true);
            },
            icon: Icons.refresh_rounded,
            text: 'PROGRAMI YENİDEN OLUŞTUR',
            color: const Color(0xFF10B981),
          ),
        ],
      ),
    );
  }

  Widget _buildPillButton({
    required VoidCallback onTap,
    required IconData icon,
    required String text,
    required Color color,
    bool enabled = true,
  }) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.4,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.3), width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  text,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlanTable() {
    final dayPlan = localWeeklyPlans[currentWeekOffset]![selectedDayIndex];
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      itemCount: dayPlan.blocks.length,
      itemBuilder: (context, index) {
        final block = dayPlan.blocks[index];
        bool isStudy = block.type == BlockType.study;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: isStudy
                ? Border.all(color: Colors.blue.withOpacity(0.1), width: 2)
                : null,
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(
                  width: 75,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: isStudy
                        ? const Color(0xFFEFF6FF)
                        : const Color(0xFFF8FAFC),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      bottomLeft: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('HH:mm').format(block.startTime),
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: isStudy
                              ? const Color(0xFF3B82F6)
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                      Text(
                        DateFormat('d MMM', 'tr_TR').format(block.startTime),
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          block.type == BlockType.study ? block.subject : 'ARA',
                          style: GoogleFonts.outfit(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: isStudy
                                ? const Color(0xFFF97316)
                                : const Color(0xFF10B981),
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          block.topic,
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (isStudy)
                  const Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: Icon(
                      Icons.timer_outlined,
                      color: Color(0xFFDBEAFE),
                      size: 28,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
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
              StudyMode.pomodoro,
              '🍅',
              'Pomodoro',
              '25dk Çalışma + 5dk Mola',
            ),
            const SizedBox(height: 12),
            _buildModeSelectorOption(
              StudyMode.classic,
              '📚',
              'Klasik Blok',
              '50dk Çalışma + 10dk Mola',
            ),
            const SizedBox(height: 12),
            _buildModeSelectorOption(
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
    StudyMode mode,
    String icon,
    String title,
    String desc,
  ) {
    final bool isSelected = currentMode == mode;
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        if (!isSelected) {
          setState(() {
            currentMode = mode;
            // Only regenerate if plan exists
            if (localWeeklyPlans.containsKey(currentWeekOffset)) {
              _generatePlanForCurrentWeek();
            }
          });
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.calendar_today_rounded,
              size: 48,
              color: Color(0xFF3B82F6),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Henüz Program Oluşturulmadı',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Dersler sayfasından kendinize uygun\nçalışma modunu seçip programınızı oluşturabilirsiniz.',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          // We can optionally add a button here to go to Subjects, or just let them use the generic tabs.
        ],
      ),
    );
  }
}
