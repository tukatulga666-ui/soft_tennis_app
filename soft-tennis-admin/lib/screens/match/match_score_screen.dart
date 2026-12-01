import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../services/offline_scoring_service.dart';
import 'match_game_score.dart';

bool canFinishScoredMatch({
  required int score1,
  required int score2,
  required int maxGames,
}) {
  final gamesToWin = maxGames ~/ 2 + 1;
  return score1 != score2 && (score1 >= gamesToWin || score2 >= gamesToWin);
}

bool canRequestMatchFinish({
  required bool canScore,
  required bool isConfirming,
}) => canScore && !isConfirming;

bool canStartMatchLookup({
  required bool isOpening,
  required bool isSaving,
  required bool isConfirmingFinish,
}) => !isOpening && !isSaving && !isConfirmingFinish;

bool canChangeMatchScore({
  required bool canScore,
  required int score,
  required bool increase,
}) {
  return canScore && (increase || score > 0);
}

bool canIncreaseMatchScore({
  required bool canScore,
  required int score1,
  required int score2,
  required int maxGames,
}) {
  final gamesToWin = maxGames ~/ 2 + 1;
  return canScore && score1 < gamesToWin && score2 < gamesToWin;
}

String matchScoreProgressLabel({required int score, required int target}) =>
    '$score / $target хожил';

String matchScoringContext(Map<String, dynamic> match) {
  final tournament = match['tournament'] is Map
      ? Map<String, dynamic>.from(match['tournament'] as Map)
      : null;
  final tournamentName = tournament?['title']?.toString().trim();
  final stage = switch (match['stage']?.toString()) {
    'GROUP' => 'Хэсгийн шат',
    'SEMI_FINAL' => 'Хагас шигшээ',
    'QUARTER_FINAL' => 'Шөвгийн найм',
    'FINAL' => 'Шигшээ',
    _ => null,
  };
  final court = match['courtNumber'] == null
      ? null
      : 'Талбай ${match['courtNumber']}';
  return [
    tournamentName,
    stage,
    court,
  ].whereType<String>().where((value) => value.isNotEmpty).join(' • ');
}

String matchFinishConfirmationText({
  required String team1,
  required String team2,
  required int score1,
  required int score2,
}) => '$team1 $score1 : $score2 $team2';

bool isConfirmedMatchScoreCurrent({
  required int confirmedScore1,
  required int confirmedScore2,
  required int currentScore1,
  required int currentScore2,
}) => confirmedScore1 == currentScore1 && confirmedScore2 == currentScore2;

String? matchIdInputError(String value) =>
    value.trim().isEmpty ? 'Тоглолтын ID оруулна уу.' : null;

String matchSyncStatusLabel({
  required bool isWeb,
  required bool isQueued,
  required String? queueState,
}) {
  if (isWeb) return 'Web хувилбар: онлайн хадгалалт (offline queue ашиглахгүй)';
  if (queueState == 'SYNCED') return 'Өөрчлөлт сервертэй синк хийгдсэн';
  if (queueState == 'RESOLVED') {
    return 'Админы шийдвэр сервертэй синк хийгдсэн';
  }
  if (isQueued) {
    return switch (queueState) {
      'QUEUED' => 'Өөрчлөлт сервертэй синк хийхээр хүлээгдэж байна',
      'CONFLICT_PENDING' => 'Зөрчил илэрсэн: админы шийдвэр хүлээгдэж байна',
      _ => 'Өөрчлөлтийг сервертэй синк хүлээгдэж байна',
    };
  }
  return switch (queueState) {
    'ONGOING' => 'Тоглолт үргэлжилж байна',
    'PENDING' || 'SCHEDULED' => 'Тоглолт эхлээгүй',
    'COMPLETED' || 'FINISHED' => 'Тоглолт дууссан',
    'CONFLICT_PENDING' => 'Зөрчил илэрсэн: админы шийдвэр хүлээгдэж байна',
    null || '' => 'Төлөв тодорхойгүй',
    _ => 'Төлөв: $queueState',
  };
}

Color matchSyncMessageColor({
  required bool hasError,
  required bool hasConflict,
  required bool isSyncing,
}) {
  if (hasError) return Colors.redAccent;
  if (hasConflict) return Colors.orangeAccent;
  if (isSyncing) return Colors.blueAccent;
  return const Color(0xFF20C997);
}

class MatchScoreScreen extends StatefulWidget {
  const MatchScoreScreen({super.key, this.initialMatchId});

  final String? initialMatchId;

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
  bool _confirmingFinish = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _service.addListener(_onServiceChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final matchId = widget.initialMatchId;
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
    if (!canStartMatchLookup(
      isOpening: _opening,
      isSaving: _saving,
      isConfirmingFinish: _confirmingFinish,
    )) {
      return;
    }
    final inputError = matchIdInputError(matchId);
    if (inputError != null) {
      setState(() => _error = inputError);
      return;
    }
    final currentMatchId = _state?['match']?['id']?.toString();
    setState(() {
      _opening = true;
      _error = null;
      if (currentMatchId != null && currentMatchId != matchId) {
        _state = null;
      }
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
    required Map<String, int> scoreHistory,
  }) async {
    final state = _state;
    if (state == null ||
        _saving ||
        _opening ||
        _confirmingFinish ||
        state['canScore'] != true) {
      return;
    }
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
        scoreHistory: scoreHistory,
      );
      if (mounted) setState(() => _state = updated);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _awardPoint({required bool team1Scored}) async {
    final state = _state;
    if (state == null) return;
    final match = state['match'] as Map<String, dynamic>;
    final tournament = match['tournament'] as Map<String, dynamic>?;
    final maxGames = tournament?['maxGames'] as int? ?? 7;
    final gamePoints = matchGamePoints(
      state['scoreHistory'] ?? match['scoreHistory'],
    );
    final result = awardMatchGamePoint(
      gamesWonTeam1: state['gamesWonTeam1'] as int? ?? 0,
      gamesWonTeam2: state['gamesWonTeam2'] as int? ?? 0,
      pointsTeam1: gamePoints['team1Points']!,
      pointsTeam2: gamePoints['team2Points']!,
      winningGames: maxGames ~/ 2 + 1,
      team1Scored: team1Scored,
    );
    await _changeScore(
      team1: result.gamesWonTeam1,
      team2: result.gamesWonTeam2,
      finished: false,
      scoreHistory: {
        'team1Points': result.pointsTeam1,
        'team2Points': result.pointsTeam2,
      },
    );
  }

  Future<void> _finishMatch() async {
    var state = _state;
    if (state == null ||
        !canRequestMatchFinish(
          canScore: state['canScore'] == true && !_saving && !_opening,
          isConfirming: _confirmingFinish,
        )) {
      return;
    }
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

    final team1 =
        (match['team1'] as Map<String, dynamic>?)?['name']?.toString() ??
        'Баг 1';
    final team2 =
        (match['team2'] as Map<String, dynamic>?)?['name']?.toString() ??
        'Баг 2';
    setState(() => _confirmingFinish = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Тоглолтыг дуусгах уу?'),
          content: Text(
            '${matchFinishConfirmationText(team1: team1, team2: team2, score1: score1, score2: score2)} оноогоор тоглолтыг дуусгах гэж байна. Энэ үйлдлийг буцаах боломжгүй.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Болих'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Дуусгах'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;

      state = _state;
      if (state == null ||
          state['match']['id'] != match['id'] ||
          state['canScore'] != true) {
        return;
      }
      final latestScore1 = state['gamesWonTeam1'] as int;
      final latestScore2 = state['gamesWonTeam2'] as int;
      if (!isConfirmedMatchScoreCurrent(
        confirmedScore1: score1,
        confirmedScore2: score2,
        currentScore1: latestScore1,
        currentScore2: latestScore2,
      )) {
        setState(() {
          _error = 'Баталгаажуулснаас хойш оноо өөрчлөгдсөн тул дуусгах үйлдлийг дахин баталгаажуулна уу.';
        });
        return;
      }
      if (!canFinishScoredMatch(
        score1: latestScore1,
        score2: latestScore2,
        maxGames: maxGames,
      )) {
        setState(() {
          _error = 'Оноо өөрчлөгдсөн тул дуусгахын өмнө дахин шалгана уу.';
        });
        return;
      }
      await _changeScore(
        team1: latestScore1,
        team2: latestScore2,
        finished: true,
        scoreHistory: matchGamePoints(
          state['scoreHistory'] ?? state['match']['scoreHistory'],
        ),
      );
    } finally {
      if (mounted) setState(() => _confirmingFinish = false);
    }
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
    final canScore =
        state?['canScore'] == true &&
        !_saving &&
        !_opening &&
        !_confirmingFinish;
    final score1 = state?['gamesWonTeam1'] as int? ?? 0;
    final score2 = state?['gamesWonTeam2'] as int? ?? 0;
    final gamePoints = matchGamePoints(
      state?['scoreHistory'] ?? match?['scoreHistory'],
    );
    final points1 = gamePoints['team1Points']!;
    final points2 = gamePoints['team2Points']!;
    final tournament = match?['tournament'] as Map<String, dynamic>?;
    final maxGames = tournament?['maxGames'] as int? ?? 7;
    final gamesToWin = maxGames ~/ 2 + 1;
    final canFinish = canFinishScoredMatch(
      score1: score1,
      score2: score2,
      maxGames: maxGames,
    );
    final canAwardPoint =
        canScore && score1 < gamesToWin && score2 < gamesToWin;
    final status = state?['queueState']?.toString();

    return Scaffold(
      appBar: AppBar(title: const Text('Оноо хөтлөлт')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              controller: _matchIdController,
              enabled: !_opening && !_saving && !_confirmingFinish,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Тоглолтын ID',
                hintText: 'Тоглолтын ID оруулна уу',
                suffixIcon: IconButton(
                  tooltip: 'Тоглолт хайх',
                  onPressed:
                      canStartMatchLookup(
                        isOpening: _opening,
                        isSaving: _saving,
                        isConfirmingFinish: _confirmingFinish,
                      )
                      ? _openMatch
                      : null,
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
            if (_opening) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              Text(
                'Тоглолтын мэдээлэл ачаалж байна...',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              _MessageBox(message: _error!, color: Colors.redAccent),
            ],
            if (_service.syncMessage != null) ...[
              const SizedBox(height: 12),
              _MessageBox(
                message: _service.syncMessage!,
                color: matchSyncMessageColor(
                  hasError: _service.syncError,
                  hasConflict: status == 'CONFLICT_PENDING',
                  isSyncing: _service.isSyncing,
                ),
              ),
            ],
            if (match != null) ...[
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      if (matchScoringContext(match).isNotEmpty) ...[
                        Text(
                          matchScoringContext(match),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                      ],
                      Text(
                        '${team1?['name'] ?? 'Баг 1'}  •  ${team2?['name'] ?? 'Баг 2'}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (_saving) ...[
                        const SizedBox(height: 12),
                        const LinearProgressIndicator(),
                        const SizedBox(height: 8),
                        Text(
                          'Оноо хадгалж байна...',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                      const SizedBox(height: 24),
                      _MatchScoreTable(
                        team1: team1?['name']?.toString() ?? 'Баг 1',
                        team2: team2?['name']?.toString() ?? 'Баг 2',
                        pointsTeam1: points1,
                        pointsTeam2: points2,
                        gamesWonTeam1: score1,
                        gamesWonTeam2: score2,
                        canAwardPoint: canAwardPoint,
                        onAwardPoint: (team1Scored) =>
                            _awardPoint(team1Scored: team1Scored),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Гейм авахын тулд 4 оноо авна. 40:40 үед 2 онооны зөрүү гаргана.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 20),
                      if (status == 'CONFLICT_PENDING')
                        const _MessageBox(
                          message: 'Conflict хүлээгдэж байна. Оноо өөрчлөх болон дуусгах боломжгүй; Admin-ийн шийдвэр шаардлагатай.',
                          color: Colors.orangeAccent,
                        )
                      else if (state?['finished'] != true)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!canFinish) ...[
                              Text(
                                'Дуусгахын тулд нэг баг $gamesToWin хожилд хүрсэн байх шаардлагатай.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                            ],
                            FilledButton.icon(
                              onPressed:
                                  canRequestMatchFinish(
                                    canScore: canScore && canFinish,
                                    isConfirming: _confirmingFinish,
                                  )
                                  ? _finishMatch
                                  : null,
                              icon: const Icon(Icons.flag),
                              label: const Text('Тоглолтыг дуусгах'),
                            ),
                          ],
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
                matchSyncStatusLabel(
                  isWeb: kIsWeb,
                  isQueued: state?['isQueued'] == true,
                  queueState: status,
                ),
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

class _MatchScoreTable extends StatelessWidget {
  const _MatchScoreTable({
    required this.team1,
    required this.team2,
    required this.pointsTeam1,
    required this.pointsTeam2,
    required this.gamesWonTeam1,
    required this.gamesWonTeam2,
    required this.canAwardPoint,
    required this.onAwardPoint,
  });

  final String team1;
  final String team2;
  final int pointsTeam1;
  final int pointsTeam2;
  final int gamesWonTeam1;
  final int gamesWonTeam2;
  final bool canAwardPoint;
  final ValueChanged<bool> onAwardPoint;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final headerStyle = textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w700,
      color: const Color(0xFF536171),
    );
    final scoreStyle = textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final border = BorderSide(color: Theme.of(context).dividerColor);

    TableRow scoreRow({
      required String team,
      required int points,
      required int opponentPoints,
      required int games,
      required bool isTeam1,
    }) => TableRow(
      decoration: BoxDecoration(border: Border(top: border)),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Text(team, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Center(
            child: Text(
              matchGamePointLabel(
                points: points,
                opponentPoints: opponentPoints,
              ),
              style: scoreStyle,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Center(child: Text('$games', style: scoreStyle)),
        ),
        Center(
          child: IconButton(
            tooltip: '$team оноо нэмэх',
            onPressed: canAwardPoint ? () => onAwardPoint(isTeam1) : null,
            icon: const Icon(Icons.add_circle_outline),
            color: const Color(0xFF1769E0),
          ),
        ),
      ],
    );

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(1.15),
        2: FlexColumnWidth(0.7),
        3: FixedColumnWidth(44),
      },
      children: [
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 4),
              child: Text('Баг', style: headerStyle),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Center(child: Text('Геймийн оноо', style: headerStyle)),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Center(child: Text('Гейм', style: headerStyle)),
            ),
            const SizedBox.shrink(),
          ],
        ),
        scoreRow(
          team: team1,
          points: pointsTeam1,
          opponentPoints: pointsTeam2,
          games: gamesWonTeam1,
          isTeam1: true,
        ),
        scoreRow(
          team: team2,
          points: pointsTeam2,
          opponentPoints: pointsTeam1,
          games: gamesWonTeam2,
          isTeam1: false,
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
