import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app_theme.dart';
import 'team_creation_dialog.dart';
import '../../services/api_service.dart';
import '../../services/offline_storage.dart';

List<Map<String, dynamic>> groupManualTeamAssignments(
  List<Map<String, dynamic>> teams,
  Map<String, String> groupByTeamId,
) {
  final groups = <String, List<String>>{};
  for (final team in teams) {
    final teamId = team['id']?.toString();
    if (teamId == null || teamId.isEmpty) {
      throw ArgumentError('Багийн дугаар олдсонгүй.');
    }
    final groupName = groupByTeamId[teamId]?.trim() ?? '';
    if (groupName.isEmpty) {
      throw ArgumentError('Баг бүрийн хэсгийн нэрийг оруулна уу.');
    }
    groups.putIfAbsent(groupName, () => []).add(teamId);
  }
  if (groups.isEmpty) {
    throw ArgumentError('Хэсэгт байрлуулах баг олдсонгүй.');
  }
  return [
    for (final entry in groups.entries)
      {'name': entry.key, 'teamIds': entry.value},
  ];
}

class TournamentDetailScreen extends StatefulWidget {
  const TournamentDetailScreen({
    super.key,
    this.tournamentId,
    this.loadTournament,
    this.loadMatches,
    this.readSession,
    this.updateTournamentStatus,
    this.assignTournamentGroups,
  });

  final String? tournamentId;
  final Future<Map<String, dynamic>> Function(String id)? loadTournament;
  final Future<List<Map<String, dynamic>>> Function(String id)? loadMatches;
  final Future<Map<String, String>?> Function()? readSession;
  final Future<void> Function(String id, String status)? updateTournamentStatus;
  final Future<void> Function(
    String tournamentId,
    List<Map<String, dynamic>> groups,
  )?
  assignTournamentGroups;

  @override
  State<TournamentDetailScreen> createState() => _TournamentDetailScreenState();
}

class _TournamentDetailScreenState extends State<TournamentDetailScreen> {
  final _api = ApiService.instance;
  String? _tournamentId;
  Map<String, dynamic>? _tournament;
  List<Map<String, dynamic>> _matches = [];
  bool _isAdmin = false;
  bool _canScore = false;
  bool _loading = true;
  bool _didReadRouteArgument = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = widget.tournamentId;
    if (!_didReadRouteArgument || id != _tournamentId) {
      _didReadRouteArgument = true;
      _tournamentId = id;
      _load();
    }
  }

  Future<void> _load() async {
    final id = _tournamentId;
    if (id == null || id.trim().isEmpty) {
      setState(() {
        _error = 'Тэмцээний дугаар олдсонгүй.';
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.loadTournament?.call(id) ?? _api.getTournament(id),
        widget.loadMatches?.call(id) ?? _api.getMatchesByTournament(id),
        widget.readSession?.call() ?? OfflineStorage.instance.readSession(),
      ]);
      if (!mounted) return;
      final session = results[2] as Map<String, String>?;
      setState(() {
        _tournament = results[0] as Map<String, dynamic>;
        _matches = results[1] as List<Map<String, dynamic>>;
        _isAdmin = session?['role'] == 'ADMIN';
        _canScore = session?['role'] == 'REFEREE';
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

  Future<void> _changeStatus(String status) async {
    final id = _tournamentId;
    if (id == null) return;
    final currentStatus = _tournament?['status']?.toString() ?? 'UPCOMING';
    if (status == currentStatus) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Тэмцээний төлөв өөрчлөх үү?'),
        content: Text(
          '${_statusLabel(currentStatus)} → ${_statusLabel(status)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Болих'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Төлөв өөрчлөх'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      if (widget.updateTournamentStatus case final update?) {
        await update(id, status);
      } else {
        await _api.updateTournamentStatus(tournamentId: id, status: status);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Тэмцээний төлөв шинэчлэгдлээ.')),
      );
      await _load();
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  String _statusLabel(String status) => switch (status) {
    'ONGOING' => 'Явагдаж буй',
    'COMPLETED' => 'Дууссан',
    _ => 'Удахгүй',
  };

  Future<void> _assignGroups() async {
    final teams = (_tournament?['teams'] as List? ?? const [])
        .map(_asMap)
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);
    final groupByTeamId = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => _ManualGroupAssignmentDialog(teams: teams),
    );
    if (groupByTeamId == null) return;

    final tournamentId = _tournamentId;
    if (tournamentId == null) return;
    try {
      final groups = groupManualTeamAssignments(teams, groupByTeamId);
      if (widget.assignTournamentGroups case final assign?) {
        await assign(tournamentId, groups);
      } else {
        await _api.assignTournamentGroups(
          tournamentId: tournamentId,
          groups: groups,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Багийн хэсгүүдийг гараар хадгаллаа.')),
      );
      await _load();
    } on ArgumentError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message.toString())));
      }
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _createTeam() async {
    final id = _tournamentId;
    final tournament = _tournament;
    if (id == null || tournament == null) return;
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => TeamCreationDialog(
        tournamentId: id,
        tournamentType: tournament['type']?.toString() ?? '',
      ),
    );
    if (created != true || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Баг үүслээ.')));
    await _load();
  }

  String _dateRange() {
    final start = DateTime.tryParse(
      _tournament?['startDate']?.toString() ?? '',
    );
    final end = DateTime.tryParse(_tournament?['endDate']?.toString() ?? '');
    if (start == null) return 'Огноо товлоогүй';
    final formatter = DateFormat('yyyy.MM.dd');
    final startLabel = formatter.format(start.toLocal());
    if (end == null || DateUtils.isSameDay(start, end)) return startLabel;
    return '$startLabel – ${formatter.format(end.toLocal())}';
  }

  Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tournament = _tournament;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Тэмцээний дэлгэрэнгүй'),
        actions: [
          if (_isAdmin && tournament != null)
            PopupMenuButton<String>(
              tooltip: 'Төлөв өөрчлөх',
              onSelected: _changeStatus,
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'UPCOMING', child: Text('Удахгүй')),
                PopupMenuItem(value: 'ONGOING', child: Text('Эхлүүлэх')),
                PopupMenuItem(value: 'COMPLETED', child: Text('Дуусгах')),
              ],
              icon: const Icon(Icons.more_vert),
            ),
          IconButton(
            tooltip: 'Шинэчлэх',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _DetailMessage(
              icon: Icons.cloud_off_outlined,
              title: 'Дэлгэрэнгүй ачаалж чадсангүй',
              message: _error!,
              onRetry: _load,
            )
          : tournament == null
          ? const _DetailMessage(
              icon: Icons.search_off_outlined,
              title: 'Тэмцээн олдсонгүй',
              message: 'Жагсаалтаас тэмцээнээ сонгоод дахин оролдоно уу.',
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  _TournamentHero(
                    title: tournament['title']?.toString() ?? 'Тэмцээн',
                    status: tournament['status']?.toString() ?? 'UPCOMING',
                    type: tournament['type']?.toString() ?? '',
                    dateRange: _dateRange(),
                    maxGames: tournament['maxGames']?.toString() ?? '7',
                  ),
                  const SizedBox(height: 18),
                  _SectionTitle(
                    title: 'Тэмцээний явц',
                    trailing: TextButton.icon(
                      onPressed: () =>
                          context.push('/standings', extra: _tournamentId),
                      icon: const Icon(Icons.leaderboard_outlined, size: 18),
                      label: const Text('Чансаа'),
                    ),
                  ),
                  _TournamentStats(
                    teamCount:
                        (tournament['teams'] as List? ?? const []).length,
                    matchCount: _matches.length,
                    completedCount: _matches
                        .where((m) => m['status'] == 'COMPLETED')
                        .length,
                  ),
                  if (_isAdmin) ...[
                    const SizedBox(height: 12),
                    Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const ListTile(
                            leading: Icon(
                              Icons.info_outline,
                              color: AppColors.secondary,
                            ),
                            title: Text('Хасагдах шат'),
                            subtitle: Text(
                              'Шалгарах баг болон bracket-ийн дүрэм баталгаажаагүй тул автоматаар үүсгэх боломжгүй.',
                            ),
                          ),
                          if ((tournament['teams'] as List? ?? const [])
                              .isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: OutlinedButton.icon(
                                onPressed: _assignGroups,
                                icon: const Icon(Icons.groups_outlined),
                                label: const Text(
                                  'Багийг хэсэгт гараар хуваарилах',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _SectionTitle(title: 'Тоглолтууд'),
                  if (_matches.isEmpty)
                    const _InlineEmpty(
                      icon: Icons.sports_tennis,
                      message: 'Одоогоор тоглолт үүсээгүй байна.',
                    )
                  else
                    ..._matches.map((match) {
                      final team1 = _asMap(match['team1']);
                      final team2 = _asMap(match['team2']);
                      final id = match['id']?.toString();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            leading: Icon(
                              match['status'] == 'ONGOING'
                                  ? Icons.circle
                                  : Icons.sports_tennis,
                              color: match['status'] == 'ONGOING'
                                  ? AppColors.accent
                                  : AppColors.secondary,
                            ),
                            title: Text(
                              '${team1?['name'] ?? 'Баг 1'} vs ${team2?['name'] ?? 'Баг 2'}',
                            ),
                            subtitle: Text(
                              '${match['stage'] ?? 'GROUP'} • Талбай ${match['courtNumber'] ?? '-'} • ${match['status'] ?? 'PENDING'}',
                            ),
                            trailing: Text(
                              '${match['gamesWonTeam1'] ?? 0} : ${match['gamesWonTeam2'] ?? 0}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            onTap: _canScore && id != null
                                ? () => context.push('/match-score', extra: id)
                                : null,
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 20),
                  _SectionTitle(
                    title: 'Багууд',
                    trailing: _isAdmin
                        ? TextButton.icon(
                            onPressed: () => _createTeam(),
                            icon: const Icon(
                              Icons.group_add_outlined,
                              size: 18,
                            ),
                            label: const Text('Баг нэмэх'),
                          )
                        : null,
                  ),
                  ...((tournament['teams'] as List? ?? const []).map((value) {
                    final team = _asMap(value) ?? const <String, dynamic>{};
                    final members = team['members'] as List? ?? const [];
                    final names = members
                        .map(_asMap)
                        .whereType<Map<String, dynamic>>()
                        .map((member) => _asMap(member['user'])?['name'])
                        .whereType<String>()
                        .toList();
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.groups_outlined),
                        ),
                        title: Text(team['name']?.toString() ?? 'Нэргүй баг'),
                        subtitle: Text(
                          names.isEmpty
                              ? 'Гишүүд бүртгэгдээгүй'
                              : names.join(' • '),
                        ),
                        trailing: team['groupName'] == null
                            ? null
                            : Chip(label: Text(team['groupName'].toString())),
                      ),
                    );
                  })),
                  if ((tournament['teams'] as List? ?? const []).isEmpty)
                    const _InlineEmpty(
                      icon: Icons.groups_outlined,
                      message: 'Одоогоор баг бүртгэгдээгүй байна.',
                    ),
                ],
              ),
            ),
    );
  }
}

class _ManualGroupAssignmentDialog extends StatefulWidget {
  const _ManualGroupAssignmentDialog({required this.teams});

  final List<Map<String, dynamic>> teams;

  @override
  State<_ManualGroupAssignmentDialog> createState() =>
      _ManualGroupAssignmentDialogState();
}

class _ManualGroupAssignmentDialogState
    extends State<_ManualGroupAssignmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    for (final team in widget.teams) {
      final id = team['id']?.toString();
      if (id == null || id.isEmpty) continue;
      _controllers[id] = TextEditingController(
        text: team['groupName']?.toString() ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      _controllers.map(
        (teamId, controller) => MapEntry(teamId, controller.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Багуудыг хэсэгт байрлуулах'),
    content: SizedBox(
      width: 440,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            shrinkWrap: true,
            children: [
              const Text(
                'Баг бүрийн хэсгийг өөрөө бичнэ. Сугалаа болон тоглолтын bracket автоматаар үүсэхгүй.',
              ),
              const SizedBox(height: 12),
              for (final team in widget.teams)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _controllers[team['id']?.toString()],
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText:
                          '${team['name']?.toString() ?? 'Нэргүй баг'} • Хэсэг',
                    ),
                    validator: (value) => value?.trim().isEmpty ?? true
                        ? 'Хэсгийн нэрийг оруулна уу.'
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Болих'),
      ),
      FilledButton(onPressed: _save, child: const Text('Хуваарилах')),
    ],
  );
}

class _TournamentHero extends StatelessWidget {
  const _TournamentHero({
    required this.title,
    required this.status,
    required this.type,
    required this.dateRange,
    required this.maxGames,
  });

  final String title;
  final String status;
  final String type;
  final String dateRange;
  final String maxGames;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.primary, AppColors.primaryContainer],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          switch (status) {
            'ONGOING' => 'ЯВАГДАЖ БУЙ',
            'COMPLETED' => 'ДУУССАН',
            _ => 'УДАХГҮЙ',
          },
          style: const TextStyle(
            color: Color(0xFF67FCC6),
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 16,
          runSpacing: 10,
          children: [
            _HeroItem(icon: Icons.category_outlined, text: type),
            _HeroItem(icon: Icons.calendar_month_outlined, text: dateRange),
            _HeroItem(icon: Icons.sports_tennis, text: '$maxGames тоглоом'),
          ],
        ),
      ],
    ),
  );
}

class _HeroItem extends StatelessWidget {
  const _HeroItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: Colors.white70),
      const SizedBox(width: 6),
      Text(text, style: const TextStyle(color: Colors.white70)),
    ],
  );
}

class _TournamentStats extends StatelessWidget {
  const _TournamentStats({
    required this.teamCount,
    required this.matchCount,
    required this.completedCount,
  });

  final int teamCount;
  final int matchCount;
  final int completedCount;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _StatCard(label: 'Баг', value: '$teamCount', icon: Icons.groups_outlined),
      const SizedBox(width: 8),
      _StatCard(
        label: 'Тоглолт',
        value: '$matchCount',
        icon: Icons.sports_tennis,
      ),
      const SizedBox(width: 8),
      _StatCard(
        label: 'Дууссан',
        value: '$completedCount',
        icon: Icons.task_alt,
      ),
    ],
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Icon(icon, color: AppColors.secondary),
            const SizedBox(height: 6),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ?trailing,
      ],
    ),
  );
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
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

class _DetailMessage extends StatelessWidget {
  const _DetailMessage({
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
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: AppColors.muted),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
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
