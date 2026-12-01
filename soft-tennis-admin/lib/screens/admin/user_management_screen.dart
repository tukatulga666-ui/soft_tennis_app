import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app_theme.dart';
import '../../services/api_service.dart';

String adminUserRoleLabel(Object? role) => switch (role?.toString()) {
  'ADMIN' => 'Администратор',
  'REFEREE' => 'Шүүгч',
  'USER' => 'Тамирчин / хэрэглэгч',
  _ => 'Тодорхойгүй эрх',
};

String adminUserStatusLabel(Object? active) =>
    active == true ? 'Идэвхтэй' : 'Идэвхгүй';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({
    super.key,
    this.loadUsers,
    this.loadUser,
    this.approveReferee,
    this.rejectReferee,
  });

  final Future<Map<String, dynamic>> Function({
    String search,
    String? role,
    bool? active,
    int page,
    int pageSize,
  })?
  loadUsers;
  final Future<Map<String, dynamic>> Function(String userId)? loadUser;
  final Future<Map<String, dynamic>> Function(String userId)? approveReferee;
  final Future<Map<String, dynamic>> Function(String userId)? rejectReferee;

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  static const _pageSize = 25;

  final _api = ApiService.instance;
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _users = const [];
  int _page = 1;
  int _total = 0;
  String _role = '';
  String _active = 'ALL';
  bool _loading = true;
  String? _error;

  int get _pageCount => _total == 0 ? 1 : (_total / _pageSize).ceil();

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

  Future<void> _load({int page = 1}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final active = switch (_active) {
        'ACTIVE' => true,
        'INACTIVE' => false,
        _ => null,
      };
      final result =
          await (widget.loadUsers?.call(
                search: _searchController.text,
                role: _role,
                active: active,
                page: page,
                pageSize: _pageSize,
              ) ??
              _api.getUsers(
                search: _searchController.text,
                role: _role,
                active: active,
                page: page,
                pageSize: _pageSize,
              ));
      final rawUsers = result['items'];
      if (!mounted) return;
      setState(() {
        _users = rawUsers is List
            ? rawUsers.whereType<Map<String, dynamic>>().toList()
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

  Future<void> _showDetails(String userId) async {
    try {
      final user =
          await (widget.loadUser?.call(userId) ?? _api.getUser(userId));
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['name']?.toString() ?? 'Хэрэглэгч',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                SelectableText(user['email']?.toString() ?? 'Имэйл алга'),
                const SizedBox(height: 12),
                Text('Эрх: ${adminUserRoleLabel(user['role'])}'),
                Text('Төлөв: ${adminUserStatusLabel(user['isActive'])}'),
                if (user['surname'] != null) Text('Овог: ${user['surname']}'),
                if (user['birthDate'] is String)
                  Text('Төрсөн: ${_formatDate(user['birthDate'])}'),
                if (user['phone'] != null) Text('Утас: ${user['phone']}'),
                if (user['clubName'] != null) Text('Клуб: ${user['clubName']}'),
                if (user['registrationStatus'] != null)
                  Text('Бүртгэлийн төлөв: ${user['registrationStatus']}'),
                if (user['createdAt'] is String)
                  Text('Бүртгүүлсэн: ${_formatDate(user['createdAt'])}'),
                if (user['lastLoginAt'] is String)
                  Text('Сүүлд нэвтэрсэн: ${_formatDate(user['lastLoginAt'])}'),
                if (user['registrationStatus'] == 'PENDING') ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            Navigator.pop(context);
                            final messenger = ScaffoldMessenger.of(context);
                            try {
                              if (widget.rejectReferee case final reject?) {
                                await reject(userId);
                              } else {
                                await _api.rejectRefereeRegistration(userId);
                              }
                              if (!mounted) return;
                              await _load(page: _page);
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Шүүгчийн бүртгэлийн хүсэлт татгалзлаа.',
                                  ),
                                ),
                              );
                            } on ApiException catch (error) {
                              if (mounted) {
                                messenger.showSnackBar(
                                  SnackBar(content: Text(error.message)),
                                );
                              }
                            }
                          },
                          child: const Text('Татгалзах'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () async {
                            Navigator.pop(context);
                            final messenger = ScaffoldMessenger.of(context);
                            try {
                              if (widget.approveReferee case final approve?) {
                                await approve(userId);
                              } else {
                                await _api.approveRefereeRegistration(userId);
                              }
                              if (!mounted) return;
                              await _load(page: _page);
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text('Шүүгчийн бүртгэл батлагдлаа.'),
                                ),
                              );
                            } on ApiException catch (error) {
                              if (mounted) {
                                messenger.showSnackBar(
                                  SnackBar(content: Text(error.message)),
                                );
                              }
                            }
                          },
                          child: const Text('Батлах'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  String _formatDate(Object? value) {
    final date = value is String ? DateTime.tryParse(value)?.toLocal() : null;
    return date == null ? '—' : DateFormat('yyyy.MM.dd HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Хэрэглэгчийн удирдлага'),
      actions: [
        IconButton(
          tooltip: 'Шинэчлэх',
          onPressed: _loading ? null : () => _load(page: _page),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _load(),
                decoration: InputDecoration(
                  labelText: 'Нэр эсвэл имэйлээр хайх',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Хайлт хийх',
                    onPressed: _loading ? null : _load,
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _role,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Эрх'),
                      items: const [
                        DropdownMenuItem(value: '', child: Text('Бүгд')),
                        DropdownMenuItem(
                          value: 'USER',
                          child: Text('Хэрэглэгч'),
                        ),
                        DropdownMenuItem(
                          value: 'REFEREE',
                          child: Text('Шүүгч'),
                        ),
                        DropdownMenuItem(value: 'ADMIN', child: Text('Админ')),
                      ],
                      onChanged: _loading
                          ? null
                          : (value) {
                              if (value == null) return;
                              setState(() => _role = value);
                              _load();
                            },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _active,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Төлөв'),
                      items: const [
                        DropdownMenuItem(value: 'ALL', child: Text('Бүгд')),
                        DropdownMenuItem(
                          value: 'ACTIVE',
                          child: Text('Идэвхтэй'),
                        ),
                        DropdownMenuItem(
                          value: 'INACTIVE',
                          child: Text('Идэвхгүй'),
                        ),
                      ],
                      onChanged: _loading
                          ? null
                          : (value) {
                              if (value == null) return;
                              setState(() => _active = value);
                              _load();
                            },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Нийт $_total хэрэглэгч'),
              ),
            ],
          ),
        ),
        if (_loading)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else if (_error != null)
          Expanded(
            child: _UserMessage(
              icon: Icons.cloud_off_outlined,
              title: 'Хэрэглэгч ачаалж чадсангүй',
              message: _error!,
              action: TextButton.icon(
                onPressed: () => _load(page: _page),
                icon: const Icon(Icons.refresh),
                label: const Text('Дахин оролдох'),
              ),
            ),
          )
        else if (_users.isEmpty)
          const Expanded(
            child: _UserMessage(
              icon: Icons.people_outline,
              title: 'Хэрэглэгч олдсонгүй',
              message: 'Хайлт болон шүүлтүүрээ өөрчилж үзнэ үү.',
            ),
          )
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _load(page: _page),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                itemCount: _users.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final user = _users[index];
                  final userId = user['id']?.toString();
                  final active = user['isActive'] == true;
                  return Card(
                    child: ListTile(
                      onTap: userId == null ? null : () => _showDetails(userId),
                      leading: CircleAvatar(
                        backgroundColor: active
                            ? AppColors.secondary.withValues(alpha: 0.12)
                            : AppColors.muted.withValues(alpha: 0.12),
                        child: Icon(
                          switch (user['role']) {
                            'ADMIN' => Icons.admin_panel_settings_outlined,
                            'REFEREE' => Icons.sports_tennis,
                            _ => Icons.person_outline,
                          },
                          color: active ? AppColors.secondary : AppColors.muted,
                        ),
                      ),
                      title: Text(
                        user['name']?.toString() ?? 'Нэргүй хэрэглэгч',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${user['email'] ?? 'Имэйл алга'}\n'
                        '${adminUserRoleLabel(user['role'])} • '
                        '${adminUserStatusLabel(user['isActive'])}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  );
                },
              ),
            ),
          ),
        if (!_loading && _error == null && _total > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: _page > 1 ? () => _load(page: _page - 1) : null,
                  icon: const Icon(Icons.chevron_left),
                  label: const Text('Өмнөх'),
                ),
                Text('$_page / $_pageCount'),
                TextButton.icon(
                  onPressed: _page < _pageCount
                      ? () => _load(page: _page + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                  label: const Text('Дараах'),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _UserMessage extends StatelessWidget {
  const _UserMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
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
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    ),
  );
}
