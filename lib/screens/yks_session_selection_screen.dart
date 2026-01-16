import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main_navigation.dart';
import 'ayt_selection_screen.dart';
import '../models/plan_models.dart';
import '../services/storage_service.dart';
import '../data/curriculum_data.dart';

class YksSessionSelectionScreen extends StatefulWidget {
  const YksSessionSelectionScreen({super.key});

  @override
  State<YksSessionSelectionScreen> createState() =>
      _YksSessionSelectionScreenState();
}

class _YksSessionSelectionScreenState extends State<YksSessionSelectionScreen> {
  final Map<String, SessionState> sessionStates = {
    'TYT': SessionState.initial(),
    'YDT': SessionState.initial(),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildAppBar(context),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YKS Oturumu Seç',
                      style: GoogleFonts.outfit(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Lütfen çalışma planını oluşturmak istediğin oturumu seç.',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        color: const Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    _buildSessionCard(
                      context,
                      title: 'TYT',
                      subtitle: 'Temel Yeterlilik Testi',
                      icon: Icons.auto_stories_rounded,
                      gradient: const [Color(0xFF3B82F6), Color(0xFF2563EB)],
                      onTap: () async {
                        // Save selection and initial state
                        final storage = StorageService();
                        await storage.saveExamSelection(
                          'YKS',
                        ); // Explicitly save Exam Name
                        await storage.saveSessionTitle('TYT');
                        await storage.saveSessionState(sessionStates['TYT']!);

                        if (context.mounted) {
                          await Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MainNavigation(
                                examName:
                                    'TYT', // Or keep as YKS? The design implies 'TYT' becomes the focus. Let's keep consistency.
                                sessionTitle: 'TYT',
                                curriculum: CurriculumData.tyt,
                                initialState: sessionStates['TYT']!,
                                initialIndex: 1,
                                onStateChanged: (newState) {
                                  setState(() {
                                    sessionStates['TYT'] = newState;
                                  });
                                  StorageService().saveSessionState(newState);
                                },
                              ),
                            ),
                            (route) => false,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildSessionCard(
                      context,
                      title: 'AYT',
                      subtitle: 'Alan Yeterlilik Testleri',
                      icon: Icons.psychology_rounded,
                      gradient: const [Color(0xFFF97316), Color(0xFFEA580C)],
                      onTap: () {
                        // Navigation to AYT sub-selection doesn't need save yet,
                        // the save happens in AytSelectionScreen.
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AytSelectionScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildSessionCard(
                      context,
                      title: 'YDT',
                      subtitle: 'Yabancı Dil Testi',
                      icon: Icons.translate_rounded,
                      gradient: const [Color(0xFF10B981), Color(0xFF059669)],
                      onTap: () async {
                        // Save selection and initial state
                        final storage = StorageService();
                        await storage.saveExamSelection(
                          'YKS',
                        ); // Explicitly save Exam Name
                        await storage.saveSessionTitle('YDT');
                        await storage.saveSessionState(sessionStates['YDT']!);

                        if (context.mounted) {
                          await Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MainNavigation(
                                examName: 'YDT', // User wants this context
                                sessionTitle: 'YDT',
                                curriculum: CurriculumData.ydt,
                                initialState: sessionStates['YDT']!,
                                initialIndex: 1,
                                onStateChanged: (newState) {
                                  setState(() {
                                    sessionStates['YDT'] = newState;
                                  });
                                  StorageService().saveSessionState(newState);
                                },
                              ),
                            ),
                            (route) => false,
                          );
                        }
                      },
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

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Text(
              'YKS 2026',
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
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
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(icon, color: Colors.white, size: 32),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
