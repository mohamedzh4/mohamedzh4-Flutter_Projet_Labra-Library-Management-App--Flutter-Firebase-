import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../data/models/borrow_model.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../providers/profile_provider.dart';

class BorrowHistoryScreen extends ConsumerWidget {
  const BorrowHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Not signed in')),
      );
    }

    final borrowsAsync = ref.watch(userBorrowsStreamProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Borrow History'),
      ),
      body: borrowsAsync.when(
        data: (borrows) {
          if (borrows.isEmpty) {
            return const EmptyState(
              title: 'No borrows yet',
              subtitle: 'Books you borrow will appear here',
              icon: Icons.menu_book_outlined,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: borrows.length,
            itemBuilder: (context, index) {
              return _BorrowHistoryCard(borrow: borrows[index]);
            },
          );
        },
        loading: () => ListView.builder(
          itemCount: 4,
          itemBuilder: (context, index) => const _BorrowShimmer(),
        ),
        error: (error, _) => EmptyState(
          title: 'Error',
          subtitle: error.toString(),
          icon: Icons.error_outline,
        ),
      ),
    );
  }
}

class _BorrowHistoryCard extends StatelessWidget {
  final BorrowModel borrow;

  const _BorrowHistoryCard({required this.borrow});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    Color statusColor;
    IconData statusIcon;

    switch (borrow.status) {
      case BorrowStatus.pending:
        statusColor = AppColors.warning;
        statusIcon = Icons.schedule;
        break;
      case BorrowStatus.active:
        statusColor = borrow.isOverdue ? AppColors.error : AppColors.secondary;
        statusIcon = borrow.isOverdue ? Icons.warning : Icons.book;
        break;
      case BorrowStatus.returned:
        statusColor = AppColors.success;
        statusIcon = Icons.check_circle;
        break;
      case BorrowStatus.rejected:
        statusColor = AppColors.error;
        statusIcon = Icons.cancel;
        break;
      case BorrowStatus.overdue:
        statusColor = AppColors.error;
        statusIcon = Icons.warning;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    borrow.bookTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        borrow.status.name.capitalize,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Requested:',
              value: borrow.requestedAt.formatted,
            ),
            if (borrow.dueDate != null)
              _InfoRow(
                icon: Icons.event_outlined,
                label: 'Due Date:',
                value: borrow.dueDate!.formatted,
                valueColor: borrow.isOverdue ? AppColors.error : null,
              ),
            if (borrow.returnedAt != null)
              _InfoRow(
                icon: Icons.check_circle_outline,
                label: 'Returned:',
                value: borrow.returnedAt!.formatted,
                valueColor: AppColors.success,
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: theme.textTheme.bodySmall?.color),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _BorrowShimmer extends StatelessWidget {
  const _BorrowShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}