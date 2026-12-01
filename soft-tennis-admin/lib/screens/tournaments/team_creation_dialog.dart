import 'package:flutter/material.dart';

import '../../services/api_service.dart';

({int minimum, int maximum})? teamMemberRange(String tournamentType) =>
    switch (tournamentType) {
      'MENS_SINGLES' || 'WOMENS_SINGLES' => (minimum: 1, maximum: 1),
      'MENS_DOUBLES' ||
      'WOMENS_DOUBLES' ||
      'MIXED_DOUBLES' => (minimum: 2, maximum: 2),
      'MENS_TEAM' || 'WOMENS_TEAM' => (minimum: 3, maximum: 6),
      'MIXED_TEAM' => (minimum: 6, maximum: 6),
      _ => null,
    };

class TeamCreationDialog extends StatefulWidget {
  const TeamCreationDialog({
    required this.tournamentId,
    required this.tournamentType,
    this.loadUsers,
    this.createTeam,
    super.key,
  });

  final String tournamentId;
  final String tournamentType;
  final Future<Map<String, dynamic>> Function({
    String search,
    int page,
    int pageSize,
  })?
  loadUsers;
  final Future<Map<String, dynamic>> Function({
    required String tournamentId,
    required List<String> userIds,
    String? name,
  })?
  createTeam;

  @override
  State<TeamCreationDialog> createState() => _TeamCreationDialogState();
}

class _TeamCreationDialogState extends State<TeamCreationDialog> {
  static const _pageSize = 100;

  final _nameController = TextEditingController();
  final _searchController = TextEditingController();
  final _api = ApiService.instance;
  final Set<String> _selectedUserIds = {};
  List<Map<String, dynamic>> _users = const [];
  int _total = 0;
  int _page = 1;
  bool _loading = true;
  bool _creating = false;
  String? _error;

  int get _pageCount => _total == 0 ? 1 : (_total / _pageSize).ceil();
  ({int minimum, int maximum})? get _memberRange =>
      teamMemberRange(widget.tournamentType);

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers({int page = 1}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result =
          await (widget.loadUsers?.call(
                search: _searchController.text,
                page: page,
                pageSize: _pageSize,
              ) ??
              _api.getUsers(
                search: _searchController.text,
                role: 'USER',
                active: true,
                registrationStatus: 'APPROVED',
                page: page,
                pageSize: _pageSize,
              ));
      final items = result['items'];
      if (!mounted) return;
      setState(() {
        _users = items is List
            ? items.whereType<Map<String, dynamic>>().toList(growable: false)
            : const [];
        _total = result['total'] is int ? result['total'] as int : 0;
        _page = result['page'] is int ? result['page'] as int : page;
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

  Future<void> _submit() async {
    final range = _memberRange;
    if (range == null) {
      setState(() => _error = 'Энэ тэмцээний төрөл тодорхойгүй байна.');
      return;
    }
    if (_selectedUserIds.length < range.minimum ||
        _selectedUserIds.length > range.maximum) {
      setState(() {
        _error =
            'Энэ төрөлд ${range.minimum == range.maximum ? '${range.minimum}' : '${range.minimum}–${range.maximum}'} гишүүн сонгоно уу.';
      });
      return;
    }

    setState(() {
      _creating = true;
      _error = null;
    });
    try {
      final name = _nameController.text.trim();
      await (widget.createTeam?.call(
            tournamentId: widget.tournamentId,
            userIds: _selectedUserIds.toList(growable: false),
            name: name.isEmpty ? null : name,
          ) ??
          _api.createTeam(
            tournamentId: widget.tournamentId,
            userIds: _selectedUserIds.toList(growable: false),
            name: name.isEmpty ? null : name,
          ));
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _creating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final range = _memberRange;
    return AlertDialog(
      title: const Text('Тэмцээнд баг нэмэх'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Багийн нэр'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Тамирчин хайх',
                suffixIcon: IconButton(
                  tooltip: 'Хайх',
                  onPressed: _loading ? null : () => _loadUsers(),
                  icon: const Icon(Icons.search),
                ),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _loadUsers(),
            ),
            if (range != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Сонгосон: ${_selectedUserIds.length}/${range.minimum == range.maximum ? range.maximum : '${range.minimum}–${range.maximum}'} • Хүйсийн шаардлагыг сервер шалгана.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Flexible(
              fit: FlexFit.loose,
              child: SizedBox(
                height: 260,
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null && _users.isEmpty
                    ? Center(child: Text(_error!, textAlign: TextAlign.center))
                    : _users.isEmpty
                    ? const Center(child: Text('Тохирох тамирчин олдсонгүй.'))
                    : ListView.builder(
                        itemCount: _users.length,
                        itemBuilder: (context, index) {
                          final user = _users[index];
                          final id = user['id']?.toString();
                          if (id == null) return const SizedBox.shrink();
                          final selected = _selectedUserIds.contains(id);
                          return CheckboxListTile(
                            value: selected,
                            dense: true,
                            title: Text(
                              user['name']?.toString() ?? 'Нэргүй тамирчин',
                            ),
                            subtitle: user['email'] == null
                                ? null
                                : Text(user['email'].toString()),
                            onChanged:
                                _creating ||
                                    (!selected &&
                                        range != null &&
                                        _selectedUserIds.length >=
                                            range.maximum)
                                ? null
                                : (value) => setState(() {
                                    if (value == true) {
                                      _selectedUserIds.add(id);
                                    } else {
                                      _selectedUserIds.remove(id);
                                    }
                                    _error = null;
                                  }),
                          );
                        },
                      ),
              ),
            ),
            if (_pageCount > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _loading || _page <= 1
                        ? null
                        : () => _loadUsers(page: _page - 1),
                    child: const Text('Өмнөх'),
                  ),
                  Text('$_page / $_pageCount'),
                  TextButton(
                    onPressed: _loading || _page >= _pageCount
                        ? null
                        : () => _loadUsers(page: _page + 1),
                    child: const Text('Дараах'),
                  ),
                ],
              ),
            if (_error != null && _users.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _creating ? null : () => Navigator.pop(context, false),
          child: const Text('Болих'),
        ),
        FilledButton(
          onPressed: _creating ? null : _submit,
          child: _creating
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Баг үүсгэх'),
        ),
      ],
    );
  }
}
