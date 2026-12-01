import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app_theme.dart';
import '../../core/widgets/brand_logo.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Нүүр')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Center(child: BrandLogo(width: 220, height: 188)),
        const SizedBox(height: 12),
        Text(
          'Тавтай морилно уу',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Тэмцээн, хуваарь болон үр дүнгээ нэг дороос хараарай.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        _HomeAction(
          icon: Icons.calendar_month_outlined,
          title: 'Тоглолтын хуваарь',
          subtitle: 'Ирэх болон шууд тоглолтуудыг харах',
          onTap: () => context.go('/schedule'),
        ),
        _HomeAction(
          icon: Icons.emoji_events_outlined,
          title: 'Тэмцээнүүд',
          subtitle: 'Нийтлэгдсэн тэмцээнүүдийг үзэх',
          onTap: () => context.go('/tournaments'),
        ),
        _HomeAction(
          icon: Icons.leaderboard_outlined,
          title: 'Үр дүн',
          subtitle: 'Тэмцээний явц, оноог харах',
          onTap: () => context.go('/standings'),
        ),
      ],
    ),
  );
}

class _HomeAction extends StatelessWidget {
  const _HomeAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: AppColors.accentContainer,
        foregroundColor: AppColors.primary,
        child: Icon(icon),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}
