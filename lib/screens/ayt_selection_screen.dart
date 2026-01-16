import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main_navigation.dart';
import '../models/plan_models.dart';
import '../services/storage_service.dart';
import '../data/curriculum_data.dart';

class AytSelectionScreen extends StatefulWidget {
  const AytSelectionScreen({super.key});

  @override
  State<AytSelectionScreen> createState() => _AytSelectionScreenState();
}

class _AytSelectionScreenState extends State<AytSelectionScreen> {
  final Map<String, SessionState> sessionStates = {
    'AYT Sayısal': SessionState.initial(),
    'AYT Eşit Ağırlık': SessionState.initial(),
    'AYT Sözel': SessionState.initial(),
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
                      'AYT Alanı Seç',
                      style: GoogleFonts.outfit(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Lütfen çalışma planını oluşturmak istediğin alanı seç.',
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
                    _buildAreaCard(
                      context,
                      title: 'SAYISAL',
                      subtitle: 'Matematik, Fen Bilimleri',
                      icon: Icons.science_rounded,
                      gradient: const [Color(0xFFEF4444), Color(0xFFB91C1C)],
                      onTap: () async {
                        final storage = StorageService();
                        await storage.saveSessionTitle('AYT Sayısal');
                        await storage.saveSessionState(
                          sessionStates['AYT Sayısal']!,
                        );

                        if (context.mounted) {
                          await Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MainNavigation(
                                examName: 'AYT',
                                sessionTitle: 'AYT Sayısal',
                                curriculum: CurriculumData.aytSayisal,
                                initialState: sessionStates['AYT Sayısal']!,
                                initialIndex: 1,
                                onStateChanged: (newState) {
                                  setState(() {
                                    sessionStates['AYT Sayısal'] = newState;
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
                    _buildAreaCard(
                      context,
                      title: 'EŞİT AĞIRLIK',
                      subtitle: 'Matematik, Edebiyat, Sosyal-1',
                      icon: Icons.balance_rounded,
                      gradient: const [Color(0xFFF59E0B), Color(0xFFD97706)],
                      onTap: () async {
                        final storage = StorageService();
                        await storage.saveSessionTitle('AYT Eşit Ağırlık');
                        await storage.saveSessionState(
                          sessionStates['AYT Eşit Ağırlık']!,
                        );

                        if (context.mounted) {
                          await Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MainNavigation(
                                examName: 'AYT',
                                sessionTitle: 'AYT Eşit Ağırlık',
                                curriculum: CurriculumData.aytEsitAgirlik,
                                initialState:
                                    sessionStates['AYT Eşit Ağırlık']!,
                                initialIndex: 1,
                                onStateChanged: (newState) {
                                  setState(() {
                                    sessionStates['AYT Eşit Ağırlık'] =
                                        newState;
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
                    _buildAreaCard(
                      context,
                      title: 'SÖZEL',
                      subtitle: 'Edebiyat, Sosyal-1, Sosyal-2',
                      icon: Icons.history_edu_rounded,
                      gradient: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                      onTap: () async {
                        final storage = StorageService();
                        await storage.saveSessionTitle('AYT Sözel');
                        await storage.saveSessionState(
                          sessionStates['AYT Sözel']!,
                        );

                        if (context.mounted) {
                          await Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MainNavigation(
                                examName: 'AYT',
                                sessionTitle: 'AYT Sözel',
                                curriculum: CurriculumData.aytSozel,
                                initialState: sessionStates['AYT Sözel']!,
                                initialIndex: 1,
                                onStateChanged: (newState) {
                                  setState(() {
                                    sessionStates['AYT Sözel'] = newState;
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
              'AYT 2026',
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

  Widget _buildAreaCard(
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
