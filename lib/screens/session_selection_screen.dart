import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/storage_service.dart';
import 'main_navigation.dart';
import '../models/plan_models.dart';

class SessionSelectionScreen extends StatefulWidget {
  const SessionSelectionScreen({super.key});

  @override
  State<SessionSelectionScreen> createState() => _SessionSelectionScreenState();
}

class _SessionSelectionScreenState extends State<SessionSelectionScreen> {
  // Global states for both sessions
  final Map<String, SessionState> sessionStates = {
    '1. OTURUM (Sözel)': SessionState.initial(),
    '2. OTURUM (Sayısal)': SessionState.initial(),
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
                      'LGS Oturumu Seç',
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
                      title: '1. OTURUM (Sözel)',
                      subtitle:
                          'Türkçe, Din Kültürü, İnkılap Tarihi, İngilizce',
                      icon: Icons.menu_book_rounded,
                      gradient: const [Color(0xFF3B82F6), Color(0xFF2563EB)],
                      curriculum: {
                        'Türkçe': [
                          'Fiilimsiler',
                          'Cümle Öğeleri',
                          'Yazım Kuralları',
                          'Noktalama İşaretleri',
                          'Paragrafta Anlam',
                          'Sözcükte Anlam',
                          'Cümlede Anlam',
                          'Metin Türleri',
                          'Anlatım Bozuklukları',
                        ],
                        'T.C. İnkılap Tarihi': [
                          'Bir Kahraman Doğuyor',
                          'Milli Uyanış',
                          'Ya İstiklal Ya Ölüm',
                          'Atatürkçülük ve Çağdaşlaşan Türkiye',
                          'Demokratikleşme Çabaları',
                          'Atatürk Dönemi Dış Politika',
                          'Atatürk’ün Ölümü ve Sonrası',
                        ],
                        'Din Kültürü': [
                          'Kader İnancı',
                          'Zekat ve Sadaka',
                          'Din ve Hayat',
                          'Hz. Muhammed’in Örnekliği',
                          'Kuranı Kerim ve Özellikleri',
                        ],
                        'İngilizce': [
                          'Friendship',
                          'Teen Life',
                          'In The Kitchen',
                          'On The Phone',
                          'The Internet',
                          'Adventures',
                          'Tourism',
                          'Chores',
                          'Science',
                          'Natural Forces',
                        ],
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildSessionCard(
                      context,
                      title: '2. OTURUM (Sayısal)',
                      subtitle: 'Matematik, Fen Bilimleri',
                      icon: Icons.calculate_rounded,
                      gradient: const [Color(0xFFF97316), Color(0xFFEA580C)],
                      curriculum: {
                        'Matematik': [
                          'Çarpanlar ve Katlar',
                          'Üslü İfadeler',
                          'Kareköklü İfadeler',
                          'Veri Analizi',
                          'Olasılık',
                          'Cebirsel İfadeler',
                          'Doğrusal Denklemler',
                          'Eşitsizlikler',
                          'Üçgenler',
                          'Eşlik ve Benzerlik',
                          'Dönüşüm Geometrisi',
                          'Geometrik Cisimler',
                        ],
                        'Fen Bilimleri': [
                          'Mevsimler ve İklim',
                          'DNA ve Genetik Kod',
                          'Basınç',
                          'Madde ve Endüstri',
                          'Basit Makineler',
                          'Enerji Dönüşümleri',
                          'Elektrik Yükleri',
                        ],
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
              'LGS 2026',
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
    required Map<String, List<String>> curriculum,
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
          onTap: () async {
            // Save selection and initial state
            final storage = StorageService();
            await storage.saveSessionTitle(title);
            await storage.saveSessionState(sessionStates[title]!);

            if (context.mounted) {
              // Navigate to main navigation with bottom bar, defaulting to Study Plan (index 2)
              await Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => MainNavigation(
                    examName: 'LGS',
                    sessionTitle: title,
                    curriculum: curriculum,
                    initialState: sessionStates[title]!,
                    initialIndex: 1, // Go to Subjects Screen first
                    onStateChanged: (newState) {
                      setState(() {
                        sessionStates[title] = newState;
                      });
                      StorageService().saveSessionState(newState);
                    },
                  ),
                ),
                (route) =>
                    false, // Remove back stack so they can't go back to selection
              );
            }
          },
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
