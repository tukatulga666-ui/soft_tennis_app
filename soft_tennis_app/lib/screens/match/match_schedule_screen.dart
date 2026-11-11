import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app_theme.dart';
import '../../services/api_service.dart';
import '../../services/offline_storage.dart';

class MatchScheduleScreen extends StatefulWidget {
  const MatchScheduleScreen({super.key});

  @override
  State<MatchScheduleScreen> createState() => _MatchScheduleScreenState();
}

class _MatchScheduleScreenState extends State<MatchScheduleScreen> {
  final _api = ApiService.instance;
  List<Map<String, dynamic>> _tournaments = [];
  List<Map<String, dynamic>> _matches = [];
  String? _selectedTournamentId;
  String _selectedFilter = 'ALL';
  bool _loading = true;
  String? _error;
  bool _canScore = false;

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
        _api.getTournaments(),
        OfflineStorage.instance.readSession(),
      ]);
      if (!mounted) return;
      final tournaments = results[0] as List<Map<String, dynamic>>;
      final session = results[1] as Map<String, String>?;
      final selectedId =
          tournaments.any((item) => item['id'] == _selectedTournamentId)
          ? _selectedTournamentId
          : tournaments.isEmpty
          ? null
          : tournaments.first['id']?.toString();
      setState(() {
        _canScore = session?['role'] == 'REFEREE';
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
      final matches = await _api.getMatchesByTournament(tournamentId);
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

  List<Map<String, dynamic>> get _visibleMatches => _matches
      .where((match) {
        final status = match['status'];
        return switch (_selectedFilter) {
          'ACTIVE' => status == 'ONGOING' || status == 'CONFLICT_PENDING',
          'PENDING' => status == 'PENDING' || status == 'SCHEDULED',
          'COMPLETED' => status == 'COMPLETED' || status == 'FINISHED',
          _ => true,
        };
      })
      .toList(growable: false);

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
        await Navigator.pushNamed(
          context,
          '/tournament-detail',
          arguments: detail,
        );
      }
      return;
    }
    await Navigator.pushNamed(context, '/match-score', arguments: matchId);
    if (_selectedTournamentId != null) {
      await _loadMatches(_selectedTournamentId!);
    }
  }

  Future<void> _logout() async {
    await _api.logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tournament = _tournaments.where(
      (item) => item['id'] == _selectedTournamentId,
    );
    final tournamentName = tournament.isEmpty
        ? 'Тэмцээн сонгоно уу'
        : tournament.first['title']?.toString() ?? 'Тэмцээн';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Тоглолтын хуваарь'),
        actions: [
          IconButton(
            tooltip: 'Тэмцээнүүд',
            onPressed: () => Navigator.pushNamed(context, '/tournaments'),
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
                onPressed: () => Navigator.pushNamed(context, '/tournaments'),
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
                                    '${_matches.length} тоглолт • ${_matches.where((m) => m['status'] == 'ONGOING').length} шууд',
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
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              label: 'Бүгд',
                              value: 'ALL',
                              selected: _selectedFilter,
                              onSelected: (value) =>
                                  setState(() => _selectedFilter = value),
                            ),
                            _FilterChip(
                              label: 'Шууд / зөрчил',
                              value: 'ACTIVE',
                              selected: _selectedFilter,
                              onSelected: (value) =>
                                  setState(() => _selectedFilter = value),
                            ),
                            _FilterChip(
                              label: 'Хүлээгдэж буй',
                              value: 'PENDING',
                              selected: _selectedFilter,
                              onSelected: (value) =>
                                  setState(() => _selectedFilter = value),
                            ),
                            _FilterChip(
                              label: 'Дууссан',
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
                              : 'Энэ шүүлтүүрт тохирох тоглолт байхгүй.',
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
                                                'Талбай ${match['courtNumber'] ?? '-'} • ${match['stage'] ?? 'GROUP'}',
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
                                            Text(
                                              '${match['gamesWonTeam1'] ?? 0} : ${match['gamesWonTeam2'] ?? 0}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineSmall,
                                            ),
                                            const Spacer(),
                                            const Icon(
                                              Icons.schedule_outlined,
                                              size: 16,
                                              color: AppColors.muted,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              _formatDate(match['startTime']),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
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
