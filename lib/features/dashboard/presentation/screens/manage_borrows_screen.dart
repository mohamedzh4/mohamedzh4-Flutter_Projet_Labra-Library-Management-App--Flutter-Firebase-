import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../../../data/models/borrow_model.dart';
import '../providers/dashboard_provider.dart';

class ManageBorrowsScreen extends ConsumerWidget {
  const ManageBorrowsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final borrowsAsync = ref.watch(allBorrowsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Manage Borrows'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Active'),
              Tab(text: 'History'),
            ],
          ),
        ),
        body: borrowsAsync.when(
          data: (borrows) {
            final pending = borrows.where((b) => b.isPending).toList();
            final active = borrows.where((b) => b.isActive || b.isOverdue).toList();
            final history = borrows.where((b) => b.isReturned || b.isRejected).toList();

            return TabBarView(
              children: [
                _BorrowList(
                  borrows: pending,
                  emptyMessage: 'No pending requests',
                  actions: const ['approve', 'reject'],
                ),
                _BorrowList(
                  borrows: active,
                  emptyMessage: 'No active borrows',
                  actions: const ['return'],
                ),
                _BorrowList(
                  borrows: history,
                  emptyMessage: 'No history yet',
                  actions: const [],
                ),
              ],
            );
          },
          loading: () => ListView.builder(
            itemCount: 4,
            itemBuilder: (context, index) => ShimmerWidgets.bookListItem(context),
          ),
          error: (error, _) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}

class _BorrowList extends ConsumerWidget {
  final List<BorrowModel> borrows;
  final String emptyMessage;
  final List<String> actions;

  const _BorrowList({
    required this.borrows,
    required this.emptyMessage,
    required this.actions,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (borrows.isEmpty) {
      return EmptyState(
        title: emptyMessage,
        subtitle: 'Items will appear here when available',
        icon: Icons.inbox_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: borrows.length,
      itemBuilder: (context, index) {
        final borrow = borrows[index];
        return _BorrowCard(
          borrow: borrow,
          actions: actions,
          onApprove: actions.contains('approve')
              ? () => _handleApprove(context, ref, borrow.id)
              : null,
          onReject: actions.contains('reject')
              ? () => _handleReject(context, ref, borrow.id)
              : null,
          onReturn: actions.contains('return')
              ? () => _handleReturn(context, ref, borrow.id)
              : null,
        );
      },
    );
  }

  Future<void> _handleApprove(BuildContext context, WidgetRef ref, String id) async {
    await ref.read(dashboardControllerProvider.notifier).approveBorrow(id);
    ref.invalidate(allBorrowsProvider);
    if (context.mounted) context.showSnackBar('Borrow approved!');
  }

  Future<void> _handleReject(BuildContext context, WidgetRef ref, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Request?'),
        content: const Text('The book will become available again.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(dashboardControllerProvider.notifier).rejectBorrow(id);
      ref.invalidate(allBorrowsProvider);
      if (context.mounted) context.showSnackBar('Request rejected');
    }
  }

  Future<void> _handleReturn(BuildContext context, WidgetRef ref, String id) async {
    await ref.read(dashboardControllerProvider.notifier).returnBorrow(id);
    ref.invalidate(allBorrowsProvider);
    if (context.mounted) context.showSnackBar('Book marked as returned!');
  }
}

class _BorrowCard extends StatelessWidget {
  final BorrowModel borrow;
  final List<String> actions;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onReturn;

  const _BorrowCard({
    required this.borrow,
    required this.actions,
    this.onApprove,
    this.onReject,
    this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isOverdue = borrow.isOverdue;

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
                if (isOverdue)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'OVERDUE',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${borrow.userName} (${borrow.userEmail})',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 14, color: theme.textTheme.bodySmall?.color),
                const SizedBox(width: 4),
                Text('Requested: ${borrow.requestedAt.formatted}', style: theme.textTheme.labelSmall),
              ],
            ),
            if (borrow.dueDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Icon(Icons.event_outlined, size: 14, color: isOverdue ? AppColors.error : theme.textTheme.bodySmall?.color),
                    const SizedBox(width: 4),
                    Text(
                      'Due: ${borrow.dueDate!.formatted}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isOverdue ? AppColors.error : null,
                        fontWeight: isOverdue ? FontWeight.w600 : null,
                      ),
                    ),
                  ],
                ),
              ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (onApprove != null)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onApprove,
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Approve'),
                      ),
                    ),
                  if (onApprove != null && onReject != null)
                    const SizedBox(width: 8),
                  if (onReject != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onReject,
                        icon: const Icon(Icons.close, size: 18),
                        label: const Text('Reject'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                        ),
                      ),
                    ),
                  if (onReturn != null)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onReturn,
                        icon: const Icon(Icons.assignment_returned, size: 18),
                        label: const Text('Return'),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}