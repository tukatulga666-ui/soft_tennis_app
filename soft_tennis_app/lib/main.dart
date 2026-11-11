import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/match/match_schedule_screen.dart';
import 'screens/match/match_score_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/offline_conflicts_screen.dart';
import 'screens/claim_match_screen.dart';
import 'screens/match/match_setup_screen.dart';
import 'screens/match/scoring_details_rules_screen.dart';
import 'screens/referee_dashboard_screen.dart';
import 'screens/referee_management_screen.dart';
import 'screens/standings/standings_screen.dart';
import 'screens/tournaments/tournament_detail_screen.dart';
import 'screens/tournaments/tournament_list_screen.dart';
import 'services/offline_storage.dart';

void main() {
  runApp(const SoftTennisApp());
}

class SoftTennisApp extends StatelessWidget {
  const SoftTennisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Soft Tennis Tournament Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _SessionEntry(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/schedule': (context) => const MatchScheduleScreen(),
        '/match-score': (context) => const MatchScoreScreen(),
        '/admin-dashboard': (context) => const AdminDashboardScreen(),
        '/offline-conflicts': (context) => const OfflineConflictsScreen(),
        '/referee-dashboard': (context) => const RefereeDashboardScreen(),
        '/claim-match': (context) => const ClaimMatchScreen(),
        '/referee-management': (context) => const RefereeManagementScreen(),
        '/tournaments': (context) => const TournamentListScreen(),
        '/tournament-detail': (context) => const TournamentDetailScreen(),
        '/standings': (context) => const StandingsScreen(),
        '/match-setup': (context) => const MatchSetupScreen(),
        '/scoring-rules': (context) => const ScoringDetailsRulesScreen(),
      },
    );
  }
}

class _SessionEntry extends StatefulWidget {
  const _SessionEntry();

  @override
  State<_SessionEntry> createState() => _SessionEntryState();
}

class _SessionEntryState extends State<_SessionEntry> {
  late final Future<Map<String, String>?> _session = OfflineStorage.instance
      .readSession();

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, String>?>(
    future: _session,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          body: Center(
            child: Text(
              'Нэвтрэлтийн мэдээлэл уншиж чадсангүй: ${snapshot.error}',
            ),
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final session = snapshot.data;
      if (session == null) return const LoginScreen();
      return switch (session['role']) {
        'ADMIN' => const AdminDashboardScreen(),
        'REFEREE' => const RefereeDashboardScreen(),
        _ => const MatchScheduleScreen(),
      };
    },
  );
}
