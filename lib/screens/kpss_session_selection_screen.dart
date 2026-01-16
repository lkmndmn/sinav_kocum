import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main_navigation.dart';
import '../models/plan_models.dart';
import '../services/storage_service.dart';
import '../data/curriculum_data.dart';

class KpssSessionSelectionScreen extends StatefulWidget {
  final String type; // 'LİSANS' or 'ÖN LİSANS'

  const KpssSessionSelectionScreen({super.key, required this.type});

  @override
  State<KpssSessionSelectionScreen> createState() =>
      _KpssSessionSelectionScreenState();
}

class _KpssSessionSelectionScreenState
    extends State<KpssSessionSelectionScreen> {
  late final Map<String, SessionState> sessionStates;

  @override
  void initState() {
    super.initState();
    sessionStates = {
      'Genel Yetenek': SessionState.initial(),
      'Genel Kültür': SessionState.initial(),
    };
  }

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
                      'KPSS ${widget.type} Oturumu',
                      style: GoogleFonts.outfit(
                        fontSize: 28,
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
                      title: 'Genel Yetenek',
                      subtitle: 'Türkçe, Matematik',
                      icon: Icons.lightbulb_rounded,
                      gradient: const [Color(0xFF3B82F6), Color(0xFF2563EB)],
                      onTap: () async {
                        final storage = StorageService();
                        final title = 'KPSS ${widget.type} - Genel Yetenek';
                        await storage.saveExamSelection(
                          'KPSS',
                        ); // Save Exam Name
                        await storage.saveSessionTitle(title);
                        await storage.saveSessionState(
                          sessionStates['Genel Yetenek']!,
                        );

                        if (context.mounted) {
                          await Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MainNavigation(
                                examName: 'KPSS',
                                sessionTitle: title,
                                curriculum: widget.type == 'LİSANS'
                                    ? CurriculumData.kpssLisansGy
                                    : CurriculumData.kpssOnLisansGy,
                                initialState: sessionStates['Genel Yetenek']!,
                                initialIndex: 1,
                                onStateChanged: (newState) {
                                  setState(() {
                                    sessionStates['Genel Yetenek'] = newState;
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
                      title: 'Genel Kültür',
                      subtitle: 'Tarih, Coğrafya, Vatandaşlık, Güncel',
                      icon: Icons.public_rounded,
                      gradient: const [Color(0xFFF97316), Color(0xFFEA580C)],
                      onTap: () async {
                        final storage = StorageService();
                        final title = 'KPSS ${widget.type} - Genel Kültür';
                        await storage.saveExamSelection(
                          'KPSS',
                        ); // Save Exam Name
                        await storage.saveSessionTitle(title);
                        await storage.saveSessionState(
                          sessionStates['Genel Kültür']!,
                        );

                        if (context.mounted) {
                          await Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MainNavigation(
                                examName: 'KPSS',
                                sessionTitle: title,
                                curriculum: widget.type == 'LİSANS'
                                    ? CurriculumData.kpssLisansGk
                                    : CurriculumData.kpssOnLisansGk,
                                initialState: sessionStates['Genel Kültür']!,
                                initialIndex: 1,
                                onStateChanged: (newState) {
                                  setState(() {
                                    sessionStates['Genel Kültür'] = newState;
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
              'KPSS 2026',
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
