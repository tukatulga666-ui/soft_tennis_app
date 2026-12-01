import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../providers/app_session.dart';
import '../../screens/admin/admin_dashboard_screen.dart';
import '../../screens/admin/offline_conflicts_screen.dart';
import '../../screens/admin/user_management_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/password_reset_screen.dart';
import '../../screens/claim_match_screen.dart';
import '../../screens/match/match_schedule_screen.dart';
import '../../screens/match/match_score_screen.dart';
import '../../screens/match/match_setup_screen.dart';
import '../../screens/match/scoring_details_rules_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/referee_dashboard_screen.dart';
import '../../screens/referee_management_screen.dart';
import '../../screens/standings/standings_screen.dart';
import '../../screens/tournaments/tournament_detail_screen.dart';
import '../../screens/tournaments/tournament_list_screen.dart';
import '../../screens/home/home_screen.dart';
import '../widgets/adaptive_scaffold.dart';

const _roleLocations = <String, Set<String>>{
  'ADMIN': {
    '/admin-dashboard',
    '/schedule',
    '/match-score',
    '/scoring-rules',
    '/tournaments',
    '/tournament-detail',
    '/standings',
    '/referee-management',
    '/offline-conflicts',
    '/user-management',
    '/profile',
  },
  'REFEREE': {
    '/referee-dashboard',
    '/match-setup',
    '/schedule',
    '/match-score',
    '/claim-match',
    '/tournaments',
    '/tournament-detail',
    '/standings',
    '/profile',
  },
  'USER': {
    '/home',
    '/schedule',
    '/tournaments',
    '/tournament-detail',
    '/standings',
    '/profile',
  },
};

const _knownLocations = {
  '/',
  '/loading',
  '/login',
  '/password-reset',
  '/forbidden',
  '/not-found',
  '/admin-dashboard',
  '/schedule',
  '/match-score',
  '/match-setup',
  '/scoring-rules',
  '/tournaments',
  '/tournament-detail',
  '/standings',
  '/referee-management',
  '/offline-conflicts',
  '/user-management',
  '/referee-dashboard',
  '/claim-match',
  '/home',
  '/profile',
};

bool isLocationAllowedForRole(String role, String location) =>
    _roleLocations[role]?.contains(location) ?? false;

String? _firstPath(String location) {
  final path = Uri.tryParse(location)?.path;
  return path == null || path.isEmpty ? '/' : path;
}

GoRouter createAppRouter(AppSession session) => GoRouter(
  initialLocation: '/loading',
  refreshListenable: session,
  redirect: (context, state) {
    final location = state.uri.path;
    const publicLocations = {'/login', '/password-reset'};

    if (!session.initialized) {
      if (location == '/loading') return null;
      return '/loading?from=${Uri.encodeComponent(state.uri.toString())}';
    }
    if (session.initializationError != null) {
      return location == '/loading' ? null : '/loading';
    }
    if (!_knownLocations.contains(location)) return '/not-found';
    if (location == '/') {
      return locationForRole(session.role);
    }
    if (location == '/loading') {
      final requested = state.uri.queryParameters['from'];
      final requestedPath = requested == null ? null : _firstPath(requested);
      if (session.isAuthenticated &&
          requested != null &&
          requestedPath != null &&
          isLocationAllowedForRole(session.role!, requestedPath)) {
        return requested;
      }
      return session.isAuthenticated ? locationForRole(session.role) : '/login';
    }
    if (publicLocations.contains(location)) {
      return session.isAuthenticated ? locationForRole(session.role) : null;
    }
    if (location == '/forbidden') {
      return session.isAuthenticated ? null : '/login';
    }
    if (location == '/not-found') return null;
    if (session.isAuthenticated && session.role != 'ADMIN') {
      return '/forbidden';
    }
    if (!session.isAuthenticated) {
      return '/login?from=${Uri.encodeComponent(state.uri.toString())}';
    }
    if (!isLocationAllowedForRole(session.role!, location)) {
      return '/forbidden';
    }
    return null;
  },
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Хуудас олдсонгүй')),
    body: Center(
      child: TextButton(
        onPressed: () => context.go(locationForRole(session.role)),
        child: const Text('Нүүр хуудас руу буцах'),
      ),
    ),
  ),
  routes: [
    GoRoute(
      path: '/loading',
      builder: (context, state) => _SessionLoadingScreen(session: session),
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/password-reset',
      builder: (context, state) => const PasswordResetScreen(),
    ),
    GoRoute(
      path: '/forbidden',
      builder: (context, state) => _ForbiddenScreen(session: session),
    ),
    GoRoute(
      path: '/not-found',
      builder: (context, state) => _NotFoundScreen(session: session),
    ),
    ShellRoute(
      builder: (context, state, child) => AdaptiveScaffold(
        role: session.role!,
        location: state.uri.path,
        child: child,
      ),
      routes: [
        GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/schedule',
          builder: (context, state) => MatchScheduleScreen(
            initialTournamentId: state.extra is String
                ? state.extra as String
                : null,
          ),
        ),
        GoRoute(
          path: '/match-score',
          builder: (context, state) =>
              MatchScoreScreen(initialMatchId: state.extra as String?),
        ),
        GoRoute(
          path: '/admin-dashboard',
          builder: (context, state) => const AdminDashboardScreen(),
        ),
        GoRoute(
          path: '/offline-conflicts',
          builder: (context, state) => const OfflineConflictsScreen(),
        ),
        GoRoute(
          path: '/user-management',
          builder: (context, state) => const UserManagementScreen(),
        ),
        GoRoute(
          path: '/referee-dashboard',
          builder: (context, state) => const RefereeDashboardScreen(),
        ),
        GoRoute(
          path: '/claim-match',
          builder: (context, state) => const ClaimMatchScreen(),
        ),
        GoRoute(
          path: '/referee-management',
          builder: (context, state) => const RefereeManagementScreen(),
        ),
        GoRoute(
          path: '/tournaments',
          builder: (context, state) => const TournamentListScreen(),
        ),
        GoRoute(
          path: '/tournament-detail',
          builder: (context, state) => TournamentDetailScreen(
            tournamentId: state.extra is String ? state.extra as String : null,
          ),
        ),
        GoRoute(
          path: '/standings',
          builder: (context, state) => StandingsScreen(
            tournamentId: state.extra is String ? state.extra as String : null,
          ),
        ),
        GoRoute(
          path: '/match-setup',
          builder: (context, state) => const MatchSetupScreen(),
        ),
        GoRoute(
          path: '/scoring-rules',
          builder: (context, state) => const ScoringDetailsRulesScreen(),
        ),
      ],
    ),
  ],
);

class _SessionLoadingScreen extends StatelessWidget {
  const _SessionLoadingScreen({required this.session});

  final AppSession session;

  @override
  Widget build(BuildContext context) {
    final error = session.initializationError;
    return Scaffold(
      body: Center(
        child: error == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Нэвтрэлтийн мэдээллийг шалгаж чадсангүй: $error'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: session.initialize,
                    child: const Text('Дахин оролдох'),
                  ),
                ],
              ),
      ),
    );
  }
}

class _ForbiddenScreen extends StatelessWidget {
  const _ForbiddenScreen({required this.session});

  final AppSession session;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Хандах эрхгүй')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline, size: 40),
          const SizedBox(height: 12),
          const Text('Администраторын эрхээр нэвтрэх шаардлагатай.'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => logoutAndNavigate(context),
            child: const Text('Гарах'),
          ),
        ],
      ),
    ),
  );
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen({required this.session});

  final AppSession session;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Хуудас олдсонгүй')),
    body: Center(
      child: FilledButton(
        onPressed: () => context.go(locationForRole(session.role)),
        child: const Text('Нүүр хуудас руу буцах'),
      ),
    ),
  );
}
