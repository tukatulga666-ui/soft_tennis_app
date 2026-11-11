import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../services/api_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _api = ApiService.instance;
  List<Map<String, dynamic>> _tournaments = [];
  List<Map<String, dynamic>> _matches = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final tournaments = await _api.getTournaments();
      final matchLists = await Future.wait(
        tournaments
            .map((item) => item['id']?.toString())
            .whereType<String>()
            .map(_api.getMatchesByTournament),
      );
      if (!mounted) return;
      setState(() {
        _tournaments = tournaments;
        _matches = matchLists.expand((matches) => matches).toList();
        _loading = false;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    await _api.logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  Map<String, dynamic>? get _activeMatch {
    for (final match in _matches) {
      if (match['status'] == 'ONGOING') return match;
    }
    return null;
  }

  void _openMatch(Map<String, dynamic> match) {
    final tournamentId = match['tournamentId']?.toString();
    if (tournamentId != null) {
      Navigator.pushNamed(
        context,
        '/tournament-detail',
        arguments: tournamentId,
      );
    } else {
      Navigator.pushNamed(context, '/schedule');
    }
  }

  @override
  Widget build(BuildContext context) {
    final liveMatches = _matches
        .where((match) => match['status'] == 'ONGOING')
        .length;
    final conflicts = _matches
        .where((match) => match['status'] == 'CONFLICT_PENDING')
        .length;
    final completed = _matches
        .where(
          (match) =>
              match['status'] == 'COMPLETED' || match['status'] == 'FINISHED',
        )
        .length;
    final activeMatch = _activeMatch;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Удирдлагын самбар'),
        actions: [
          IconButton(
            tooltip: 'Шинэчлэх',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Гарах',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _AdminMessage(
              icon: Icons.cloud_off_outlined,
              title: 'Самбар ачаалж чадсангүй',
              message: _error!,
              onRetry: _load,
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  _AdminHero(
                    tournamentCount: _tournaments.length,
                    matchCount: _matches.length,
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.65,
                    children: [
                      _MetricCard(
                        title: 'ТЭМЦЭЭН',
                        value: '${_tournaments.length}',
                        caption: 'Бүртгэлтэй',
                        icon: Icons.emoji_events_outlined,
                        color: AppColors.secondary,
                      ),
                      _MetricCard(
                        title: 'ТОГЛОЛТ',
                        value: '${_matches.length}',
                        caption: '$completed дууссан',
                        icon: Icons.sports_tennis,
                        color: AppColors.primaryContainer,
                      ),
                      _MetricCard(
                        title: 'ШУУД',
                        value: '$liveMatches',
                        caption: 'Явагдаж буй',
                        icon: Icons.circle,
                        color: AppColors.accent,
                      ),
                      _MetricCard(
                        title: 'ЗӨРЧИЛ',
                        value: '$conflicts',
                        caption: 'Шийдвэр хүлээж буй',
                        icon: Icons.sync_problem_outlined,
                        color: conflicts > 0
                            ? AppColors.warning
                            : AppColors.muted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _SectionHeader(
                    title: 'Шууд тоглолтууд',
                    actionLabel: 'Хуваарь',
                    onAction: () => Navigator.pushNamed(context, '/schedule'),
                  ),
                  if (activeMatch == null)
                    const _AdminEmpty(
                      icon: Icons.event_available_outlined,
                      message: 'Одоогоор шууд явагдаж буй тоглолт алга.',
                    )
                  else
                    _LiveMatchCard(
                      match: activeMatch,
                      onTap: () => _openMatch(activeMatch),
                    ),
                  const SizedBox(height: 22),
                  Text(
                    'Шуурхай үйлдэл',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  _ActionTile(
                    icon: Icons.add_circle_outline,
                    title: 'Тэмцээн үүсгэх',
                    subtitle: 'Тэмцээний нэр, төрөл, огноо тохируулах',
                    onTap: () => Navigator.pushNamed(context, '/tournaments'),
                  ),
                  _ActionTile(
                    icon: Icons.groups_outlined,
                    title: 'Тэмцээнүүд',
                    subtitle: '${_tournaments.length} тэмцээний мэдээлэл',
                    onTap: () => Navigator.pushNamed(context, '/tournaments'),
                  ),
                  _ActionTile(
                    icon: Icons.badge_outlined,
                    title: 'Шүүгчийн удирдлага',
                    subtitle: 'Тоглолтын шүүгчийн эрх шилжүүлэх',
                    onTap: () =>
                        Navigator.pushNamed(context, '/referee-management'),
                  ),
                  _ActionTile(
                    icon: Icons.sync_problem_outlined,
                    title: 'Offline зөрчил',
                    subtitle: conflicts == 0
                        ? 'Шийдвэр хүлээж буй зөрчил алга'
                        : '$conflicts зөрчил шийдвэр хүлээж байна',
                    onTap: () =>
                        Navigator.pushNamed(context, '/offline-conflicts'),
                    trailing: conflicts == 0
                        ? null
                        : CircleAvatar(
                            radius: 13,
                            backgroundColor: AppColors.warningContainer,
                            child: Text(
                              '$conflicts',
                              style: const TextStyle(
                                color: AppColors.warning,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 22),
                  _SectionHeader(
                    title: 'Тэмцээнүүд',
                    actionLabel: 'Бүгд',
                    onAction: () =>
                        Navigator.pushNamed(context, '/tournaments'),
                  ),
                  if (_tournaments.isEmpty)
                    const _AdminEmpty(
                      icon: Icons.emoji_events_outlined,
                      message: 'Тэмцээн бүртгэгдээгүй байна.',
                    )
                  else
                    ..._tournaments.take(5).map((tournament) {
                      final id = tournament['id']?.toString();
                      return Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.accentContainer,
                            child: Icon(
                              Icons.emoji_events_outlined,
                              color: AppColors.primaryContainer,
                            ),
                          ),
                          title: Text(
                            tournament['title']?.toString() ?? 'Тэмцээн',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${tournament['status'] ?? 'UPCOMING'} • ${(tournament['teams'] as List? ?? const []).length} баг',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: id == null
                              ? null
                              : () => Navigator.pushNamed(
                                  context,
                                  '/tournament-detail',
                                  arguments: id,
                                ),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}

class _AdminHero extends StatelessWidget {
  const _AdminHero({required this.tournamentCount, required this.matchCount});

  final int tournamentCount;
  final int matchCount;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.primary, AppColors.primaryContainer],
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.admin_panel_settings_outlined,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Системийн админ',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                '$tournamentCount тэмцээн • $matchCount тоглолт',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final String caption;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(icon, size: 18, color: color),
            ],
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: color),
          ),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    ),
  );
}

class _LiveMatchCard extends StatelessWidget {
  const _LiveMatchCard({required this.match, required this.onTap});

  final Map<String, dynamic> match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final team1 = match['team1'] as Map?;
    final team2 = match['team2'] as Map?;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.circle, size: 10, color: AppColors.accent),
                  const SizedBox(width: 7),
                  Text(
                    'ШУУД • ТАЛБАЙ ${match['courtNumber'] ?? '-'}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${team1?['name'] ?? 'Баг 1'} vs ${team2?['name'] ?? 'Баг 2'}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                '${match['gamesWonTeam1'] ?? 0} : ${match['gamesWonTeam2'] ?? 0}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.surfaceLow,
        child: Icon(icon, color: AppColors.secondary),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class _AdminEmpty extends StatelessWidget {
  const _AdminEmpty({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Icon(icon, color: AppColors.muted),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

class _AdminMessage extends StatelessWidget {
  const _AdminMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Дахин оролдох'),
            ),
          ],
        ],
      ),
    ),
  );
}
