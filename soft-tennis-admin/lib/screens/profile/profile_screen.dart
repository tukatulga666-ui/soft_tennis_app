import 'package:flutter/material.dart';

import '../../providers/app_session.dart';
import '../../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>> _profile;

  @override
  void initState() {
    super.initState();
    _profile = ApiService.instance.getProfile();
  }

  void _reload() {
    setState(() => _profile = ApiService.instance.getProfile());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Профайл'),
      actions: [
        IconButton(
          tooltip: 'Дахин ачаалах',
          onPressed: _reload,
          icon: const Icon(Icons.refresh),
        ),
        IconButton(
          tooltip: 'Гарах',
          onPressed: () => logoutAndNavigate(context),
          icon: const Icon(Icons.logout),
        ),
      ],
    ),
    body: FutureBuilder<Map<String, dynamic>>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is ApiException
              ? error.message
              : 'Профайлыг ачаалж чадсангүй.';
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _reload,
                  child: const Text('Дахин оролдох'),
                ),
              ],
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final profile = snapshot.data!;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              margin: const EdgeInsets.all(20),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile['name']?.toString() ?? 'Хэрэглэгч',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    _ProfileField(
                      label: 'И-мэйл',
                      value: profile['email']?.toString() ?? '—',
                    ),
                    _ProfileField(
                      label: 'Эрхийн түвшин',
                      value: _roleLabel(profile['role']?.toString()),
                    ),
                    _ProfileField(
                      label: 'Хүйс',
                      value: _genderLabel(profile['gender']?.toString()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  String _roleLabel(String? role) => switch (role) {
    'ADMIN' => 'Администратор',
    'REFEREE' => 'Шүүгч',
    'USER' => 'Хэрэглэгч',
    _ => '—',
  };

  String _genderLabel(String? gender) => switch (gender) {
    'MALE' => 'Эрэгтэй',
    'FEMALE' => 'Эмэгтэй',
    _ => '—',
  };
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );
}
