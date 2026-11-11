import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../services/offline_scoring_service.dart';

class MatchScoreScreen extends StatefulWidget {
  const MatchScoreScreen({super.key});

  @override
  State<MatchScoreScreen> createState() => _MatchScoreScreenState();
}

class _MatchScoreScreenState extends State<MatchScoreScreen>
    with WidgetsBindingObserver {
  final _matchIdController = TextEditingController();
  final _service = OfflineScoringService();
  Map<String, dynamic>? _state;
  bool _opening = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _service.addListener(_onServiceChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final argument = ModalRoute.of(context)?.settings.arguments;
      final matchId = argument is String
          ? argument
          : argument is Map<String, dynamic>
          ? argument['matchId'] as String?
          : null;
      if (matchId != null && matchId.trim().isNotEmpty) {
        _matchIdController.text = matchId;
        _openMatch();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final current = _state;
    if (state == AppLifecycleState.resumed && current != null) {
      _service.startAutomaticSync(current['match']['id'] as String);
    }
  }

  void _onServiceChanged() {
    if (!mounted) return;
    final latest = _service.latestState;
    if (latest != null && latest['match']['id'] == _state?['match']['id']) {
      setState(() => _state = latest);
    } else {
      setState(() {});
    }
  }

  Future<void> _openMatch() async {
    final matchId = _matchIdController.text.trim();
    if (matchId.isEmpty || _opening) return;
    setState(() {
      _opening = true;
      _error = null;
    });
    try {
      final state = await _service.openMatch(matchId);
      if (!mounted) return;
      setState(() => _state = state);
      _service.listenForConnectivity(matchId);
      if (!kIsWeb && state['isQueued'] == true) {
        _service.startAutomaticSync(matchId);
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _changeScore({
    required int team1,
    required int team2,
    required bool finished,
  }) async {
    final state = _state;
    if (state == null || _saving || state['canScore'] != true) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await _service.updateScore(
        state: state,
        gamesWonTeam1: team1,
        gamesWonTeam2: team2,
        finished: finished,
      );
      if (mounted) setState(() => _state = updated);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _finishMatch() async {
    final state = _state;
    if (state == null) return;
    final match = state['match'] as Map<String, dynamic>;
    final tournament = match['tournament'] as Map<String, dynamic>?;
    final maxGames = tournament?['maxGames'] as int? ?? 7;
    final gamesToWin = maxGames ~/ 2 + 1;
    final score1 = state['gamesWonTeam1'] as int;
    final score2 = state['gamesWonTeam2'] as int;
    if (score1 == score2 || (score1 < gamesToWin && score2 < gamesToWin)) {
      setState(() {
        _error =
            'Ялагчийн тоглолтын тоо $gamesToWin хүрсний дараа дуусгана уу.';
      });
      return;
    }
    await _changeScore(team1: score1, team2: score2, finished: true);
  }

  Future<void> _retrySync() async {
    final state = _state;
    if (state == null) return;
    await _service.manualRetry(state['match']['id'] as String);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _service.removeListener(_onServiceChanged);
    _service.dispose();
    _matchIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final match = state?['match'] as Map<String, dynamic>?;
    final team1 = match?['team1'] as Map<String, dynamic>?;
    final team2 = match?['team2'] as Map<String, dynamic>?;
    final canScore = state?['canScore'] == true && !_saving;
    final score1 = state?['gamesWonTeam1'] as int? ?? 0;
    final score2 = state?['gamesWonTeam2'] as int? ?? 0;
    final status = state?['queueState']?.toString();

    return Scaffold(
      appBar: AppBar(title: const Text('Offline оноо хөтлөлт')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              controller: _matchIdController,
              decoration: InputDecoration(
                labelText: 'Match ID',
                suffixIcon: IconButton(
                  onPressed: _opening ? null : _openMatch,
                  icon: _opening
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search),
                ),
              ),
              onSubmitted: (_) => _openMatch(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              _MessageBox(message: _error!, color: Colors.redAccent),
            ],
            if (_service.syncMessage != null) ...[
              const SizedBox(height: 12),
              _MessageBox(
                message: _service.syncMessage!,
                color: status == 'CONFLICT_PENDING'
                    ? Colors.orangeAccent
                    : const Color(0xFF20C997),
              ),
            ],
            if (match != null) ...[
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Text(
                        '${team1?['name'] ?? 'Баг 1'}  •  ${team2?['name'] ?? 'Баг 2'}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _ScoreColumn(
                            title: team1?['name']?.toString() ?? 'Баг 1',
                            score: score1,
                            enabled: canScore && score1 > 0,
                            onDecrease: () => _changeScore(
                              team1: score1 - 1,
                              team2: score2,
                              finished: false,
                            ),
                            onIncrease: () => _changeScore(
                              team1: score1 + 1,
                              team2: score2,
                              finished: false,
                            ),
                          ),
                          const Text(
                            ':',
                            style: TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          _ScoreColumn(
                            title: team2?['name']?.toString() ?? 'Баг 2',
                            score: score2,
                            enabled: canScore && score2 > 0,
                            onDecrease: () => _changeScore(
                              team1: score1,
                              team2: score2 - 1,
                              finished: false,
                            ),
                            onIncrease: () => _changeScore(
                              team1: score1,
                              team2: score2 + 1,
                              finished: false,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (status == 'CONFLICT_PENDING')
                        const _MessageBox(
                          message: 'Conflict хүлээгдэж байна. Оноо өөрчлөх болон дуусгах боломжгүй; Admin-ийн шийдвэр шаардлагатай.',
                          color: Colors.orangeAccent,
                        )
                      else if (state?['finished'] != true)
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: canScore ? _finishMatch : null,
                            icon: const Icon(Icons.flag),
                            label: const Text('Тоглолтыг дуусгах'),
                          ),
                        )
                      else
                        const _MessageBox(
                          message: 'Тоглолт дууссан.',
                          color: Color(0xFF20C997),
                        ),
                      if (state?['isQueued'] == true) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _service.isSyncing ? null : _retrySync,
                          icon: _service.isSyncing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.sync),
                          label: Text(
                            status == 'CONFLICT_PENDING'
                                ? 'Admin шийдвэрийг шалгах'
                                : 'Sync-ийг дахин оролдох',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                kIsWeb
                    ? 'Web хувилбар online-only. Offline queue ашиглахгүй.'
                    : 'Төлөв: ${status ?? 'ONLINE'}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScoreColumn extends StatelessWidget {
  const _ScoreColumn({
    required this.title,
    required this.score,
    required this.enabled,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String title;
  final int score;
  final bool enabled;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            title,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          '$score',
          style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
        ),
        Row(
          children: [
            IconButton(
              onPressed: enabled ? onDecrease : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            IconButton(
              onPressed: enabled ? onIncrease : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ],
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({required this.message, required this.color});

  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(message, style: TextStyle(color: color)),
    );
  }
}
