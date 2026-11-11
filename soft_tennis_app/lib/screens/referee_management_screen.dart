import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/api_service.dart';
import '../services/offline_storage.dart';

class RefereeManagementScreen extends StatefulWidget {
  const RefereeManagementScreen({super.key});

  @override
  State<RefereeManagementScreen> createState() =>
      _RefereeManagementScreenState();
}

class _RefereeManagementScreenState extends State<RefereeManagementScreen> {
  final _api = ApiService.instance;
  List<Map<String, dynamic>> _tournaments = [];
  List<Map<String, dynamic>> _matches = [];
  List<Map<String, dynamic>> _referees = [];
  String? _selectedTournamentId;
  bool _isAdmin = false;
  final Set<String> _transferring = {};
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
      final results = await Future.wait([
        _api.getTournaments(),
        _api.listReferees(),
        OfflineStorage.instance.readSession(),
      ]);
      if (!mounted) return;
      final tournaments = results[0] as List<Map<String, dynamic>>;
      final referees = results[1] as List<Map<String, dynamic>>;
      final session = results[2] as Map<String, String>?;
      final tournamentId =
          tournaments.any((item) => item['id'] == _selectedTournamentId)
          ? _selectedTournamentId
          : tournaments.isEmpty
          ? null
          : tournaments.first['id']?.toString();
      setState(() {
        _tournaments = tournaments;
        _referees = referees;
        _selectedTournamentId = tournamentId;
        _isAdmin = session?['role'] == 'ADMIN';
      });
      if (tournamentId == null) {
        setState(() => _loading = false);
      } else {
        await _loadMatches(tournamentId);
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

  Future<void> _transfer(Map<String, dynamic> match) async {
    final matchId = match['id']?.toString();
    if (matchId == null || _referees.isEmpty) return;
    String? selectedRefereeId;
    final explanation = TextEditingController();
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Шүүгчийн эрх шилжүүлэх'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedRefereeId,
                    decoration: const InputDecoration(labelText: 'Шинэ шүүгч'),
                    items: _referees
                        .map(
                          (referee) => DropdownMenuItem(
                            value: referee['id']?.toString(),
                            child: Text(
                              '${referee['name'] ?? 'Шүүгч'} (${referee['email'] ?? ''})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (id) =>
                        setDialogState(() => selectedRefereeId = id),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: explanation,
                    minLines: 2,
                    maxLines: 4,
                    onChanged: (_) => setDialogState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Шалтгаан',
                      hintText: 'Шилжүүлэх болсон шалтгааныг бичнэ үү.',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Болих'),
              ),
              FilledButton(
                onPressed:
                    selectedRefereeId == null || explanation.text.trim().isEmpty
                    ? null
                    : () => Navigator.pop(dialogContext, true),
                child: const Text('Шилжүүлэх'),
              ),
            ],
          ),
        ),
      );
      if (confirmed != true || selectedRefereeId == null) return;
      setState(() => _transferring.add(matchId));
      await _api.takeoverScorerLease(
        matchId: matchId,
        newScorerId: selectedRefereeId!,
        explanation: explanation.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Шүүгчийн эрх шилжлээ.')));
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      explanation.dispose();
      if (mounted) setState(() => _transferring.remove(matchId));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Шүүгчийн удирдлага'),
      actions: [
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
        ? _ManagementMessage(
            icon: Icons.cloud_off_outlined,
            title: 'Мэдээлэл ачаалж чадсангүй',
            message: _error!,
            onRetry: _load,
          )
        : !_isAdmin
        ? const _ManagementMessage(
            icon: Icons.lock_outline,
            title: 'Админы эрх шаардлагатай',
            message: 'Шүүгчийн эрхийг зөвхөн системийн админ шилжүүлнэ.',
          )
        : _tournaments.isEmpty
        ? const _ManagementMessage(
            icon: Icons.emoji_events_outlined,
            title: 'Тэмцээн алга',
            message: 'Шүүгч томилохын тулд тэмцээн үүссэн байх шаардлагатай.',
          )
        : Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedTournamentId,
                  decoration: const InputDecoration(
                    labelText: 'Тэмцээн сонгох',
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
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.badge_outlined,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_referees.length} шүүгч бүртгэлтэй',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _matches.isEmpty
                    ? const _ManagementMessage(
                        icon: Icons.sports_tennis,
                        title: 'Тоглолт алга',
                        message: 'Сонгосон тэмцээнд хуваарь үүсээгүй байна.',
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
                            final transferring =
                                id != null && _transferring.contains(id);
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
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
                                        _StatusLabel(
                                          status:
                                              match['status']?.toString() ??
                                              'PENDING',
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Талбай ${match['courtNumber'] ?? '-'} • ${match['stage'] ?? 'GROUP'}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        onPressed:
                                            _referees.isEmpty || transferring
                                            ? null
                                            : () => _transfer(match),
                                        icon: transferring
                                            ? const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                              )
                                            : const Icon(Icons.swap_horiz),
                                        label: Text(
                                          _referees.isEmpty
                                              ? 'Шүүгч бүртгэгдээгүй'
                                              : 'Шүүгчийн эрх шилжүүлэх',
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

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = status == 'ONGOING'
        ? AppColors.accent
        : status == 'CONFLICT_PENDING'
        ? AppColors.warning
        : AppColors.secondary;
    return Chip(
      label: Text(switch (status) {
        'ONGOING' => 'ШУУД',
        'CONFLICT_PENDING' => 'ЗӨРЧИЛ',
        'COMPLETED' || 'FINISHED' => 'ДУУССАН',
        _ => 'ХҮЛЭЭЖ БУЙ',
      }, style: TextStyle(color: color, fontSize: 11)),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _ManagementMessage extends StatelessWidget {
  const _ManagementMessage({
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
