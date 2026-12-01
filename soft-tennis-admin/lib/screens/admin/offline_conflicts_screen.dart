import 'package:flutter/material.dart';

import '../../services/api_service.dart';

class OfflineConflictsScreen extends StatefulWidget {
  const OfflineConflictsScreen({
    super.key,
    this.loadConflicts,
    this.resolveConflict,
  });

  final Future<List<Map<String, dynamic>>> Function()? loadConflicts;
  final Future<Map<String, dynamic>> Function({
    required String matchId,
    required String choice,
    required String explanation,
  })?
  resolveConflict;

  @override
  State<OfflineConflictsScreen> createState() => _OfflineConflictsScreenState();
}

class _OfflineConflictsScreenState extends State<OfflineConflictsScreen> {
  final _api = ApiService.instance;
  List<Map<String, dynamic>> _conflicts = [];
  final Set<String> _resolving = {};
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
      final conflicts =
          await (widget.loadConflicts?.call() ??
              _api.pendingOfflineConflicts());
      if (mounted) setState(() => _conflicts = conflicts);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resolve(Map<String, dynamic> conflict) async {
    final match = conflict['match'] as Map<String, dynamic>? ?? {};
    final matchId = conflict['matchId'] as String? ?? match['id'] as String?;
    if (matchId == null) {
      setState(() => _error = 'Conflict-ийн Match ID дутуу байна.');
      return;
    }
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => _ResolutionDialog(
        offlineResult: _result(conflict['originalOfflineResult']),
        serverResult: _result(conflict['originalServerResult']),
      ),
    );
    if (choice == null) return;
    final explanation = await _explanation();
    if (explanation == null) return;
    setState(() => _resolving.add(matchId));
    try {
      if (widget.resolveConflict case final resolve?) {
        await resolve(
          matchId: matchId,
          choice: choice,
          explanation: explanation,
        );
      } else {
        await _api.resolveOfflineConflict(
          matchId: matchId,
          choice: choice,
          explanation: explanation,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Conflict шийдвэрлэгдлээ.')));
      await _load();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _resolving.remove(matchId));
    }
  }

  Future<String?> _explanation() async {
    return showDialog<String>(
      context: context,
      builder: (context) => const _ExplanationDialog(),
    );
  }

  Map<String, dynamic> _result(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return const {};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline зөрчил'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
            tooltip: 'Шинэчлэх',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Дахин оролдох'),
                    ),
                  ],
                ),
              ),
            )
          : _conflicts.isEmpty
          ? const Center(child: Text('Шийдвэр хүлээж буй conflict алга.'))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _conflicts.length,
                itemBuilder: (context, index) {
                  final conflict = _conflicts[index];
                  final match =
                      conflict['match'] as Map<String, dynamic>? ?? {};
                  final matchId =
                      conflict['matchId'] as String? ??
                      match['id'] as String? ??
                      'Тодорхойгүй Match';
                  final team1 = match['team1'] as Map<String, dynamic>?;
                  final team2 = match['team2'] as Map<String, dynamic>?;
                  final scorer = conflict['scorer'] as Map<String, dynamic>?;
                  final offline = _result(conflict['originalOfflineResult']);
                  final server = _result(conflict['originalServerResult']);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${team1?['name'] ?? 'Баг 1'} vs ${team2?['name'] ?? 'Баг 2'}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          SelectableText('Match: $matchId'),
                          Text(
                            'Шүүгч: ${scorer?['name'] ?? scorer?['email'] ?? conflict['scorerId'] ?? 'Тодорхойгүй'}',
                          ),
                          const Divider(height: 24),
                          _ResultRow(title: 'Offline Result', result: offline),
                          _ResultRow(title: 'Server Result', result: server),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _resolving.contains(matchId)
                                  ? null
                                  : () => _resolve(conflict),
                              child: _resolving.contains(matchId)
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Шийдвэрлэх'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _ExplanationDialog extends StatefulWidget {
  const _ExplanationDialog();

  @override
  State<_ExplanationDialog> createState() => _ExplanationDialogState();
}

class _ExplanationDialogState extends State<_ExplanationDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Шийдвэрийн тайлбар'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      minLines: 2,
      maxLines: 5,
      onChanged: (_) => setState(() {}),
      decoration: const InputDecoration(
        labelText: 'Заавал бөглөнө',
        border: OutlineInputBorder(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Болих'),
      ),
      FilledButton(
        onPressed: _controller.text.trim().isEmpty
            ? null
            : () => Navigator.pop(context, _controller.text.trim()),
        child: const Text('Үргэлжлүүлэх'),
      ),
    ],
  );
}

class _ResolutionDialog extends StatefulWidget {
  const _ResolutionDialog({
    required this.offlineResult,
    required this.serverResult,
  });

  final Map<String, dynamic> offlineResult;
  final Map<String, dynamic> serverResult;

  @override
  State<_ResolutionDialog> createState() => _ResolutionDialogState();
}

class _ResolutionDialogState extends State<_ResolutionDialog> {
  String _choice = 'OFFLINE';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Authoritative үр дүн сонгох'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _choice,
            decoration: const InputDecoration(labelText: 'Үр дүн'),
            items: [
              DropdownMenuItem(
                value: 'OFFLINE',
                child: Text('Offline: ${_score(widget.offlineResult)}'),
              ),
              DropdownMenuItem(
                value: 'SERVER',
                child: Text('Server: ${_score(widget.serverResult)}'),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _choice = value);
            },
          ),
          const Text(
            'Сонголт Immutable Audit Log-д бүртгэгдэнэ.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Болих'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _choice),
          child: const Text('Сонгох'),
        ),
      ],
    );
  }

  String _score(Map<String, dynamic> result) =>
      '${result['gamesWonTeam1'] ?? '?'} : ${result['gamesWonTeam2'] ?? '?'}';
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.title, required this.result});

  final String title;
  final Map<String, dynamic> result;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${result['gamesWonTeam1'] ?? '?'} : ${result['gamesWonTeam2'] ?? '?'}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                result['finished'] == true ? 'Дууссан' : 'Үргэлжилж байсан',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
