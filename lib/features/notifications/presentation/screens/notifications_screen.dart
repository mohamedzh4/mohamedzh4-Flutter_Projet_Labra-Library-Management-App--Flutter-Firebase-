import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../data/models/notification_model.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../data/repositories/notification_repository.dart';
import '../providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Sign in to see notifications')),
      );
    }

    final notificationsAsync = ref.watch(userNotificationsProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () async {
              await ref.read(notificationRepositoryProvider).markAllAsRead(user.uid);
              ref.invalidate(userNotificationsProvider(user.uid));
            },
            child: const Text('Mark All Read'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(userNotificationsProvider(user.uid)),
        child: notificationsAsync.when(
          data: (notifications) {
            if (notifications.isEmpty) {
              return const EmptyState(
                title: 'No notifications',
                subtitle: 'We\'ll notify you about borrow updates and more',
                icon: Icons.notifications_none,
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                return _NotificationTile(
                  notification: notifications[index],
                  onTap: () => _handleTap(context, ref, notifications[index]),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => EmptyState(
            title: 'Error',
            subtitle: error.toString(),
            icon: Icons.error_outline,
          ),
        ),
      ),
    );
  }

  Future<void> _handleTap(BuildContext context, WidgetRef ref, AppNotificationModel notification) async {
    await ref.read(notificationRepositoryProvider).markAsRead(notification.id);
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user != null) {
      ref.invalidate(userNotificationsProvider(user.uid));
    }

    if (notification.relatedBookId != null && context.mounted) {
      context.push('/book/${notification.relatedBookId}');
    }
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotificationModel notification;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    IconData icon;
    Color color;

    switch (notification.type) {
      case NotificationType.borrowApproved:
        icon = Icons.check_circle;
        color = AppColors.success;
        break;
      case NotificationType.borrowRejected:
        icon = Icons.cancel;
        color = AppColors.error;
        break;
      case NotificationType.borrowReturned:
        icon = Icons.assignment_returned;
        color = AppColors.secondary;
        break;
      case NotificationType.borrowOverdue:
        icon = Icons.warning;
        color = AppColors.warning;
        break;
      case NotificationType.bookAvailable:
        icon = Icons.menu_book;
        color = AppColors.primary;
        break;
      case NotificationType.newComment:
        icon = Icons.comment;
        color = AppColors.secondary;
        break;
      default:
        icon = Icons.notifications;
        color = theme.textTheme.bodySmall?.color ?? Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: notification.isRead ? null : theme.colorScheme.primary.withValues(alpha: 0.03),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: notification.isRead ? null : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.body,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      notification.createdAt.timeAgo,
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              if (!notification.isRead)
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
