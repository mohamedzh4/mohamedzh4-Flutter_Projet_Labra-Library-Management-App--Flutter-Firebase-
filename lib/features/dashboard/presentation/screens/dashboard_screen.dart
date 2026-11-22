import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../../../core/widgets/empty_state.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/stats_cards.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final recentBorrowsAsync = ref.watch(recentBorrowsProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
          ref.invalidate(recentBorrowsProvider);
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              title: const Text('Dashboard'),
              floating: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => context.push('/add-book'),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats
                    statsAsync.when(
                      data: (stats) => StatsCards(stats: stats),
                      loading: () => Row(
                        children: List.generate(
                          2,
                          (index) => Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: index == 0 ? 8 : 0),
                              child: ShimmerWidgets.dashboardCard(context),
                            ),
                          ),
                        ),
                      ),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 24),

                    // Quick Actions
                    Text(
                      'Quick Actions',
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _QuickActionCard(
                          icon: Icons.add_circle_outline,
                          label: 'Add Book',
                          color: AppColors.primary,
                          onTap: () => context.push('/add-book'),
                        ),
                        const SizedBox(width: 12),
                        _QuickActionCard(
                          icon: Icons.assignment_turned_in_outlined,
                          label: 'Manage Borrows',
                          color: AppColors.secondary,
                          onTap: () => context.push('/manage-borrows'),
                        ),
                        const SizedBox(width: 12),
                        _QuickActionCard(
                          icon: Icons.category_outlined,
                          label: 'Categories',
                          color: AppColors.warning,
                          onTap: () => context.push('/manage-categories'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Recent Borrows
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Requests',
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/manage-borrows'),
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            // Recent borrows list
            recentBorrowsAsync.when(
              data: (borrows) {
                if (borrows.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: SizedBox(
                      height: 200,
                      child: EmptyState(
                        title: 'No requests yet',
                        subtitle: 'New borrow requests will appear here',
                        icon: Icons.inbox_outlined,
                      ),
                    ),
                  );
                }

                final recent = borrows.take(5).toList();

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _RecentBorrowTile(borrow: recent[index]),
                    childCount: recent.length,
                  ),
                );
              },
              loading: () => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ShimmerWidgets.bookListItem(context),
                  childCount: 3,
                ),
              ),
              error: (error, _) => SliverToBoxAdapter(
                child: Center(child: Text('Error: $error')),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: context.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentBorrowTile extends StatelessWidget {
  final dynamic borrow;

  const _RecentBorrowTile({required this.borrow});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isPending = borrow.status.toString().contains('pending');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isPending
              ? AppColors.warning.withValues(alpha: 0.1)
              : AppColors.success.withValues(alpha: 0.1),
          child: Icon(
            isPending ? Icons.schedule : Icons.check,
            color: isPending ? AppColors.warning : AppColors.success,
            size: 20,
          ),
        ),
        title: Text(
          borrow.bookTitle,
          style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${borrow.userName} \u2022 ${borrow.requestedAt.timeAgo}',
          style: theme.textTheme.bodySmall,
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isPending
                ? AppColors.warning.withValues(alpha: 0.1)
                : AppColors.success.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            borrow.status.name.capitalize,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isPending ? AppColors.warning : AppColors.success,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        onTap: () => context.push('/manage-borrows'),
      ),
    );
  }
}