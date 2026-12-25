import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../data/engagement_repository.dart';
import '../../domain/gamification.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/async_view.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final name = ref.watch(myNameProvider).value;
    final stats = ref.watch(achievementsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(t.hello(name?.split(' ').first ?? ''))),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(achievementsProvider.future),
        child: AsyncView(
          value: stats,
          onRetry: () => ref.invalidate(achievementsProvider),
          builder: (s) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _LevelCard(stats: s),
              const SizedBox(height: 12),
              // Tinggi ketiga kotak disamakan walau labelnya terbungkus dua baris.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _StatTile(
                        icon: Icons.bolt,
                        color: AppConfig.accent,
                        label: t.xpWeek,
                        value: '${s.xpWeek}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.menu_book,
                        color: AppConfig.primary,
                        label: t.lessonsDone,
                        value: '${s.lessons}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.local_fire_department,
                        color: const Color(0xFFF97316),
                        label: t.bestStreak,
                        value: t.days(bestStreak(s.activeDays)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                t.quickLinks,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const QuickLinks(),
              const SizedBox(height: 24),
              Text(
                t.badgesTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final b in badges(s).entries)
                _BadgeTile(id: b.key, earned: b.value),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.stats});

  final AchievementStats stats;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lv = levelFromXp(stats.xpTotal);
    const white = Colors.white;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppConfig.primary, AppConfig.accent],
        ),
        boxShadow: [
          BoxShadow(
            color: AppConfig.accent.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.emoji_events, color: white),
              ),
              const SizedBox(width: 12),
              Text(
                t.levelLabel(lv.level),
                style: text.headlineSmall?.copyWith(color: white),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${stats.xpTotal} XP',
                  style: text.titleSmall?.copyWith(color: white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: lv.percent / 100,
              minHeight: 10,
              color: white,
              backgroundColor: white.withValues(alpha: 0.25),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            t.xpToNext(lv.current, lv.needed),
            style: text.bodyMedium?.copyWith(
              color: white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _IconBadge(icon: icon, color: color),
            const SizedBox(height: 10),
            Text(value, style: text.titleLarge),
            const SizedBox(height: 2),
            Text(
              label,
              style: text.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ikon di dalam kotak berwarna lembut (warna sama, transparansi rendah).
class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.id, required this.earned});

  final BadgeId id;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final (name, how, icon) = switch (id) {
      BadgeId.firstLesson => (
        t.badgeFirstLesson,
        t.badgeFirstLessonHow,
        Icons.menu_book,
      ),
      BadgeId.tenLessons => (
        t.badgeTenLessons,
        t.badgeTenLessonsHow,
        Icons.menu_book,
      ),
      BadgeId.fiftyLessons => (
        t.badgeFiftyLessons,
        t.badgeFiftyLessonsHow,
        Icons.menu_book,
      ),
      BadgeId.perfectQuiz => (
        t.badgePerfectQuiz,
        t.badgePerfectQuizHow,
        Icons.auto_awesome,
      ),
      BadgeId.streak7 => (
        t.badgeStreak7,
        t.badgeStreak7How,
        Icons.local_fire_department,
      ),
      BadgeId.streak30 => (
        t.badgeStreak30,
        t.badgeStreak30How,
        Icons.local_fire_department,
      ),
      BadgeId.firstCertificate => (
        t.badgeFirstCertificate,
        t.badgeFirstCertificateHow,
        Icons.workspace_premium,
      ),
      BadgeId.threeCertificates => (
        t.badgeThreeCertificates,
        t.badgeThreeCertificatesHow,
        Icons.workspace_premium,
      ),
      BadgeId.tryoutTaker => (
        t.badgeTryoutTaker,
        t.badgeTryoutTakerHow,
        Icons.gps_fixed,
      ),
      BadgeId.practice50 => (
        t.badgePractice50,
        t.badgePractice50How,
        Icons.check_circle,
      ),
    };
    final scheme = Theme.of(context).colorScheme;
    return Opacity(
      opacity: earned ? 1 : 0.45,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: earned
              ? scheme.secondaryContainer
              : scheme.surfaceContainerHighest,
          child: Icon(
            icon,
            color: earned ? scheme.onSecondaryContainer : scheme.outline,
          ),
        ),
        title: Text(name),
        subtitle: Text(how),
        trailing: earned ? Icon(Icons.check, color: scheme.primary) : null,
      ),
    );
  }
}

/// Pintu masuk fitur di luar tab bawah (try-out, kelas live, kelas sekolah).
class QuickLinks extends StatelessWidget {
  const QuickLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final links = [
      (
        Icons.timer_outlined,
        t.tryoutTitle,
        '/tryouts',
        const Color(0xFFF97316),
      ),
      (Icons.videocam_outlined, t.liveTitle, '/live', const Color(0xFFEF4444)),
      (
        Icons.groups_outlined,
        t.classesTitle,
        '/classes',
        const Color(0xFF0085FF),
      ),
      (
        Icons.family_restroom,
        t.parentTitle,
        '/parent',
        const Color(0xFF8B5CF6),
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.3,
      children: [
        for (final (icon, label, route, color) in links)
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push(route),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    _IconBadge(icon: icon, color: color),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
