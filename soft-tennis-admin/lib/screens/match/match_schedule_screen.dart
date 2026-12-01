import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app_theme.dart';
import '../../providers/app_session.dart';
import '../../services/api_service.dart';
import '../../services/offline_storage.dart';

bool _matchesScheduleFilter(Map<String, dynamic> match, String filter) {
  final status = match['status']?.toString().toUpperCase();
  return switch (filter) {
    'ACTIVE' => status == 'ONGOING' || status == 'CONFLICT_PENDING',
    'PENDING' => status == 'PENDING' || status == 'SCHEDULED',
    'COMPLETED' => status == 'COMPLETED' || status == 'FINISHED',
    _ => true,
  };
}

bool _matchesScheduleSearch(Map<String, dynamic> match, String query) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return true;

  final searchableValues = <String>[
    match['id']?.toString() ?? '',
    match['stage']?.toString() ?? '',
    switch (match['stage']?.toString()) {
      'GROUP' => 'Хэсгийн шат',
      'SEMI_FINAL' => 'Хагас шигшээ',
      'QUARTER_FINAL' => 'Шөвгийн найм',
      'FINAL' => 'Шигшээ',
      _ => '',
    },
    if (match['courtNumber'] != null) 'Талбай ${match['courtNumber']}',
    for (final teamKey in ['team1', 'team2'])
      if (match[teamKey] is Map) ...[
        (match[teamKey] as Map)['name']?.toString() ?? '',
        if ((match[teamKey] as Map)['members'] is List)
          for (final member in (match[teamKey] as Map)['members'] as List)
            if (member is Map && member['user'] is Map)
              (member['user'] as Map)['name']?.toString() ?? '',
      ],
  ];
  return searchableValues.any(
    (value) => value.toLowerCase().contains(normalizedQuery),
  );
}

String scheduleMatchScoreLabel(Map<String, dynamic> match) {
  final status = match['status']?.toString().toUpperCase();
  if (status != 'ONGOING' &&
      status != 'CONFLICT_PENDING' &&
      status != 'COMPLETED' &&
      status != 'FINISHED') {
    return 'Тоглолт эхлээгүй';
  }
  return '${match['gamesWonTeam1'] ?? 0} : ${match['gamesWonTeam2'] ?? 0}';
}

bool canEditMatchSchedule(
  Map<String, dynamic> match, {
  required bool canManageSchedule,
}) {
  final status = match['status']?.toString();
  return canManageSchedule &&
      match['id'] != null &&
      (status == 'PENDING' || status == 'SCHEDULED');
}

List<Map<String, dynamic>> filterScheduleMatches(
  List<Map<String, dynamic>> matches,
  String filter, {
  String query = '',
}) {
  final visible = matches
      .where(
        (match) =>
            _matchesScheduleFilter(match, filter) &&
            _matchesScheduleSearch(match, query),
      )
      .toList();
  visible.sort((a, b) {
    final aStatus = a['status']?.toString().toUpperCase();
    final bStatus = b['status']?.toString().toUpperCase();
    final aPriority = switch (aStatus) {
      'ONGOING' => 0,
      'CONFLICT_PENDING' => 1,
      _ => 2,
    };
    final bPriority = switch (bStatus) {
      'ONGOING' => 0,
      'CONFLICT_PENDING' => 1,
      _ => 2,
    };
    if (aPriority != bPriority) return aPriority.compareTo(bPriority);

    final aTime = DateTime.tryParse(a['startTime']?.toString() ?? '');
    final bTime = DateTime.tryParse(b['startTime']?.toString() ?? '');
    if (aTime == null) return bTime == null ? 0 : 1;
    if (bTime == null) return -1;
    return aTime.compareTo(bTime);
  });
  return List.unmodifiable(visible);
}

class MatchScheduleScreen extends StatefulWidget {
  const MatchScheduleScreen({
    super.key,
    this.initialTournamentId,
    this.loadTournaments,
    this.readSession,
    this.loadMatches,
    this.createMatch,
    this.updateMatchSchedule,
  });

  final String? initialTournamentId;
  final Future<List<Map<String, dynamic>>> Function()? loadTournaments;
  final Future<Map<String, String>?> Function()? readSession;
  final Future<List<Map<String, dynamic>>> Function(String tournamentId)?
  loadMatches;
  final Future<Map<String, dynamic>> Function(
    String tournamentId,
    String team1Id,
    String team2Id,
  )?
  createMatch;
  final Future<Map<String, dynamic>> Function(
    String matchId,
    int courtNumber,
    DateTime startTime,
  )?
  updateMatchSchedule;

  @override
  State<MatchScheduleScreen> createState() => _MatchScheduleScreenState();
}

class _MatchScheduleScreenState extends State<MatchScheduleScreen> {
  final _api = ApiService.instance;
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _tournaments = [];
  List<Map<String, dynamic>> _matches = [];
  String? _selectedTournamentId;
  String _selectedFilter = 'ALL';
  bool _loading = true;
  String? _error;
  bool _canScore = false;
  bool _canManageSchedule = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadTournaments();
  }

  Future<void> _loadTournaments() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.loadTournaments?.call() ?? _api.getTournaments(),
        widget.readSession?.call() ?? OfflineStorage.instance.readSession(),
      ]);
      if (!mounted) return;
      final tournaments = results[0] as List<Map<String, dynamic>>;
      final session = results[1] as Map<String, String>?;
      final preferredTournamentId =
          _selectedTournamentId ?? widget.initialTournamentId;
      final selectedId =
          tournaments.any(
            (item) => item['id']?.toString() == preferredTournamentId,
          )
          ? preferredTournamentId
          : tournaments.isEmpty
          ? null
          : tournaments.first['id']?.toString();
      setState(() {
        _canScore = session?['role'] == 'REFEREE';
        _canManageSchedule = session?['role'] == 'ADMIN';
        _tournaments = tournaments;
        _selectedTournamentId = selectedId;
      });
      if (selectedId == null) {
        setState(() {
          _matches = [];
          _loading = false;
        });
      } else {
        await _loadMatches(selectedId);
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    }
  }

  Future<void> _loadMatches(String tournamentId) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final matches =
          await widget.loadMatches?.call(tournamentId) ??
          await _api.getMatchesByTournament(tournamentId);
      if (mounted) {
        setState(() {
          _matches = matches;
          _loading = false;
        });
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    }
  }

  List<Map<String, dynamic>> get _visibleMatches => filterScheduleMatches(
    _matches,
    _selectedFilter,
    query: _searchController.text,
  );

  int _countForFilter(String filter) =>
      _matches.where((match) => _matchesScheduleFilter(match, filter)).length;

  Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  List<Map<String, dynamic>> get _selectedTournamentTeams {
    final tournament = _tournaments.firstWhere(
      (item) => item['id']?.toString() == _selectedTournamentId,
      orElse: () => const <String, dynamic>{},
    );
    return (tournament['teams'] as List? ?? const [])
        .map(_asMap)
        .whereType<Map<String, dynamic>>()
        .where((team) {
          final id = team['id']?.toString();
          return id != null && id.isNotEmpty;
        })
        .toList(growable: false);
  }

  Future<void> _createMatch() async {
    final tournamentId = _selectedTournamentId;
    if (tournamentId == null) return;
    final teams = _selectedTournamentTeams;
    if (teams.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Тоглолт үүсгэхэд хоёр баг шаардлагатай.'),
        ),
      );
      return;
    }

    final draft = await showDialog<_MatchDraft>(
      context: context,
      builder: (context) =>
          _CreateMatchDialog(teams: teams, teamName: _teamName),
    );
    if (draft == null) return;

    try {
      if (widget.createMatch case final create?) {
        await create(tournamentId, draft.team1Id, draft.team2Id);
      } else {
        await _api.createMatch(
          tournamentId: tournamentId,
          team1Id: draft.team1Id,
          team2Id: draft.team2Id,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Тоглолт үүсгэлээ.')));
      await _loadMatches(tournamentId);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  void _clearMatchFilters() {
    _searchController.clear();
    setState(() => _selectedFilter = 'ALL');
  }

  String _teamName(Object? value, String fallback) {
    if (value is! Map) return fallback;
    final team = Map<String, dynamic>.from(value);
    final name = team['name'];
    if (name is String && name.trim().isNotEmpty) return name;
    final members = team['members'];
    if (members is List) {
      final names = members
          .whereType<Map>()
          .map(
            (member) => member['user'] is Map
                ? member['user']['name']?.toString()
                : null,
          )
          .whereType<String>()
          .where((memberName) => memberName.isNotEmpty)
          .toList();
      if (names.isNotEmpty) return names.join(' / ');
    }
    return fallback;
  }

  String _statusLabel(String? status) => switch (status) {
    'ONGOING' => 'ШУУД',
    'CONFLICT_PENDING' => 'ЗӨРЧИЛ',
    'COMPLETED' || 'FINISHED' => 'ДУУССАН',
    'PENDING' || 'SCHEDULED' => 'ХҮЛЭЭЖ БУЙ',
    _ => status ?? 'ТОДОРХОЙГҮЙ',
  };

  String _stageLabel(Object? stage) => switch (stage?.toString()) {
    'GROUP' => 'Хэсгийн шат',
    'SEMI_FINAL' => 'Хагас шигшээ',
    'QUARTER_FINAL' => 'Шөвгийн найм',
    'FINAL' => 'Шигшээ',
    null || '' => 'Шат тодорхойгүй',
    _ => stage.toString(),
  };

  Color _statusColor(String? status) => switch (status) {
    'ONGOING' => AppColors.accent,
    'CONFLICT_PENDING' => AppColors.warning,
    'COMPLETED' || 'FINISHED' => AppColors.muted,
    _ => AppColors.secondary,
  };

  String _formatDate(Object? value) {
    if (value is! String) return 'Цаг товлоогүй';
    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return 'Цаг товлоогүй';
    return DateFormat('MM.dd • HH:mm').format(date);
  }

  Future<void> _openMatch(String matchId) async {
    if (!_canScore) {
      final detail = _selectedTournamentId;
      if (detail != null) {
        await context.push('/tournament-detail', extra: detail);
      }
      return;
    }
    await context.push('/match-score', extra: matchId);
    if (_selectedTournamentId != null) {
      await _loadMatches(_selectedTournamentId!);
    }
  }

  Future<void> _scheduleMatch(Map<String, dynamic> match) async {
    final matchId = match['id']?.toString();
    if (matchId == null) return;

    final existingStart = DateTime.tryParse(
      match['startTime']?.toString() ?? '',
    )?.toLocal();
    final draft = await showDialog<_MatchScheduleDraft>(
      context: context,
      builder: (context) => _ScheduleMatchDialog(
        courtNumber: match['courtNumber'] as int?,
        startTime: existingStart,
      ),
    );
    if (draft == null || !mounted) return;

    try {
      final startTime = DateTime(
        draft.date.year,
        draft.date.month,
        draft.date.day,
        draft.time.hour,
        draft.time.minute,
      );
      await widget.updateMatchSchedule?.call(
            matchId,
            draft.courtNumber,
            startTime,
          ) ??
          await _api.updateMatchSchedule(
            matchId: matchId,
            courtNumber: draft.courtNumber,
            startTime: startTime,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Тоглолтын хуваарь хадгалагдлаа.')),
      );
      final tournamentId = _selectedTournamentId;
      if (tournamentId != null) await _loadMatches(tournamentId);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _logout() async {
    await logoutAndNavigate(context);
  }

  @override
  Widget build(BuildContext context) {
    final tournament = _tournaments.where(
      (item) => item['id'] == _selectedTournamentId,
    );
    final tournamentName = tournament.isEmpty
        ? 'Тэмцээн сонгоно уу'
        : tournament.first['title']?.toString() ?? 'Тэмцээн';
    final canCreateMatch = _selectedTournamentTeams.length >= 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Тоглолтын хуваарь'),
        actions: [
          IconButton(
            tooltip: 'Тэмцээнүүд',
            onPressed: () => context.go('/tournaments'),
            icon: const Icon(Icons.emoji_events_outlined),
          ),
          IconButton(
            tooltip: 'Шинэчлэх',
            onPressed: _loading ? null : _loadTournaments,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Гарах',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _ScheduleMessage(
              icon: Icons.cloud_off_outlined,
              title: 'Хуваарь ачаалж чадсангүй',
              message: _error!,
              onRetry: _loadTournaments,
            )
          : _tournaments.isEmpty
          ? _ScheduleMessage(
              icon: Icons.emoji_events_outlined,
              title: 'Тэмцээн алга',
              message: 'Одоогоор нийтлэгдсэн тэмцээн байхгүй байна.',
              action: OutlinedButton.icon(
                onPressed: () => context.go('/tournaments'),
                icon: const Icon(Icons.search),
                label: const Text('Тэмцээн үзэх'),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.primaryContainer,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.sports_tennis,
                              color: Color(0xFF67FCC6),
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tournamentName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(color: Colors.white),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_matches.length} тоглолт • ${_countForFilter('ACTIVE')} идэвхтэй',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedTournamentId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Тэмцээн',
                          prefixIcon: Icon(Icons.emoji_events_outlined),
                        ),
                        items: _tournaments
                            .map(
                              (item) => DropdownMenuItem<String>(
                                value: item['id']?.toString(),
                                child: Text(
                                  item['title']?.toString() ?? 'Тэмцээн',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          if (id == null) return;
                          setState(() => _selectedTournamentId = id);
                          _loadMatches(id);
                        },
                      ),
                      if (_canManageSchedule) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: canCreateMatch ? _createMatch : null,
                            icon: const Icon(Icons.add),
                            label: const Text('Тоглолт үүсгэх'),
                          ),
                        ),
                        if (!canCreateMatch) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Тоглолт үүсгэхийн тулд энэ тэмцээнд дор хаяж 2 баг бүртгүүлсэн байх шаардлагатай.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                        ],
                      ],
                      const SizedBox(height: 12),
                      TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Баг, шат, талбайгаар хайх',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Хайлтыг арилгах',
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.clear),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              label: 'Бүгд (${_countForFilter('ALL')})',
                              value: 'ALL',
                              selected: _selectedFilter,
                              onSelected: (value) =>
                                  setState(() => _selectedFilter = value),
                            ),
                            _FilterChip(
                              label:
                                  'Шууд / зөрчил (${_countForFilter('ACTIVE')})',
                              value: 'ACTIVE',
                              selected: _selectedFilter,
                              onSelected: (value) =>
                                  setState(() => _selectedFilter = value),
                            ),
                            _FilterChip(
                              label:
                                  'Хүлээгдэж буй (${_countForFilter('PENDING')})',
                              value: 'PENDING',
                              selected: _selectedFilter,
                              onSelected: (value) =>
                                  setState(() => _selectedFilter = value),
                            ),
                            _FilterChip(
                              label:
                                  'Дууссан (${_countForFilter('COMPLETED')})',
                              value: 'COMPLETED',
                              selected: _selectedFilter,
                              onSelected: (value) =>
                                  setState(() => _selectedFilter = value),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (!_canScore)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 18,
                            color: AppColors.secondary,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Оноо хөтлөх эрх зөвхөн шүүгчид байна.',
                              style: TextStyle(color: AppColors.muted),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: _visibleMatches.isEmpty
                      ? _ScheduleMessage(
                          icon: Icons.sports_tennis,
                          title: 'Тоглолт олдсонгүй',
                          message: _matches.isEmpty
                              ? '$tournamentName тэмцээнд хуваарь алга.'
                              : _searchController.text.trim().isNotEmpty
                              ? 'Хайлт болон сонгосон шүүлтүүрт тохирох тоглолт алга.'
                              : 'Энэ шүүлтүүрт тохирох тоглолт байхгүй.',
                          action:
                              _matches.isNotEmpty &&
                                  (_selectedFilter != 'ALL' ||
                                      _searchController.text.trim().isNotEmpty)
                              ? OutlinedButton.icon(
                                  onPressed: _clearMatchFilters,
                                  icon: const Icon(Icons.filter_alt_off),
                                  label: const Text('Шүүлтүүр арилгах'),
                                )
                              : null,
                        )
                      : RefreshIndicator(
                          onRefresh: () async {
                            final id = _selectedTournamentId;
                            if (id != null) await _loadMatches(id);
                          },
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                            itemCount: _visibleMatches.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final match = _visibleMatches[index];
                              final matchId = match['id']?.toString();
                              final status = match['status']?.toString();
                              final team1 = _teamName(match['team1'], 'Баг 1');
                              final team2 = _teamName(match['team2'], 'Баг 2');
                              final scoreLabel = scheduleMatchScoreLabel(match);
                              return Card(
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: matchId == null
                                      ? null
                                      : () => _openMatch(matchId),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                'Талбай ${match['courtNumber'] ?? '-'} • ${_stageLabel(match['stage'])}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelLarge
                                                    ?.copyWith(
                                                      color:
                                                          AppColors.secondary,
                                                    ),
                                              ),
                                            ),
                                            _StatusBadge(
                                              label: _statusLabel(status),
                                              color: _statusColor(status),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                team1,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                  ),
                                              child: Text(
                                                'VS',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: AppColors.muted,
                                                    ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                team2,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.end,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                scoreLabel,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    scoreLabel ==
                                                        'Тоглолт эхлээгүй'
                                                    ? Theme.of(context)
                                                          .textTheme
                                                          .bodyMedium
                                                          ?.copyWith(
                                                            color:
                                                                AppColors.muted,
                                                          )
                                                    : Theme.of(context)
                                                          .textTheme
                                                          .headlineSmall,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(
                                              Icons.schedule_outlined,
                                              size: 16,
                                              color: AppColors.muted,
                                            ),
                                            const SizedBox(width: 5),
                                            Flexible(
                                              child: Text(
                                                _formatDate(match['startTime']),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.end,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (matchId != null) ...[
                                          const SizedBox(height: 8),
                                          SelectableText(
                                            'Тоглолтын ID: $matchId',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                        if (canEditMatchSchedule(
                                          match,
                                          canManageSchedule: _canManageSchedule,
                                        )) ...[
                                          const SizedBox(height: 12),
                                          SizedBox(
                                            width: double.infinity,
                                            child: OutlinedButton.icon(
                                              onPressed: () =>
                                                  _scheduleMatch(match),
                                              icon: const Icon(
                                                Icons.edit_calendar_outlined,
                                              ),
                                              label: const Text(
                                                'Хуваарь тохируулах',
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final String value;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected == value,
      onSelected: (_) => onSelected(value),
    ),
  );
}

class _MatchScheduleDraft {
  const _MatchScheduleDraft({
    required this.courtNumber,
    required this.date,
    required this.time,
  });

  final int courtNumber;
  final DateTime date;
  final TimeOfDay time;
}

class _ScheduleMatchDialog extends StatefulWidget {
  const _ScheduleMatchDialog({required this.courtNumber, this.startTime});

  final int? courtNumber;
  final DateTime? startTime;

  @override
  State<_ScheduleMatchDialog> createState() => _ScheduleMatchDialogState();
}

class _ScheduleMatchDialogState extends State<_ScheduleMatchDialog> {
  late final TextEditingController _courtController;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    _courtController = TextEditingController(
      text: widget.courtNumber?.toString() ?? '',
    );
    final startTime = widget.startTime;
    if (startTime != null) {
      _selectedDate = DateTime(startTime.year, startTime.month, startTime.day);
      _selectedTime = TimeOfDay.fromDateTime(startTime);
    }
  }

  @override
  void dispose() {
    _courtController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final courtNumber = int.tryParse(_courtController.text.trim());
    final canSave =
        courtNumber != null &&
        courtNumber > 0 &&
        _selectedDate != null &&
        _selectedTime != null;

    return AlertDialog(
      title: const Text('Тоглолтын хуваарь тохируулах'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _courtController,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Талбайн дугаар',
                prefixIcon: Icon(Icons.sports_tennis),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final now = DateTime.now();
                final date = await showDatePicker(
                  context: context,
                  initialDate:
                      _selectedDate ?? DateTime(now.year, now.month, now.day),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (date != null) setState(() => _selectedDate = date);
              },
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                _selectedDate == null
                    ? 'Өдөр сонгох'
                    : DateFormat('yyyy.MM.dd').format(_selectedDate!),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _selectedTime ?? TimeOfDay.now(),
                );
                if (time != null) setState(() => _selectedTime = time);
              },
              icon: const Icon(Icons.schedule_outlined),
              label: Text(_selectedTime?.format(context) ?? 'Цаг сонгох'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Энэ тэмцээнд ижил эхлэх минутанд нэг талбай эсвэл багийг давхар хуваарилахгүй.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Болих'),
        ),
        FilledButton(
          onPressed: canSave
              ? () => Navigator.pop(
                  context,
                  _MatchScheduleDraft(
                    courtNumber: courtNumber,
                    date: _selectedDate!,
                    time: _selectedTime!,
                  ),
                )
              : null,
          child: const Text('Хадгалах'),
        ),
      ],
    );
  }
}

class _MatchDraft {
  const _MatchDraft({required this.team1Id, required this.team2Id});

  final String team1Id;
  final String team2Id;
}

class _CreateMatchDialog extends StatefulWidget {
  const _CreateMatchDialog({required this.teams, required this.teamName});

  final List<Map<String, dynamic>> teams;
  final String Function(Object?, String) teamName;

  @override
  State<_CreateMatchDialog> createState() => _CreateMatchDialogState();
}

class _CreateMatchDialogState extends State<_CreateMatchDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _team1Id;
  String? _team2Id;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Тоглолт үүсгэх'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _team1Id,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Эхний баг'),
            items: widget.teams
                .map(
                  (team) => DropdownMenuItem(
                    value: team['id'].toString(),
                    child: Text(
                      widget.teamName(team, 'Баг'),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            validator: (value) =>
                value == null ? 'Эхний багийг сонгоно уу.' : null,
            onChanged: (value) => setState(() {
              _team1Id = value;
              if (_team1Id == _team2Id) _team2Id = null;
            }),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _team2Id,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Хоёр дахь баг'),
            items: widget.teams
                .map(
                  (team) => DropdownMenuItem(
                    value: team['id'].toString(),
                    child: Text(
                      widget.teamName(team, 'Баг'),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            validator: (value) {
              if (value == null) return 'Хоёр дахь багийг сонгоно уу.';
              if (value == _team1Id) {
                return 'Хоёр өөр баг сонгоно уу.';
              }
              return null;
            },
            onChanged: (value) => setState(() => _team2Id = value),
          ),
          const SizedBox(height: 12),
          const Text(
            'Шинэ тоглолт хэсгийн шатанд хүлээгдэж буй төлөвтэй үүснэ.',
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Болих'),
      ),
      FilledButton(
        onPressed: () {
          if (!(_formKey.currentState?.validate() ?? false)) return;
          Navigator.pop(
            context,
            _MatchDraft(team1Id: _team1Id!, team2Id: _team2Id!),
          );
        },
        child: const Text('Үүсгэх'),
      ),
    ],
  );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class _ScheduleMessage extends StatelessWidget {
  const _ScheduleMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 16), action!],
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            TextButton.icon(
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
