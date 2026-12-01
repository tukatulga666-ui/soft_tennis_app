import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_theme.dart';
import '../providers/app_session.dart';
import '../services/api_service.dart';

String? refereeDashboardTournamentId(Object? id) {
  if (id is! String) return null;
  final normalizedId = id.trim();
  return normalizedId.isEmpty ? null : normalizedId;
}

String refereeDashboardTournamentName(Object? title) {
  if (title is! String) return 'Тэмцээний хуваарь';
  final normalizedTitle = title.trim();
  return normalizedTitle.isEmpty ? 'Тэмцээний хуваарь' : normalizedTitle;
}

String _normalizedRefereeDashboardStatus(Object? status) =>
    status?.toString().trim().toUpperCase() ?? '';

Map<String, dynamic>? selectRefereeDashboardNextMatch(
  List<Map<String, dynamic>> matches,
) {
  for (final statuses in [
    {'ONGOING'},
    {'PENDING', 'SCHEDULED'},
  ]) {
    final candidates = matches.asMap().entries.where((entry) {
      final status = _normalizedRefereeDashboardStatus(entry.value['status']);
      return statuses.contains(status);
    }).toList();
    candidates.sort((first, second) {
      final firstTime = DateTime.tryParse(
        first.value['startTime']?.toString() ?? '',
      );
      final secondTime = DateTime.tryParse(
        second.value['startTime']?.toString() ?? '',
      );
      if (firstTime == null) {
        return secondTime == null ? first.key.compareTo(second.key) : 1;
      }
      if (secondTime == null) {
        return -1;
      }
      final timeComparison = firstTime.compareTo(secondTime);
      return timeComparison == 0
          ? first.key.compareTo(second.key)
          : timeComparison;
    });
    if (candidates.isNotEmpty) return candidates.first.value;
  }
  return null;
}

class RefereeDashboardScreen extends StatefulWidget {
  const RefereeDashboardScreen({
    super.key,
    this.loadTournaments,
    this.loadMatches,
  });

  final Future<List<Map<String, dynamic>>> Function()? loadTournaments;
  final Future<List<Map<String, dynamic>>> Function(String tournamentId)?
  loadMatches;

  @override
  State<RefereeDashboardScreen> createState() => _RefereeDashboardScreenState();
}

class _RefereeDashboardScreenState extends State<RefereeDashboardScreen> {
  final _api = ApiService.instance;
  List<Map<String, dynamic>> _matches = [];
  String _tournamentName = 'Тэмцээний хуваарь';
  bool _loading = true;
  String? _error;
  int _loadRequestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final requestId = ++_loadRequestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final tournaments =
          await (widget.loadTournaments?.call() ?? _api.getTournaments());
      final validTournamentsById = <String, Map<String, dynamic>>{};
      for (final tournament in tournaments) {
        final tournamentId = refereeDashboardTournamentId(tournament['id']);
        if (tournamentId != null) {
          validTournamentsById.putIfAbsent(tournamentId, () => tournament);
        }
      }
      final validTournaments = validTournamentsById.values.toList(
        growable: false,
      );
      final matchLists = await Future.wait(
        validTournamentsById.keys.map(
          (tournamentId) =>
              widget.loadMatches?.call(tournamentId) ??
              _api.getMatchesByTournament(tournamentId),
        ),
      );
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _tournamentName = validTournaments.isEmpty
            ? 'Тэмцээний хуваарь'
            : validTournaments.length == 1
            ? refereeDashboardTournamentName(validTournaments.first['title'])
            : '${validTournaments.length} тэмцээний хуваарь';
        _matches = matchLists.expand((matches) => matches).toList();
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'referee dashboard',
          context: ErrorDescription('while loading tournament matches'),
        ),
      );
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _error = 'Хуваарийг ачаалж чадсангүй. Дахин оролдоно уу.';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _loadRequestId += 1;
    super.dispose();
  }

  List<Map<String, dynamic>> get _activeMatches => _matches
      .where(
        (match) =>
            _normalizedRefereeDashboardStatus(match['status']) == 'ONGOING',
      )
      .toList(growable: false);

  List<Map<String, dynamic>> get _conflicts => _matches
      .where(
        (match) =>
            _normalizedRefereeDashboardStatus(match['status']) ==
            'CONFLICT_PENDING',
      )
      .toList(growable: false);

  List<Map<String, dynamic>> get _completedMatches => _matches
      .where(
        (match) =>
            _normalizedRefereeDashboardStatus(match['status']) == 'COMPLETED' ||
            _normalizedRefereeDashboardStatus(match['status']) == 'FINISHED',
      )
      .toList(growable: false);

  String _teamName(Object? value, String fallback) {
    if (value is Map) {
      final name = value['name'];
      if (name is String && name.trim().isNotEmpty) return name;
    }
    return fallback;
  }

  String _formatTime(Object? value) {
    if (value is! String) return 'Цаг товлоогүй';
    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return 'Цаг товлоогүй';
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _logout() async {
    await logoutAndNavigate(context);
  }

  void _openScore(Map<String, dynamic> match) {
    final id = match['id'];
    if (id is String) {
      context.push('/match-score', extra: id).then((_) {
        if (mounted) _load();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nextMatch = selectRefereeDashboardNextMatch(_matches);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.sports_tennis,
                size: 21,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MN SOFT TENNIS REF',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                    ),
                  ),
                  Text(
                    'Шүүгчийн нүүр',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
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
      body: _loading && _matches.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _matches.isEmpty
          ? _EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Холболт амжилтгүй',
              detail: _error!,
              action: FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Дахин оролдох'),
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                children: [
                  if (_error != null)
                    MaterialBanner(
                      leading: const Icon(Icons.cloud_off_outlined),
                      content: Text(_error!),
                      actions: [
                        TextButton(
                          onPressed: _loading ? null : _load,
                          child: const Text('Дахин оролдох'),
                        ),
                      ],
                    ),
                  _RefereeHeroCard(
                    tournamentName: _tournamentName,
                    totalMatches: _matches.length,
                    liveMatches: _activeMatches.length,
                    completedMatches: _completedMatches.length,
                    conflictCount: _conflicts.length,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/match-setup'),
                    icon: const Icon(Icons.sports_tennis),
                    label: const Text('Тоглолт сонгох'),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Дараагийн тоглолт',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      if (nextMatch != null)
                        _StatusPill(
                          label:
                              _normalizedRefereeDashboardStatus(
                                    nextMatch['status'],
                                  ) ==
                                  'ONGOING'
                              ? 'ШУУД'
                              : 'ХҮЛЭЭГДЭЖ БУЙ',
                          color:
                              _normalizedRefereeDashboardStatus(
                                    nextMatch['status'],
                                  ) ==
                                  'ONGOING'
                              ? AppColors.accent
                              : AppColors.secondary,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (nextMatch == null)
                    const _EmptyCard(
                      icon: Icons.event_available_outlined,
                      text: 'Одоогоор эхлээгүй тоглолт алга.',
                    )
                  else
                    _NextMatchCard(
                      match: nextMatch,
                      team1: _teamName(nextMatch['team1'], 'Баг 1'),
                      team2: _teamName(nextMatch['team2'], 'Баг 2'),
                      time: _formatTime(nextMatch['startTime']),
                      onOpen: () => _openScore(nextMatch),
                    ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Өнөөдрийн хуваарь & явц',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/schedule').then((_) {
                          if (mounted) _load();
                        }),
                        child: const Text('Бүгдийг харах'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_matches.isEmpty)
                    const _EmptyCard(
                      icon: Icons.sports_tennis,
                      text: 'Энэ тэмцээнд одоогоор тоглолт алга.',
                    )
                  else
                    ..._matches
                        .take(5)
                        .map(
                          (match) => _ScheduleMatchTile(
                            match: match,
                            team1: _teamName(match['team1'], 'Баг 1'),
                            team2: _teamName(match['team2'], 'Баг 2'),
                            onTap: () => _openScore(match),
                          ),
                        ),
                ],
              ),
            ),
    );
  }
}

class _RefereeHeroCard extends StatelessWidget {
  const _RefereeHeroCard({
    required this.tournamentName,
    required this.totalMatches,
    required this.liveMatches,
    required this.completedMatches,
    required this.conflictCount,
  });

  final String tournamentName;
  final int totalMatches;
  final int liveMatches;
  final int completedMatches;
  final int conflictCount;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A002552),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Stack(
      children: [
        Positioned(
          right: -24,
          top: -34,
          child: Icon(
            Icons.sports_tennis,
            size: 170,
            color: Colors.white.withValues(alpha: 0.06),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: Color(0xFF67FCC6),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ШҮҮГЧИЙН ЭРХЭЭР НЭВТЭРСЭН',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: const Color(0xFFAAC7FF),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  _StatusPill(
                    label: 'БЭЛЭН',
                    color: const Color(0xFF67FCC6),
                    filled: true,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                tournamentName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _HeroMetric(label: 'ТОГЛОЛТ', value: '$totalMatches'),
                  _HeroMetric(
                    label: 'ШУУД',
                    value: '$liveMatches',
                    valueColor: const Color(0xFF67FCC6),
                  ),
                  _HeroMetric(label: 'ДУУССАН', value: '$completedMatches'),
                  _HeroMetric(
                    label: 'ЗӨРЧИЛ',
                    value: '$conflictCount',
                    valueColor: conflictCount > 0
                        ? const Color(0xFFFFC078)
                        : const Color(0xFF67FCC6),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    this.valueColor = Colors.white,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            style: const TextStyle(
              color: Color(0xFFAAC7FF),
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

class _NextMatchCard extends StatelessWidget {
  const _NextMatchCard({
    required this.match,
    required this.team1,
    required this.team2,
    required this.time,
    required this.onOpen,
  });

  final Map<String, dynamic> match;
  final String team1;
  final String team2;
  final String time;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  'ТАЛБАЙ ${match['courtNumber'] ?? '—'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.schedule, size: 16, color: AppColors.secondary),
              const SizedBox(width: 5),
              Text(time, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
          const SizedBox(height: 17),
          _TeamLine(name: team1, side: 'A'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: Text(
                'VS',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          _TeamLine(name: team2, side: 'Б'),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.sports_tennis, size: 18),
              label: const Text('Талбайд гарах & оноо хөтлөх'),
            ),
          ),
        ],
      ),
    ),
  );
}

class _TeamLine extends StatelessWidget {
  const _TeamLine({required this.name, required this.side});

  final String name;
  final String side;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      CircleAvatar(
        radius: 17,
        backgroundColor: AppColors.surfaceLow,
        foregroundColor: AppColors.primary,
        child: Text(side, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    ],
  );
}

class _ScheduleMatchTile extends StatelessWidget {
  const _ScheduleMatchTile({
    required this.match,
    required this.team1,
    required this.team2,
    required this.onTap,
  });

  final Map<String, dynamic> match;
  final String team1;
  final String team2;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = _normalizedRefereeDashboardStatus(match['status']);
    final isLive = status == 'ONGOING';
    final isConflict = status == 'CONFLICT_PENDING';
    final isComplete = status == 'COMPLETED' || status == 'FINISHED';
    final pillColor = isConflict
        ? AppColors.warning
        : isLive
        ? AppColors.accent
        : AppColors.secondary;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 42,
                decoration: BoxDecoration(
                  color: pillColor,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$team1  vs  $team2',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Талбай ${match['courtNumber'] ?? '—'}  •  ${match['stage'] ?? ''}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              isComplete
                  ? Text(
                      '${match['gamesWonTeam1'] ?? 0} : ${match['gamesWonTeam2'] ?? 0}',
                      style: Theme.of(context).textTheme.titleMedium,
                    )
                  : _StatusPill(
                      label: isConflict
                          ? 'ЗӨРЧИЛ'
                          : isLive
                          ? 'ШУУД'
                          : 'ХҮЛЭЭЖ БУЙ',
                      color: pillColor,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    this.filled = false,
  });

  final String label;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: filled ? 0.16 : 0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: color,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
    ),
  );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          Icon(icon, color: AppColors.secondary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.detail,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Widget action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: AppColors.secondary),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(detail, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          action,
        ],
      ),
    ),
  );
}
