import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/exam_selection_screen.dart';
import 'screens/main_navigation.dart';
import 'services/storage_service.dart';
import 'data/curriculum_data.dart';

void main() {
  initializeDateFormatting('tr_TR', null).then((_) {
    runApp(const SinavKocumApp());
  });
}

class SinavKocumApp extends StatelessWidget {
  const SinavKocumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sınav Koçum',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.outfitTextTheme(),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F172A)),
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('tr', 'TR')],
      locale: const Locale('tr', 'TR'),
      home: const StartupLogic(),
    );
  }
}

class StartupLogic extends StatefulWidget {
  const StartupLogic({super.key});

  @override
  State<StartupLogic> createState() => _StartupLogicState();
}

class _StartupLogicState extends State<StartupLogic> {
  @override
  void initState() {
    super.initState();
    _checkPersistence();
  }

  Future<void> _checkPersistence() async {
    // Add a small delay to show splash if needed, or just run
    await Future.delayed(const Duration(milliseconds: 500));

    final storage = StorageService();
    final examName = await storage.getExamSelection();
    final sessionTitle = await storage.getSessionTitle();
    final sessionState = await storage.getSessionState();

    if (examName != null &&
        sessionTitle != null &&
        sessionState != null &&
        mounted) {
      // Data exists, go to MainNavigation (Home Screen)
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => MainNavigation(
            examName: examName,
            sessionTitle: sessionTitle,
            // We need to pass the correct curriculum based on exam?
            // Actually, we don't persist curriculum.
            // But MainNavigation needs it.
            // We can reconstruct it or store a simpler version.
            // For now, let's load specific curriculum maps or pass empty if we rely on stored plans?
            // Wait, MainNavigation passes curriculum to children.
            // This is a bit tricky. We need the curriculum map corresponding to the session.
            // I should refactor curriculum to be importable or static.
            curriculum: _getCurriculumForSession(sessionTitle),
            initialState: sessionState,
            onStateChanged: (newState) async {
              await storage.saveSessionState(newState);
            },
          ),
        ),
      );
    } else if (mounted) {
      // specific flow: First Run -> ExamSelection
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const ExamSelectionScreen()),
      );
    }
  }

  Map<String, List<String>> _getCurriculumForSession(String sessionTitle) {
    return CurriculumData.getBySessionTitle(sessionTitle);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
