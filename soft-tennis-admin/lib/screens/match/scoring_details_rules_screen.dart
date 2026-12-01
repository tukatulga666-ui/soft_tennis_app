import 'package:flutter/material.dart';

import '../../app_theme.dart';

class ScoringDetailsRulesScreen extends StatelessWidget {
  const ScoringDetailsRulesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Оноолтын дүрэм')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryContainer],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.menu_book_outlined,
                color: Color(0xFF67FCC6),
                size: 30,
              ),
              SizedBox(height: 12),
              Text(
                'Оноолтын товч лавлах',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Тоглолт бүртгэхэд ашиглах үндсэн оноо, сетийн ойлголт.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text('Онооны дараалал', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        const _RuleCard(
          number: '01',
          icon: Icons.sports_score_outlined,
          title: 'Геймийн оноо',
          description: 'Оноо 0, 15, 30, 40 гэсэн дарааллаар нэмэгдэнэ. Нэг геймд 4 оноо авсан тал геймыг хожно.',
        ),
        const SizedBox(height: 10),
        const _RuleCard(
          number: '02',
          icon: Icons.swap_horiz,
          title: 'Дьюс',
          description: '40:40 болоход дьюс болно. Давуу байдал авсан тал дараагийн оноог мөн авбал геймыг хожно; эсрэг тал оноо авбал 40:40 болж буцна.',
        ),
        const SizedBox(height: 10),
        const _RuleCard(
          number: '03',
          icon: Icons.emoji_events_outlined,
          title: 'Тай-брейк',
          description: 'Тэмцээний форматаар тай-брейк тоглох бол оноог тусад нь тоолж, шаардлагатай онооны зөрүүг хангаж байж сетийг дуусгана.',
        ),
        const SizedBox(height: 22),
        Text('Тоглолтын явц', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        const _RuleCard(
          number: '04',
          icon: Icons.sports_tennis,
          title: 'Давуулалт ба талбай',
          description: 'Давуулалтын ээлж, талбай солих үеийг зохион байгуулагчийн баталсан тэмцээний журмыг дагаж бүртгэнэ.',
        ),
        const SizedBox(height: 10),
        const _RuleCard(
          number: '05',
          icon: Icons.cloud_sync_outlined,
          title: 'Offline бүртгэл',
          description: 'Сүлжээ тасарсан үед оноо төхөөрөмжид түр хадгалагдана. Холболт сэргэхэд серверт синк хийнэ; зөрчил гарвал админ шийдвэрлэнэ.',
        ),
        const SizedBox(height: 14),
        Text(
          'Тэмцээний тусгай нөхцөл болон албан ёсны журмыг зохион байгуулагчтай нягтална уу.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.description,
  });

  final String number;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.accentContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryContainer),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$number  $title',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.muted, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
