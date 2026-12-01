import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app_theme.dart';
import '../../services/api_service.dart';
import '../../services/offline_storage.dart';

String? _normalizedMatchSetupStatus(Object? status) =>
    status?.toString().trim().toUpperCase();

bool _matchesSetupStatus(Map<String, dynamic> match, String filter) {
  final status = _normalizedMatchSetupStatus(match['status']);
  return switch (filter.trim().toUpperCase()) {
    'ACTIVE' => status == 'ONGOING' || status == 'CONFLICT_PENDING',
    'PENDING' => status == 'PENDING' || status == 'SCHEDULED',
    'COMPLETED' => status == 'COMPLETED' || status == 'FINISHED',
    _ => true,
  };
}

bool isCurrentMatchSetupRequest({
  required String requestedTournamentId,
  required String? selectedTournamentId,
  required int requestId,
  required int latestRequestId,
}) =>
    requestedTournamentId == selectedTournamentId &&
    requestId == latestRequestId;

bool isCurrentTournamentSetupRequest({
  required int requestId,
  required int latestRequestId,
}) => requestId == latestRequestId;

String matchSetupFilterAfterSelection({
  required String tappedFilter,
  required bool isSelected,
}) => isSelected ? tappedFilter : 'ALL';

List<Map<String, dynamic>> filterMatchSetupTournaments(
  List<Map<String, dynamic>> tournaments,
) {
  final seenIds = <String>{};
  return List.unmodifiable(
    tournaments.where((tournament) {
      final id = matchSetupTournamentId(tournament['id']);
      return id != null && seenIds.add(id);
    }),
  );
}

String? selectMatchSetupTournament(
  List<Map<String, dynamic>> tournaments,
  String? currentTournamentId,
) {
  final validTournaments = filterMatchSetupTournaments(tournaments);
  final normalizedCurrentId = matchSetupTournamentId(currentTournamentId);
  if (validTournaments.any(
    (tournament) =>
        matchSetupTournamentId(tournament['id']) == normalizedCurrentId,
  )) {
    return normalizedCurrentId;
  }
  return validTournaments.isEmpty
      ? null
      : matchSetupTournamentId(validTournaments.first['id']);
}

bool matchSetupIsRefereeRole(Map<String, String>? session) =>
    session?['role']?.trim().toUpperCase() == 'REFEREE';

bool _matchesSetupQuery(Map<String, dynamic> match, String query) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return true;
  final isNumericQuery = RegExp(r'^\d+$').hasMatch(normalizedQuery);
  final courtNumber = match['courtNumber']?.toString().trim();
  final values = <String>[
    match['id']?.toString() ?? '',
    matchSetupStatusLabel(match['status']),
    match['status']?.toString() ?? '',
    matchSetupStageLabel(match['stage']),
    match['stage']?.toString() ?? '',
    if (!isNumericQuery) matchSetupTimeLabel(match['startTime']),
    if (!isNumericQuery && courtNumber != null) ...[
      'Талбай $courtNumber',
      courtNumber,
    ],
    for (final teamKey in ['team1', 'team2'])
      if (match[teamKey] is Map)
        (match[teamKey] as Map)['name']?.toString() ?? '',
  ];
  return (isNumericQuery && courtNumber == normalizedQuery) ||
      values.any((value) => value.toLowerCase().contains(normalizedQuery));
}

List<Map<String, dynamic>> filterMatchSetupMatches(
  List<Map<String, dynamic>> matches, {
  String statusFilter = 'ALL',
  String query = '',
}) {
  final filtered = matches.asMap().entries.where((entry) {
    final match = entry.value;
    return _matchesSetupStatus(match, statusFilter) &&
        _matchesSetupQuery(match, query);
  }).toList();
  filtered.sort((a, b) {
    final first = a.value;
    final second = b.value;
    int priority(Map<String, dynamic> match) =>
        switch (_normalizedMatchSetupStatus(match['status'])) {
          'ONGOING' => 0,
          'CONFLICT_PENDING' => 1,
          'PENDING' || 'SCHEDULED' => 2,
          'COMPLETED' || 'FINISHED' => 3,
          _ => 4,
        };
    final priorityComparison = priority(first).compareTo(priority(second));
    if (priorityComparison != 0) return priorityComparison;
    final aTime = DateTime.tryParse(first['startTime']?.toString() ?? '');
    final bTime = DateTime.tryParse(second['startTime']?.toString() ?? '');
    if (aTime == null) {
      return bTime == null ? a.key.compareTo(b.key) : 1;
    }
    if (bTime == null) return -1;
    final timeComparison = aTime.compareTo(bTime);
    return timeComparison == 0 ? a.key.compareTo(b.key) : timeComparison;
  });
  return List.unmodifiable(filtered.map((entry) => entry.value));
}

String matchSetupStatusLabel(Object? status) {
  final value = status?.toString().trim();
  return switch (value?.toUpperCase()) {
    'ONGOING' => 'ШУУД',
    'CONFLICT_PENDING' => 'ЗӨРЧИЛ',
    'COMPLETED' || 'FINISHED' => 'ДУУССАН',
    'PENDING' || 'SCHEDULED' => 'ХҮЛЭЭЖ БУЙ',
    null || '' => 'ТОДОРХОЙГҮЙ',
    _ => value!,
  };
}

String matchSetupTeamName(Object? team, String fallback) {
  if (team is! Map) return fallback;
  final name = team['name'];
  if (name is! String) return fallback;
  final normalizedName = name.trim();
  return normalizedName.isEmpty ? fallback : normalizedName;
}

String? matchSetupMatchId(Object? id) {
  if (id is! String) return null;
  final value = id.trim();
  return value.isEmpty ? null : value;
}

String? matchSetupTournamentId(Object? id) => matchSetupMatchId(id);

String matchSetupTournamentTitle(Object? title) {
  if (title is! String) return 'Нэргүй тэмцээн';
  final normalizedTitle = title.trim();
  return normalizedTitle.isEmpty ? 'Нэргүй тэмцээн' : normalizedTitle;
}

String matchSetupVisibleCountLabel(int count, {required bool isLoading}) =>
    isLoading && count == 0
    ? 'Хуваарь ачаалж байна...'
    : '$count тоглолт харагдаж байна';

bool matchSetupIsFinished(Object? status) =>
    _normalizedMatchSetupStatus(status) == 'COMPLETED' ||
    _normalizedMatchSetupStatus(status) == 'FINISHED';

bool matchSetupHasConflict(Object? status) =>
    _normalizedMatchSetupStatus(status) == 'CONFLICT_PENDING';

bool matchSetupCanScore(Object? status) =>
    switch (_normalizedMatchSetupStatus(status)) {
      'PENDING' || 'SCHEDULED' || 'ONGOING' || 'CONFLICT_PENDING' => true,
      _ => false,
    };

String matchSetupActionLabel({
  required Object? status,
  required bool hasValidMatchId,
}) {
  if (matchSetupIsFinished(status)) return 'Тоглолт дууссан';
  if (!matchSetupCanScore(status)) return 'Төлөв тодорхойгүй';
  if (!hasValidMatchId) return 'ID тодорхойгүй';
  if (matchSetupHasConflict(status)) return 'Зөрчил шалгах';
  return 'Оноо хөтлөх';
}

String matchSetupStageLabel(Object? stage) {
  final value = stage?.toString().trim();
  return switch (value?.toUpperCase()) {
    'GROUP' => 'Хэсгийн шат',
    'PLAYOFF' => 'Хасагдах шат',
    'SEMI_FINAL' => 'Хагас шигшээ',
    'QUARTER_FINAL' => 'Шөвгийн найм',
    'FINAL' => 'Шигшээ',
    null || '' => 'Шат тодорхойгүй',
    _ => value!,
  };
}

String matchSetupScoreLabel(Map<String, dynamic> match) {
  final status = _normalizedMatchSetupStatus(match['status']);
  if (status != 'ONGOING' &&
      status != 'CONFLICT_PENDING' &&
      status != 'COMPLETED' &&
      status != 'FINISHED') {
    return 'Тоглолт эхлээгүй';
  }
  final team1Score = match['gamesWonTeam1'];
  final team2Score = match['gamesWonTeam2'];
  if (team1Score is! int ||
      team2Score is! int ||
      team1Score < 0 ||
      team2Score < 0) {
    return 'Оноо тодорхойгүй';
  }
  return '$team1Score : $team2Score';
}

String matchSetupTimeLabel(Object? startTime) {
  if (startTime is! String) return 'Цаг товлоогүй';
  final normalizedStartTime = startTime.trim();
  if (normalizedStartTime.isEmpty) return 'Цаг товлоогүй';
  final date = DateTime.tryParse(normalizedStartTime)?.toLocal();
  if (date == null) return 'Цаг товлоогүй';
  return DateFormat('MM.dd • HH:mm').format(date);
}

typedef MatchSetupTournamentLoader =
    Future<List<Map<String, dynamic>>> Function();
typedef MatchSetupMatchLoader = Future<List<Map<String, dynamic>>> Function(
  String tournamentId,
);
typedef MatchSetupSessionLoader = Future<Map<String, String>?> Function();

class MatchSetupScreen extends StatefulWidget {
  const MatchSetupScreen({
    super.key,
    this.loadTournaments,
    this.loadMatches,
    this.readSession,
  });

  final MatchSetupTournamentLoader? loadTournaments;
  final MatchSetupMatchLoader? loadMatches;
  final MatchSetupSessionLoader? readSession;

  @override
  State<MatchSetupScreen> createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends State<MatchSetupScreen> {
  final _api = ApiService.instance;
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _tournaments = [];
  List<Map<String, dynamic>> _matches = [];
  String? _selectedTournamentId;
  String _selectedFilter = 'ALL';
  bool _isReferee = false;
  bool _loading = true;
  bool _matchLoadFailed = false;
  String? _error;
  int _matchRequestId = 0;
  int _tournamentRequestId = 0;

  List<Map<String, dynamic>> get _visibleMatches => filterMatchSetupMatches(
    _matches,
    statusFilter: _selectedFilter,
    query: _searchController.text,
  );

  int _countForFilter(String filter) =>
      _matches.where((match) => _matchesSetupStatus(match, filter)).length;

  void _clearMatchFilters() {
    _searchController.clear();
    FocusScope.of(context).unfocus();
    setState(() => _selectedFilter = 'ALL');
  }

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
    final requestId = ++_tournamentRequestId;
    _matchRequestId += 1;
    setState(() {
      _loading = true;
      _matchLoadFailed = false;
      _error = null;
    });
    try {
      final results = await Future.wait([
        (widget.loadTournaments ?? _api.getTournaments)(),
        (widget.readSession ?? OfflineStorage.instance.readSession)(),
      ]);
      if (!mounted ||
          !isCurrentTournamentSetupRequest(
            requestId: requestId,
            latestRequestId: _tournamentRequestId,
          )) {
        return;
      }
      final tournaments = filterMatchSetupTournaments(
        results[0] as List<Map<String, dynamic>>,
      );
      final session = results[1] as Map<String, String>?;
      final selected = selectMatchSetupTournament(
        tournaments,
        _selectedTournamentId,
      );
      final selectionChanged = _selectedTournamentId != selected;
      setState(() {
        _tournaments = tournaments;
        if (selectionChanged) {
          _matches = [];
          _searchController.clear();
          _selectedFilter = 'ALL';
        }
        _selectedTournamentId = selected;
        _isReferee = matchSetupIsRefereeRole(session);
      });
      if (selected == null || !matchSetupIsRefereeRole(session)) {
        setState(() => _loading = false);
      } else {
        await _loadMatches(selected);
      }
    } on ApiException catch (error) {
      if (!mounted ||
          !isCurrentTournamentSetupRequest(
            requestId: requestId,
            latestRequestId: _tournamentRequestId,
          )) {
        return;
      }
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'match setup',
          context: ErrorDescription('while loading tournaments and session'),
        ),
      );
      if (!mounted ||
          !isCurrentTournamentSetupRequest(
            requestId: requestId,
            latestRequestId: _tournamentRequestId,
          )) {
        return;
      }
      setState(() {
        _error = 'Хуваарь ачаалж чадсангүй. Дахин оролдоно уу.';
        _loading = false;
      });
    }
  }

  Future<void> _loadMatches(String tournamentId) async {
    final requestId = ++_matchRequestId;
    setState(() {
      _loading = true;
      _matchLoadFailed = false;
      _error = null;
    });
    try {
      final matches = await (widget.loadMatches ?? _api.getMatchesByTournament)(
        tournamentId,
      );
      if (!mounted ||
          !isCurrentMatchSetupRequest(
            requestedTournamentId: tournamentId,
            selectedTournamentId: _selectedTournamentId,
            requestId: requestId,
            latestRequestId: _matchRequestId,
          )) {
        return;
      }
      setState(() {
        _matches = matches;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted ||
          !isCurrentMatchSetupRequest(
            requestedTournamentId: tournamentId,
            selectedTournamentId: _selectedTournamentId,
            requestId: requestId,
            latestRequestId: _matchRequestId,
          )) {
        return;
      }
      setState(() {
        _matchLoadFailed = true;
        _error = error.message;
        _loading = false;
      });
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'match setup',
          context: ErrorDescription('while loading tournament matches'),
        ),
      );
      if (!mounted ||
          !isCurrentMatchSetupRequest(
            requestedTournamentId: tournamentId,
            selectedTournamentId: _selectedTournamentId,
            requestId: requestId,
            latestRequestId: _matchRequestId,
          )) {
        return;
      }
      setState(() {
        _matchLoadFailed = true;
        _error = 'Тоглолтын хуваарь ачаалж чадсангүй. Дахин оролдоно уу.';
        _loading = false;
      });
    }
  }

  Future<void> _openMatch(String matchId) async {
    final tournamentId = _selectedTournamentId;
    await context.push('/match-score', extra: matchId);
    if (!mounted ||
        tournamentId == null ||
        tournamentId != _selectedTournamentId) {
      return;
    }
    await _loadMatches(tournamentId);
  }

  Future<void> _reloadSelectedMatches() async {
    final tournamentId = _selectedTournamentId;
    if (tournamentId != null) await _loadMatches(tournamentId);
  }

  Future<void> _retryLoad() async {
    if (_matchLoadFailed) {
      await _reloadSelectedMatches();
    } else {
      await _loadTournaments();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Тоглолт сонгох'),
      actions: [
        IconButton(
          tooltip: 'Тэмцээн, хуваарийг шинэчлэх',
          onPressed: _loading ? null : _loadTournaments,
          icon: const Icon(Icons.refresh),
        ),
        IconButton(
          tooltip: 'Оноолтын дүрэм',
          onPressed: () => context.push('/scoring-rules'),
          icon: const Icon(Icons.menu_book_outlined),
        ),
      ],
    ),
    body: _loading && _tournaments.isEmpty
        ? const Center(child: CircularProgressIndicator())
        : _error != null && _tournaments.isEmpty
        ? _SetupMessage(
            icon: Icons.cloud_off_outlined,
            title: 'Хуваарь ачаалж чадсангүй',
            message: _error!,
            onRetry: _loadTournaments,
          )
        : !_isReferee
        ? const _SetupMessage(
            icon: Icons.lock_outline,
            title: 'Шүүгчийн эрх шаардлагатай',
            message: 'Оноо хөтлөх эрхтэй шүүгчээр нэвтэрнэ үү.',
          )
        : _tournaments.isEmpty
        ? const _SetupMessage(
            icon: Icons.emoji_events_outlined,
            title: 'Тэмцээн алга',
            message: 'Оноо хөтлөх тэмцээн одоогоор байхгүй байна.',
          )
        : Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      key: ValueKey(_selectedTournamentId),
                      initialValue: _selectedTournamentId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Тэмцээн',
                        prefixIcon: Icon(Icons.emoji_events_outlined),
                      ),
                      items: _tournaments
                          .map(
                            (item) => DropdownMenuItem(
                              value: matchSetupTournamentId(item['id']),
                              child: Text(
                                matchSetupTournamentTitle(item['title']),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (id) {
                        if (id == null) return;
                        _tournamentRequestId += 1;
                        setState(() {
                          _selectedTournamentId = id;
                          _matches = [];
                          _searchController.clear();
                          _selectedFilter = 'ALL';
                        });
                        _loadMatches(id);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => FocusScope.of(context).unfocus(),
                      decoration: InputDecoration(
                        hintText: 'Баг, ID, шат, талбай, цаг, төлөвөөр хайх',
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
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final filter in const [
                            ('ALL', 'Бүгд'),
                            ('ACTIVE', 'Шууд / зөрчил'),
                            ('PENDING', 'Хүлээгдэж буй'),
                            ('COMPLETED', 'Дууссан'),
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(
                                  '${filter.$2} (${_countForFilter(filter.$1)})',
                                ),
                                selected: _selectedFilter == filter.$1,
                                onSelected: (isSelected) => setState(
                                  () => _selectedFilter =
                                      matchSetupFilterAfterSelection(
                                        tappedFilter: filter.$1,
                                        isSelected: isSelected,
                                      ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        matchSetupVisibleCountLabel(
                          _visibleMatches.length,
                          isLoading: _loading && _matches.isEmpty,
                        ),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
              ),
              if (_error != null && _matches.isNotEmpty)
                MaterialBanner(
                  leading: const Icon(Icons.cloud_off_outlined),
                  content: Text(_error!),
                  actions: [
                    TextButton(
                      onPressed: _retryLoad,
                      child: const Text('Дахин оролдох'),
                    ),
                  ],
                ),
              if (_loading) const LinearProgressIndicator(minHeight: 2),
              Expanded(
                child: _matches.isEmpty
                    ? _loading
                          ? const Center(child: CircularProgressIndicator())
                          : _error != null
                          ? _SetupMessage(
                              icon: Icons.cloud_off_outlined,
                              title: 'Хуваарь шинэчилж чадсангүй',
                              message: _error!,
                              onRetry: _retryLoad,
                            )
                          : _SetupMessage(
                              icon: Icons.sports_tennis,
                              title: 'Тоглолт алга',
                              message: 'Сонгосон тэмцээнд тоглолт хуваарилаагүй байна.',
                              onRetry: _reloadSelectedMatches,
                            )
                    : _visibleMatches.isEmpty
                    ? _SetupMessage(
                        icon: Icons.search_off,
                        title: 'Тоглолт олдсонгүй',
                        message: 'Хайлт болон сонгосон шүүлтүүрт тохирох тоглолт алга.',
                        action: OutlinedButton.icon(
                          onPressed: _clearMatchFilters,
                          icon: const Icon(Icons.filter_alt_off),
                          label: const Text('Шүүлтүүр арилгах'),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          await _reloadSelectedMatches();
                        },
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: _visibleMatches.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final match = _visibleMatches[index];
                            final id = matchSetupMatchId(match['id']);
                            final status = match['status']?.toString();
                            final finished = matchSetupIsFinished(status);
                            final hasConflict = matchSetupHasConflict(status);
                            final canScore = matchSetupCanScore(status);
                            final teamsLabel =
                                '${matchSetupTeamName(match['team1'], 'Баг 1')} vs ${matchSetupTeamName(match['team2'], 'Баг 2')}';
                            final matchDetailsLabel =
                                '${matchSetupStageLabel(match['stage'])} • Талбай ${match['courtNumber'] ?? '-'} • ${matchSetupScoreLabel(match)}';
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Tooltip(
                                            message: teamsLabel,
                                            child: Text(
                                              teamsLabel,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                          ),
                                        ),
                                        _MatchStatus(status: match['status']),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Tooltip(
                                      message: matchDetailsLabel,
                                      child: Text(
                                        matchDetailsLabel,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.schedule_outlined,
                                          size: 15,
                                          color: AppColors.muted,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Tooltip(
                                            message: matchSetupTimeLabel(
                                              match['startTime'],
                                            ),
                                            child: Text(
                                              matchSetupTimeLabel(
                                                match['startTime'],
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: FilledButton.icon(
                                        onPressed: id == null || !canScore
                                            ? null
                                            : () => _openMatch(id),
                                        icon: Icon(
                                          id == null
                                              ? Icons.link_off
                                              : finished
                                              ? Icons.check_circle_outline
                                              : hasConflict
                                              ? Icons.sync_problem
                                              : canScore
                                              ? Icons.sports_tennis
                                              : Icons.help_outline,
                                        ),
                                        label: Text(
                                          matchSetupActionLabel(
                                            status: status,
                                            hasValidMatchId: id != null,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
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

class _MatchStatus extends StatelessWidget {
  const _MatchStatus({required this.status});

  final Object? status;

  @override
  Widget build(BuildContext context) {
    final value = status?.toString() ?? '';
    final normalized = value.trim().toUpperCase();
    final color = switch (normalized) {
      'ONGOING' => AppColors.accent,
      'CONFLICT_PENDING' => AppColors.warning,
      'COMPLETED' || 'FINISHED' => AppColors.muted,
      _ => AppColors.secondary,
    };
    final label = matchSetupStatusLabel(value);
    return Tooltip(
      message: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 128),
        child: Chip(
          label: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 10),
          ),
          backgroundColor: color.withValues(alpha: 0.1),
          side: BorderSide.none,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}

class _SetupMessage extends StatelessWidget {
  const _SetupMessage({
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
          if (action != null) ...[const SizedBox(height: 16), action!],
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
