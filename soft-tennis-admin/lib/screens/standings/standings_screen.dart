import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../services/api_service.dart';

List<Map<String, dynamic>> calculateTeamStandings(
  List<Map<String, dynamic>> teams,
  List<Map<String, dynamic>> matches,
) {
  final byId = <String, Map<String, dynamic>>{};
  for (final team in teams) {
    final id = team['id']?.toString();
    if (id == null) continue;
    byId[id] = {
      'id': id,
      'name': team['name']?.toString() ?? 'Нэргүй баг',
      'groupName': team['groupName']?.toString() ?? '',
      'played': 0,
      'won': 0,
      'lost': 0,
      'gamesWon': 0,
      'gamesLost': 0,
    };
  }
  for (final match in matches) {
    if (match['status'] != 'COMPLETED' && match['status'] != 'FINISHED') {
      continue;
    }
    final team1Id = match['team1Id']?.toString();
    final team2Id = match['team2Id']?.toString();
    final team1 = team1Id == null ? null : byId[team1Id];
    final team2 = team2Id == null ? null : byId[team2Id];
    if (team1 == null || team2 == null) continue;
    final score1 = match['gamesWonTeam1'] is num
        ? (match['gamesWonTeam1'] as num).toInt()
        : 0;
    final score2 = match['gamesWonTeam2'] is num
        ? (match['gamesWonTeam2'] as num).toInt()
        : 0;
    team1['played'] = (team1['played'] as int) + 1;
    team2['played'] = (team2['played'] as int) + 1;
    team1['gamesWon'] = (team1['gamesWon'] as int) + score1;
    team1['gamesLost'] = (team1['gamesLost'] as int) + score2;
    team2['gamesWon'] = (team2['gamesWon'] as int) + score2;
    team2['gamesLost'] = (team2['gamesLost'] as int) + score1;
    final winnerId =
        match['winnerId']?.toString() ??
        (score1 == score2
            ? null
            : score1 > score2
            ? team1Id
            : team2Id);
    if (winnerId == team1Id) {
      team1['won'] = (team1['won'] as int) + 1;
      team2['lost'] = (team2['lost'] as int) + 1;
    } else if (winnerId == team2Id) {
      team2['won'] = (team2['won'] as int) + 1;
      team1['lost'] = (team1['lost'] as int) + 1;
    }
  }
  final result = byId.values.toList();
  result.sort((a, b) {
    final wins = (b['won'] as int).compareTo(a['won'] as int);
    if (wins != 0) return wins;
    final differenceA = (a['gamesWon'] as int) - (a['gamesLost'] as int);
    final differenceB = (b['gamesWon'] as int) - (b['gamesLost'] as int);
    return differenceB.compareTo(differenceA);
  });
  return result;
}

class StandingsScreen extends StatefulWidget {
  const StandingsScreen({
    super.key,
    this.tournamentId,
    this.loadTournaments,
    this.loadTournament,
    this.loadStandings,
  });

  final String? tournamentId;
  final Future<List<Map<String, dynamic>>> Function()? loadTournaments;
  final Future<Map<String, dynamic>> Function(String tournamentId)?
  loadTournament;
  final Future<List<Map<String, dynamic>>> Function(String tournamentId)?
  loadStandings;

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen> {
  final _api = ApiService.instance;
  List<Map<String, dynamic>> _tournaments = [];
  List<Map<String, dynamic>> _standings = [];
  String? _selectedTournamentId;
  String? _selectedGroup;
  bool _loading = true;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tournaments.isEmpty && _loading) _loadInitial();
  }

  Future<void> _loadInitial() async {
    final requestedId = widget.tournamentId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final tournaments =
          await (widget.loadTournaments?.call() ?? _api.getTournaments());
      if (!mounted) return;
      final selectedId = tournaments.any((item) => item['id'] == requestedId)
          ? requestedId
          : tournaments.isEmpty
          ? null
          : tournaments.first['id']?.toString();
      setState(() {
        _tournaments = tournaments;
        _selectedTournamentId = selectedId;
      });
      if (selectedId == null) {
        setState(() => _loading = false);
      } else {
        await _loadStandings(selectedId);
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

  Future<void> _loadStandings(String tournamentId) async {
    setState(() {
      _loading = true;
      _error = null;
      _selectedGroup = null;
    });
    try {
      final tournamentFuture =
          widget.loadTournament?.call(tournamentId) ??
          _api.getTournament(tournamentId);
      final standingsFuture = widget.loadStandings == null
          ? _api.getTournamentStandings(tournamentId)
          : () async {
              final matches = await widget.loadStandings!(tournamentId);
              return <String, dynamic>{'matches': matches};
            }();
      final results = await Future.wait([tournamentFuture, standingsFuture]);
      if (!mounted) return;
      final tournament = results[0];
      final teams = (tournament['teams'] as List? ?? const [])
          .whereType<Map>()
          .map(Map<String, dynamic>.from)
          .toList();
      final matches =
          results[1]['matches'] as List<Map<String, dynamic>>? ??
          const <Map<String, dynamic>>[];
      setState(() {
        _standings = calculateTeamStandings(teams, matches);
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

  List<String> get _groups => [
    '',
    ..._standings
        .map((row) => row['groupName']?.toString() ?? '')
        .where((group) => group.isNotEmpty)
        .toSet()
        .toList()
      ..sort(),
  ];

  List<Map<String, dynamic>> get _visibleStandings {
    final group = _selectedGroup;
    if (group == null || group.isEmpty) return _standings;
    return _standings.where((row) => row['groupName'] == group).toList();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Үр дүн ба чансаа'),
      actions: [
        IconButton(
          tooltip: 'Шинэчлэх',
          onPressed: _loading ? null : _loadInitial,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? _StandingsMessage(
            icon: Icons.cloud_off_outlined,
            title: 'Чансаа ачаалж чадсангүй',
            message: _error!,
            onRetry: _loadInitial,
          )
        : _tournaments.isEmpty
        ? const _StandingsMessage(
            icon: Icons.emoji_events_outlined,
            title: 'Тэмцээн алга',
            message: 'Чансааг харахын тулд тэмцээн үүссэн байх шаардлагатай.',
          )
        : RefreshIndicator(
            onRefresh: () async {
              final id = _selectedTournamentId;
              if (id == null) {
                await _loadInitial();
              } else {
                await _loadStandings(id);
              }
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedTournamentId,
                  isExpanded: true,
                  isDense: true,
                  decoration: const InputDecoration(
                    labelText: 'Тэмцээн сонгох',
                    prefixIcon: Icon(Icons.emoji_events_outlined),
                    prefixIconConstraints: BoxConstraints.tightFor(width: 40),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  items: _tournaments
                      .map(
                        (item) => DropdownMenuItem(
                          value: item['id']?.toString(),
                          child: Text(
                            item['title']?.toString() ?? 'Нэргүй тэмцээн',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (id) {
                    if (id == null) return;
                    setState(() => _selectedTournamentId = id);
                    _loadStandings(id);
                  },
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.leaderboard_outlined,
                        color: Color(0xFF67FCC6),
                        size: 30,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedTournamentTitle,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_standings.length} баг • Дууссан тоглолтын дүн',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_standings.isEmpty)
                  const _StandingsMessage(
                    icon: Icons.groups_outlined,
                    title: 'Баг бүртгэгдээгүй',
                    message: 'Энэ тэмцээнд чансаа гаргах баг алга байна.',
                  )
                else ...[
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _groups.map((group) {
                        final selected = (_selectedGroup ?? '') == group;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(group.isEmpty ? 'Бүх хэсэг' : group),
                            selected: selected,
                            onSelected: (_) => setState(
                              () =>
                                  _selectedGroup = group.isEmpty ? null : group,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _StandingsTable(rows: _visibleStandings),
                  const SizedBox(height: 12),
                  Text(
                    'Дарааллыг хожил, дараа нь авсан ба алдсан тоглоомын зөрүүгээр эрэмбэлэв.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
  );

  String get _selectedTournamentTitle {
    for (final item in _tournaments) {
      if (item['id'] == _selectedTournamentId) {
        return item['title']?.toString() ?? 'Тэмцээний чансаа';
      }
    }
    return 'Тэмцээний чансаа';
  }
}

class _StandingsTable extends StatelessWidget {
  const _StandingsTable({required this.rows});

  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Container(
          color: AppColors.surfaceLow,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: const Row(
            children: [
              SizedBox(width: 34, child: Text('#')),
              Expanded(child: Text('БАГ')),
              SizedBox(
                width: 36,
                child: Text('Т', textAlign: TextAlign.center),
              ),
              SizedBox(
                width: 36,
                child: Text('Х', textAlign: TextAlign.center),
              ),
              SizedBox(
                width: 48,
                child: Text('ЗӨРҮҮ', textAlign: TextAlign.right),
              ),
              SizedBox(
                width: 44,
                child: Text('ХОЖИЛ', textAlign: TextAlign.right),
              ),
            ],
          ),
        ),
        for (var index = 0; index < rows.length; index++)
          _StandingRow(rank: index + 1, row: rows[index]),
      ],
    ),
  );
}

class _StandingRow extends StatelessWidget {
  const _StandingRow({required this.rank, required this.row});

  final int rank;
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final won = row['gamesWon'] as int;
    final lost = row['gamesLost'] as int;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text(
              '$rank',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: rank <= 2 ? AppColors.accent : AppColors.text,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row['name']?.toString() ?? 'Баг',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if ((row['groupName'] as String).isNotEmpty)
                  Text(
                    row['groupName'] as String,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          SizedBox(
            width: 36,
            child: Text('${row['played']}', textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 36,
            child: Text('${row['won']}', textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 48,
            child: Text(
              '${won - lost > 0 ? '+' : ''}${won - lost}',
              textAlign: TextAlign.right,
              style: const TextStyle(color: AppColors.secondary),
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '${row['won']}',
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _StandingsMessage extends StatelessWidget {
  const _StandingsMessage({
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
