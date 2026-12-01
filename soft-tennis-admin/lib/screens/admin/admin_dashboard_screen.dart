import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app_theme.dart';
import '../../providers/app_session.dart';
import '../../services/api_service.dart';

int adminDashboardMetricColumns(double width) => width >= 1000 ? 4 : 2;

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key, this.loadDashboard});

  final Future<Map<String, dynamic>> Function(DateTime from, DateTime until)?
  loadDashboard;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _api = ApiService.instance;
  Map<String, dynamic> _dashboard = {};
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
      final now = DateTime.now();
      final from = DateTime(now.year, now.month, now.day);
      final until = from.add(const Duration(days: 1));
      final dashboard =
          await widget.loadDashboard?.call(from, until) ??
          await _api.getAdminDashboard(from: from, until: until);
      if (!mounted) return;
      setState(() {
        _dashboard = dashboard;
        _tournaments = _readList(dashboard, 'tournaments');
        _matches = _readList(dashboard, 'liveMatches');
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

  List<Map<String, dynamic>> _readList(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is! List) return const [];
    return value.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  int _readCount(String key) => _dashboard[key] as int? ?? 0;

  Future<void> _logout() async {
    await logoutAndNavigate(context);
  }

  void _openMatch(Map<String, dynamic> match) {
    final tournamentId = match['tournamentId']?.toString();
    context.push('/schedule', extra: tournamentId);
  }

  @override
  Widget build(BuildContext context) {
    final athleteCount = _readCount('athleteCount');
    final tournamentCount = _readCount('tournamentCount');
    final matchCount = _readCount('matchCount');
    final completed = _readCount('completedMatchCount');
    final liveMatchCount = _readCount('liveMatchCount');
    final conflicts = _readCount('conflictCount');
    final todayMatchCount = _readCount('todayMatchCount');
    final courtWorkload = _readList(_dashboard, 'courtWorkload');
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
                    tournamentCount: tournamentCount,
                    matchCount: matchCount,
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = adminDashboardMetricColumns(
                        constraints.maxWidth,
                      );
                      return GridView.count(
                        crossAxisCount: columns,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: columns == 4 ? 2.1 : 1.25,
                        children: [
                          _MetricCard(
                            title: 'ТАМИРЧИН',
                            value: '$athleteCount',
                            caption: 'Идэвхтэй',
                            icon: Icons.people_outline,
                            color: AppColors.secondary,
                          ),
                          _MetricCard(
                            title: 'ТЭМЦЭЭН',
                            value: '$tournamentCount',
                            caption: 'Бүртгэлтэй',
                            icon: Icons.emoji_events_outlined,
                            color: AppColors.secondary,
                          ),
                          _MetricCard(
                            title: 'ТОГЛОЛТ',
                            value: '$matchCount',
                            caption: '$completed дууссан',
                            icon: Icons.sports_tennis,
                            color: AppColors.primaryContainer,
                          ),
                          _MetricCard(
                            title: 'ШУУД',
                            value: '$liveMatchCount',
                            caption: 'Явагдаж буй',
                            icon: Icons.circle,
                            color: AppColors.accent,
                          ),
                          _MetricCard(
                            title: 'ӨНӨӨДӨР',
                            value: '$todayMatchCount',
                            caption: 'Товлосон тоглолт',
                            icon: Icons.today_outlined,
                            color: AppColors.secondary,
                          ),
                          _MetricCard(
                            title: 'ТАЛБАЙ',
                            value: '${courtWorkload.length}',
                            caption:
                                '${courtWorkload.fold<int>(0, (total, court) => total + (court['matchCount'] as int? ?? 0))} тоглолт хуваарилсан',
                            icon: Icons.stadium_outlined,
                            color: AppColors.primaryContainer,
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
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  _SectionHeader(
                    title: 'Шууд тоглолтууд',
                    actionLabel: 'Хуваарь',
                    onAction: () => context.push('/schedule'),
                  ),
                  if (_matches.isEmpty)
                    const _AdminEmpty(
                      icon: Icons.event_available_outlined,
                      message: 'Одоогоор шууд явагдаж буй тоглолт алга.',
                    )
                  else
                    ..._matches
                        .take(3)
                        .map(
                          (match) => _LiveMatchCard(
                            match: match,
                            onTap: () => _openMatch(match),
                          ),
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
                    onTap: () => context.push('/tournaments'),
                  ),
                  _ActionTile(
                    icon: Icons.groups_outlined,
                    title: 'Тэмцээнүүд',
                    subtitle: '$tournamentCount тэмцээний мэдээлэл',
                    onTap: () => context.push('/tournaments'),
                  ),
                  _ActionTile(
                    icon: Icons.manage_accounts_outlined,
                    title: 'Хэрэглэгчид',
                    subtitle: 'Нэр, имэйл, эрх болон төлөвөөр хайх',
                    onTap: () => context.push('/user-management'),
                  ),
                  _ActionTile(
                    icon: Icons.badge_outlined,
                    title: 'Шүүгчийн удирдлага',
                    subtitle: 'Тоглолтын шүүгчийн эрх шилжүүлэх',
                    onTap: () => context.push('/referee-management'),
                  ),
                  _ActionTile(
                    icon: Icons.sync_problem_outlined,
                    title: 'Offline зөрчил',
                    subtitle: conflicts == 0
                        ? 'Шийдвэр хүлээж буй зөрчил алга'
                        : '$conflicts зөрчил шийдвэр хүлээж байна',
                    onTap: () => context.push('/offline-conflicts'),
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
                    onAction: () => context.push('/tournaments'),
                  ),
                  if (_tournaments.isEmpty)
                    const _AdminEmpty(
                      icon: Icons.emoji_events_outlined,
                      message: 'Тэмцээн бүртгэгдээгүй байна.',
                    )
                  else
                    ..._tournaments.take(5).map((tournament) {
                      final id = tournament['id']?.toString();
                      final teamCount = tournament['teamCount'] as int? ?? 0;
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
                            '${tournament['status'] ?? 'UPCOMING'} • $teamCount баг',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: id == null
                              ? null
                              : () => context.push(
                                  '/tournament-detail',
                                  extra: id,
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
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
          const SizedBox(height: 2),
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
