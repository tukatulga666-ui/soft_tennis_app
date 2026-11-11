import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../services/api_service.dart';
import '../../services/offline_storage.dart';

class MatchSetupScreen extends StatefulWidget {
  const MatchSetupScreen({super.key});

  @override
  State<MatchSetupScreen> createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends State<MatchSetupScreen> {
  final _api = ApiService.instance;
  List<Map<String, dynamic>> _tournaments = [];
  List<Map<String, dynamic>> _matches = [];
  String? _selectedTournamentId;
  bool _isReferee = false;
  bool _loading = true;
  String? _error;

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
      final selected = tournaments.isEmpty
          ? null
          : tournaments.first['id']?.toString();
      setState(() {
        _tournaments = tournaments;
        _selectedTournamentId = selected;
        _isReferee = session?['role'] == 'REFEREE';
      });
      if (selected == null) {
        setState(() => _loading = false);
      } else {
        await _loadMatches(selected);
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Тоглолт сонгох'),
      actions: [
        IconButton(
          tooltip: 'Оноолтын дүрэм',
          onPressed: () => Navigator.pushNamed(context, '/scoring-rules'),
          icon: const Icon(Icons.menu_book_outlined),
        ),
      ],
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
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
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedTournamentId,
                  decoration: const InputDecoration(
                    labelText: 'Тэмцээн',
                    prefixIcon: Icon(Icons.emoji_events_outlined),
                  ),
                  items: _tournaments
                      .map(
                        (item) => DropdownMenuItem(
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
              ),
              Expanded(
                child: _matches.isEmpty
                    ? const _SetupMessage(
                        icon: Icons.sports_tennis,
                        title: 'Тоглолт алга',
                        message:
                            'Сонгосон тэмцээнд тоглолт хуваарилаагүй байна.',
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          final id = _selectedTournamentId;
                          if (id != null) await _loadMatches(id);
                        },
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: _matches.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final match = _matches[index];
                            final team1 = match['team1'] as Map?;
                            final team2 = match['team2'] as Map?;
                            final id = match['id']?.toString();
                            final finished =
                                match['status'] == 'COMPLETED' ||
                                match['status'] == 'FINISHED';
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${team1?['name'] ?? 'Баг 1'} vs ${team2?['name'] ?? 'Баг 2'}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                        ),
                                        _MatchStatus(status: match['status']),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${match['stage'] ?? 'GROUP'} • Талбай ${match['courtNumber'] ?? '-'} • ${match['gamesWonTeam1'] ?? 0} : ${match['gamesWonTeam2'] ?? 0}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: FilledButton.icon(
                                        onPressed: id == null || finished
                                            ? null
                                            : () => Navigator.pushNamed(
                                                context,
                                                '/match-score',
                                                arguments: id,
                                              ),
                                        icon: Icon(
                                          finished
                                              ? Icons.check_circle_outline
                                              : Icons.sports_tennis,
                                        ),
                                        label: Text(
                                          finished
                                              ? 'Тоглолт дууссан'
                                              : 'Оноо хөтлөх',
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
    final color = value == 'ONGOING' ? AppColors.accent : AppColors.secondary;
    return Chip(
      label: Text(
        value == 'ONGOING'
            ? 'ШУУД'
            : value == 'COMPLETED'
            ? 'ДУУССАН'
            : 'ХҮЛЭЭЖ БУЙ',
        style: TextStyle(color: color, fontSize: 10),
      ),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _SetupMessage extends StatelessWidget {
  const _SetupMessage({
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
