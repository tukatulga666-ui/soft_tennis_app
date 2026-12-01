import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app_theme.dart';
import '../../services/api_service.dart';
import '../../services/offline_storage.dart';

enum TournamentStatusFilter { all, upcoming, ongoing, completed }

List<Map<String, dynamic>> filterTournaments(
  List<Map<String, dynamic>> tournaments, {
  required String query,
  required TournamentStatusFilter status,
}) {
  final normalizedQuery = query.trim().toLowerCase();
  return tournaments
      .where((tournament) {
        final tournamentStatus = tournament['status']?.toString().toUpperCase();
        final matchesStatus = switch (status) {
          TournamentStatusFilter.all => true,
          TournamentStatusFilter.upcoming => tournamentStatus == 'UPCOMING',
          TournamentStatusFilter.ongoing => tournamentStatus == 'ONGOING',
          TournamentStatusFilter.completed => tournamentStatus == 'COMPLETED',
        };
        if (!matchesStatus) return false;
        if (normalizedQuery.isEmpty) return true;
        final title = tournament['title']?.toString().toLowerCase() ?? '';
        final type = tournament['type']?.toString().toLowerCase() ?? '';
        return title.contains(normalizedQuery) ||
            type.contains(normalizedQuery);
      })
      .toList(growable: false);
}

class TournamentListScreen extends StatefulWidget {
  const TournamentListScreen({
    super.key,
    this.loadTournaments,
    this.readSession,
    this.createTournament,
    this.updateTournamentDetails,
  });

  final Future<List<Map<String, dynamic>>> Function()? loadTournaments;
  final Future<Map<String, String>?> Function()? readSession;
  final Future<Map<String, dynamic>> Function({
    required String title,
    required String type,
    required int maxGames,
    required DateTime startDate,
    DateTime? endDate,
  })?
  createTournament;
  final Future<Map<String, dynamic>> Function({
    required String tournamentId,
    required String title,
    required DateTime startDate,
    DateTime? endDate,
  })?
  updateTournamentDetails;

  @override
  State<TournamentListScreen> createState() => _TournamentListScreenState();
}

class _TournamentListScreenState extends State<TournamentListScreen> {
  final _api = ApiService.instance;
  List<Map<String, dynamic>> _tournaments = [];
  bool _isAdmin = false;
  bool _loading = true;
  String? _error;
  final _searchController = TextEditingController();
  TournamentStatusFilter _statusFilter = TournamentStatusFilter.all;

  List<Map<String, dynamic>> get _visibleTournaments => filterTournaments(
    _tournaments,
    query: _searchController.text,
    status: _statusFilter,
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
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
      setState(() {
        _tournaments = results[0] as List<Map<String, dynamic>>;
        _isAdmin = (results[1] as Map<String, String>?)?['role'] == 'ADMIN';
        _loading = false;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = 'Тэмцээний мэдээлэл уншиж чадсангүй: $error';
          _loading = false;
        });
      }
    }
  }

  Future<void> _createTournament() async {
    final result = await showDialog<_TournamentDraft>(
      context: context,
      builder: (context) => const _CreateTournamentDialog(),
    );
    if (result == null) return;
    try {
      if (widget.createTournament case final create?) {
        await create(
          title: result.title,
          type: result.type,
          maxGames: result.maxGames,
          startDate: result.startDate,
          endDate: result.endDate,
        );
      } else {
        await _api.createTournament(
          title: result.title,
          type: result.type,
          maxGames: result.maxGames,
          startDate: result.startDate,
          endDate: result.endDate,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Тэмцээн амжилттай үүслээ.')),
      );
      await _load();
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _editTournament(Map<String, dynamic> tournament) async {
    final id = tournament['id']?.toString();
    if (id == null) return;
    final result = await showDialog<_TournamentDetailsDraft>(
      context: context,
      builder: (context) => _EditTournamentDialog(tournament: tournament),
    );
    if (result == null) return;
    try {
      if (widget.updateTournamentDetails case final update?) {
        await update(
          tournamentId: id,
          title: result.title,
          startDate: result.startDate,
          endDate: result.endDate,
        );
      } else {
        await _api.updateTournamentDetails(
          tournamentId: id,
          title: result.title,
          startDate: result.startDate,
          endDate: result.endDate,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Тэмцээний мэдээлэл шинэчлэгдлээ.')),
      );
      await _load();
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  String _statusLabel(Object? value) => switch (value) {
    'ONGOING' => 'ЯВАГДАЖ БУЙ',
    'COMPLETED' => 'ДУУССАН',
    'UPCOMING' => 'УДАХГҮЙ',
    _ => value?.toString() ?? 'ТОДОРХОЙГҮЙ',
  };

  String _typeLabel(Object? value) => switch (value) {
    'MENS_SINGLES' => 'Эрэгтэй ганцаарчилсан',
    'WOMENS_SINGLES' => 'Эмэгтэй ганцаарчилсан',
    'MENS_DOUBLES' => 'Эрэгтэй хос',
    'WOMENS_DOUBLES' => 'Эмэгтэй хос',
    'MIXED_DOUBLES' => 'Холимог хос',
    'MENS_TEAM' => 'Эрэгтэй баг',
    'WOMENS_TEAM' => 'Эмэгтэй баг',
    'MIXED_TEAM' => 'Холимог баг',
    _ => value?.toString() ?? 'Төрөл тодорхойгүй',
  };

  String _filterLabel(TournamentStatusFilter filter) => switch (filter) {
    TournamentStatusFilter.all => 'Бүгд',
    TournamentStatusFilter.upcoming => 'Удахгүй',
    TournamentStatusFilter.ongoing => 'Явагдаж буй',
    TournamentStatusFilter.completed => 'Дууссан',
  };

  Color _statusColor(Object? value) => switch (value) {
    'ONGOING' => AppColors.accent,
    'COMPLETED' => AppColors.muted,
    _ => AppColors.secondary,
  };

  String _dateRange(Map<String, dynamic> item) {
    final start = DateTime.tryParse(item['startDate']?.toString() ?? '');
    final end = DateTime.tryParse(item['endDate']?.toString() ?? '');
    if (start == null) return 'Огноо товлоогүй';
    final format = DateFormat('yyyy.MM.dd');
    return end == null || DateUtils.isSameDay(start, end)
        ? format.format(start.toLocal())
        : '${format.format(start.toLocal())} – ${format.format(end.toLocal())}';
  }

  @override
  Widget build(BuildContext context) {
    final visibleTournaments = _visibleTournaments;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Тэмцээнүүд'),
        actions: [
          IconButton(
            tooltip: 'Шинэчлэх',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
          if (_isAdmin)
            IconButton(
              tooltip: 'Тэмцээн үүсгэх',
              onPressed: _createTournament,
              icon: const Icon(Icons.add),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _ScreenMessage(
              icon: Icons.cloud_off_outlined,
              title: 'Мэдээлэл ачаалж чадсангүй',
              message: _error!,
              onRetry: _load,
            )
          : _tournaments.isEmpty
          ? _ScreenMessage(
              icon: Icons.emoji_events_outlined,
              title: 'Тэмцээн алга',
              message: _isAdmin
                  ? 'Эхний тэмцээнээ үүсгээрэй.'
                  : 'Одоогоор нийтлэгдсэн тэмцээн байхгүй байна.',
              onRetry: _load,
              action: _isAdmin
                  ? FilledButton.icon(
                      onPressed: _createTournament,
                      icon: const Icon(Icons.add),
                      label: const Text('Тэмцээн үүсгэх'),
                    )
                  : null,
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  _TournamentIntro(count: _tournaments.length),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Тэмцээний нэрээр хайх',
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Хайлт арилгах',
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final filter in TournamentStatusFilter.values)
                        FilterChip(
                          label: Text(
                            '${_filterLabel(filter)} (${filterTournaments(_tournaments, query: '', status: filter).length})',
                          ),
                          selected: _statusFilter == filter,
                          onSelected: (_) =>
                              setState(() => _statusFilter = filter),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (visibleTournaments.isEmpty)
                    _ScreenMessage(
                      icon: Icons.search_off_outlined,
                      title: 'Тохирох тэмцээн олдсонгүй',
                      message: 'Хайлт эсвэл төлөвийн шүүлтүүрээ өөрчилнө үү.',
                      action: OutlinedButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(
                            () => _statusFilter = TournamentStatusFilter.all,
                          );
                        },
                        child: const Text('Шүүлтүүр арилгах'),
                      ),
                    )
                  else
                    ...visibleTournaments.map((tournament) {
                      final id = tournament['id']?.toString();
                      final teams = tournament['teams'];
                      final matches = tournament['matches'];
                      final teamCount = teams is List ? teams.length : 0;
                      final matchCount = matches is List ? matches.length : 0;
                      final status = tournament['status'];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: id == null
                                ? null
                                : () => context.push(
                                    '/tournament-detail',
                                    extra: id,
                                  ),
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _StatusBadge(
                                        label: _statusLabel(status),
                                        color: _statusColor(status),
                                      ),
                                      const Spacer(),
                                      const Icon(
                                        Icons.calendar_month_outlined,
                                        size: 16,
                                        color: AppColors.muted,
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          _dateRange(tournament),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.right,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    tournament['title']?.toString() ??
                                        'Нэргүй тэмцээн',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                  const SizedBox(height: 14),
                                  Wrap(
                                    spacing: 16,
                                    runSpacing: 8,
                                    children: [
                                      _CountLabel(
                                        icon: Icons.groups_outlined,
                                        text: '$teamCount баг',
                                      ),
                                      _CountLabel(
                                        icon: Icons.sports_tennis,
                                        text: '$matchCount тоглолт',
                                      ),
                                      _CountLabel(
                                        icon: Icons.emoji_events_outlined,
                                        text: _typeLabel(tournament['type']),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  const Divider(height: 1),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    alignment: WrapAlignment.end,
                                    spacing: 4,
                                    children: [
                                      Text(
                                        'Дэлгэрэнгүй',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                      const Icon(Icons.arrow_forward, size: 16),
                                    ],
                                  ),
                                  if (_isAdmin && status == 'UPCOMING') ...[
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton.icon(
                                        onPressed: () =>
                                            _editTournament(tournament),
                                        icon: const Icon(
                                          Icons.edit_calendar_outlined,
                                        ),
                                        label: const Text('Нэр, огноо засах'),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}

class _TournamentDraft {
  const _TournamentDraft({
    required this.title,
    required this.type,
    required this.maxGames,
    required this.startDate,
    this.endDate,
  });

  final String title;
  final String type;
  final int maxGames;
  final DateTime startDate;
  final DateTime? endDate;
}

class _CreateTournamentDialog extends StatefulWidget {
  const _CreateTournamentDialog();

  @override
  State<_CreateTournamentDialog> createState() =>
      _CreateTournamentDialogState();
}

class _CreateTournamentDialogState extends State<_CreateTournamentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  String _type = 'MENS_SINGLES';
  int _maxGames = 7;
  DateTime? _startDate;
  DateTime? _endDate;

  static const _types = {
    'MENS_SINGLES': 'Эрэгтэй ганцаарчилсан',
    'WOMENS_SINGLES': 'Эмэгтэй ганцаарчилсан',
    'MENS_DOUBLES': 'Эрэгтэй хос',
    'WOMENS_DOUBLES': 'Эмэгтэй хос',
    'MIXED_DOUBLES': 'Холимог хос',
    'MENS_TEAM': 'Эрэгтэй баг',
    'WOMENS_TEAM': 'Эмэгтэй баг',
    'MIXED_TEAM': 'Холимог баг',
  };

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _selectDate({required bool end}) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: (end ? _endDate : _startDate) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (end) {
        _endDate = selected;
      } else {
        _startDate = selected;
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || _startDate == null) return;
    if (_endDate != null && _endDate!.isBefore(_startDate!)) return;
    Navigator.pop(
      context,
      _TournamentDraft(
        title: _titleController.text.trim(),
        type: _type,
        maxGames: _maxGames,
        startDate: _startDate!,
        endDate: _endDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    title: const Text('Шинэ тэмцээн'),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Тэмцээний нэр'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Нэрээ оруулна уу.'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _type,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Төрөл'),
              items: _types.entries
                  .map(
                    (entry) => DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _type = value);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _maxGames,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Тоглолтын формат'),
              items: [3, 5, 7, 9]
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text('$value тоглоом'),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _maxGames = value);
              },
            ),
            const SizedBox(height: 12),
            _DateButton(
              label: _startDate == null
                  ? 'Эхлэх өдөр сонгох *'
                  : 'Эхлэх: ${DateFormat('yyyy.MM.dd').format(_startDate!)}',
              onPressed: () => _selectDate(end: false),
            ),
            _DateButton(
              label: _endDate == null
                  ? 'Дуусах өдөр (заавал биш)'
                  : 'Дуусах: ${DateFormat('yyyy.MM.dd').format(_endDate!)}',
              onPressed: () => _selectDate(end: true),
            ),
            if (_startDate == null)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Эхлэх өдрийг сонгоно уу.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.error),
                ),
              ),
            if (_endDate != null &&
                _startDate != null &&
                _endDate!.isBefore(_startDate!))
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Дуусах өдөр эхлэх өдрөөс өмнө байж болохгүй.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.error),
                ),
              ),
          ],
        ),
      ),
    ),
    actions: [
      Wrap(
        alignment: WrapAlignment.end,
        spacing: 8,
        runSpacing: 8,
        children: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Болих'),
          ),
          FilledButton(onPressed: _submit, child: const Text('Үүсгэх')),
        ],
      ),
    ],
  );
}

class _TournamentDetailsDraft {
  const _TournamentDetailsDraft({
    required this.title,
    required this.startDate,
    this.endDate,
  });

  final String title;
  final DateTime startDate;
  final DateTime? endDate;
}

class _EditTournamentDialog extends StatefulWidget {
  const _EditTournamentDialog({required this.tournament});

  final Map<String, dynamic> tournament;

  @override
  State<_EditTournamentDialog> createState() => _EditTournamentDialogState();
}

class _EditTournamentDialogState extends State<_EditTournamentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late DateTime? _startDate;
  late DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.tournament['title']?.toString() ?? '',
    );
    _startDate = DateTime.tryParse(
      widget.tournament['startDate']?.toString() ?? '',
    )?.toLocal();
    _endDate = DateTime.tryParse(widget.tournament['endDate']?.toString() ?? '')
        ?.toLocal();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _selectDate({required bool end}) async {
    final currentStart = _startDate ?? DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: end ? (_endDate ?? currentStart) : currentStart,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (end) {
        _endDate = selected;
      } else {
        _startDate = selected;
      }
    });
  }

  void _submit() {
    final startDate = _startDate;
    if (!_formKey.currentState!.validate() || startDate == null) return;
    if (_endDate != null && _endDate!.isBefore(startDate)) return;
    Navigator.pop(
      context,
      _TournamentDetailsDraft(
        title: _titleController.text.trim(),
        startDate: startDate,
        endDate: _endDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    title: const Text('Тэмцээний нэр, огноо засах'),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titleController,
              autofocus: true,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Тэмцээний нэр'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Нэрээ оруулна уу.'
                  : null,
            ),
            const SizedBox(height: 12),
            _DateButton(
              label: _startDate == null
                  ? 'Эхлэх өдөр сонгох *'
                  : 'Эхлэх: ${DateFormat('yyyy.MM.dd').format(_startDate!)}',
              onPressed: () => _selectDate(end: false),
            ),
            Row(
              children: [
                Expanded(
                  child: _DateButton(
                    label: _endDate == null
                        ? 'Дуусах өдөр (заавал биш)'
                        : 'Дуусах: ${DateFormat('yyyy.MM.dd').format(_endDate!)}',
                    onPressed: () => _selectDate(end: true),
                  ),
                ),
                if (_endDate != null)
                  IconButton(
                    tooltip: 'Дуусах өдрийг арилгах',
                    onPressed: () => setState(() => _endDate = null),
                    icon: const Icon(Icons.clear),
                  ),
              ],
            ),
            if (_startDate == null)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Эхлэх өдрийг сонгоно уу.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.error),
                ),
              ),
            if (_endDate != null &&
                _startDate != null &&
                _endDate!.isBefore(_startDate!))
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Дуусах өдөр эхлэх өдрөөс өмнө байж болохгүй.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.error),
                ),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Болих'),
      ),
      FilledButton(
        onPressed:
            _startDate != null &&
                (_endDate == null || !_endDate!.isBefore(_startDate!))
            ? _submit
            : null,
        child: const Text('Хадгалах'),
      ),
    ],
  );
}

class _TournamentIntro extends StatelessWidget {
  const _TournamentIntro({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.primary, AppColors.primaryContainer],
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        const Icon(Icons.emoji_events_outlined, color: Colors.white, size: 34),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Тэмцээний мэдээлэл',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                '$count тэмцээн бүртгэлтэй байна',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ],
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

class _CountLabel extends StatelessWidget {
  const _CountLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 170),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.muted),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    ),
  );
}

class _DateButton extends StatelessWidget {
  const _DateButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.calendar_today_outlined, size: 18),
      label: Text(label),
    ),
  );
}

class _ScreenMessage extends StatelessWidget {
  const _ScreenMessage({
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
      padding: const EdgeInsets.all(28),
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
