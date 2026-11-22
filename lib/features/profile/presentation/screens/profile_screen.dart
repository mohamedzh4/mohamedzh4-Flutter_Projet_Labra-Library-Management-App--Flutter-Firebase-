import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../data/models/borrow_model.dart';
import '../../../../data/models/notification_model.dart';
import '../../../../data/models/user_model.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../features/notifications/presentation/providers/notifications_provider.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      body: userAsync.when(
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Not signed in'));
          }

          final borrowsAsync = ref.watch(userBorrowsStreamProvider(user.uid));
          final activitiesAsync = ref.watch(userNotificationsProvider(user.uid));

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          context.colors.primary,
                          context.colors.primaryContainer,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () => _pickAvatar(context, ref, user),
                              child: Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  _AvatarDisplay(user: user),
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: context.colors.surface,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: context.colors.primary,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.edit,
                                      size: 16,
                                      color: context.colors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              user.name,
                              style: context.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.email,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                Chip(
                                  label: Text(user.role.name.capitalize),
                                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                                  labelStyle: const TextStyle(color: Colors.white),
                                ),
                                Chip(
                                  label: Text(
                                    user.isManager ? 'Librarian manager' : 'Student reader',
                                  ),
                                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                                  labelStyle: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      _SectionCard(
                        title: 'Personal Information',
                        icon: Icons.badge_outlined,
                        child: Column(
                          children: [
                            _InfoRow(label: 'Name', value: user.name),
                            _InfoRow(label: 'Email', value: user.email),
                            _InfoRow(label: 'Role', value: user.role.name.capitalize),
                            _InfoRow(
                              label: 'Member since',
                              value: user.createdAt.formatted,
                            ),
                            if (user.lastLoginAt != null)
                              _InfoRow(
                                label: 'Last login',
                                value: user.lastLoginAt!.relativeTime,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Borrow Summary',
                        icon: Icons.library_books_outlined,
                        actionLabel: 'History',
                        onAction: () => context.push('/borrow-history'),
                        child: borrowsAsync.when(
                          data: (borrows) {
                            final active = borrows.where((b) => b.isActive).length;
                            final pending = borrows.where((b) => b.isPending).length;
                            final returned = borrows.where((b) => b.isReturned).length;
                            final overdue = borrows.where((b) => b.isOverdue).length;

                            return LayoutBuilder(
                              builder: (context, constraints) {
                                final itemWidth = (constraints.maxWidth - 12) / 2;

                                return Wrap(
                                  spacing: 12,
                                  runSpacing: 12,
                                  children: [
                                    SizedBox(
                                      width: itemWidth,
                                      child: _StatCard(label: 'Active', value: active, color: AppColors.secondary),
                                    ),
                                    SizedBox(
                                      width: itemWidth,
                                      child: _StatCard(label: 'Pending', value: pending, color: AppColors.warning),
                                    ),
                                    SizedBox(
                                      width: itemWidth,
                                      child: _StatCard(label: 'Returned', value: returned, color: AppColors.success),
                                    ),
                                    SizedBox(
                                      width: itemWidth,
                                      child: _StatCard(label: 'Overdue', value: overdue, color: AppColors.error),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Borrow History',
                        icon: Icons.history,
                        actionLabel: 'View all',
                        onAction: () => context.push('/borrow-history'),
                        child: borrowsAsync.when(
                          data: (borrows) {
                            if (borrows.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Text('No borrow requests yet.'),
                              );
                            }

                            final recentBorrows = borrows.take(3).toList();
                            return Column(
                              children: recentBorrows
                                  .map((borrow) => _BorrowPreviewTile(borrow: borrow))
                                  .toList(),
                            );
                          },
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Recent Activity',
                        icon: Icons.bolt_outlined,
                        actionLabel: 'Notifications',
                        onAction: () => context.push('/notifications'),
                        child: activitiesAsync.when(
                          data: (activities) {
                            if (activities.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Text('No recent activity yet.'),
                              );
                            }

                            final recentActivities = activities.take(5).toList();
                            return Column(
                              children: recentActivities
                                  .map((activity) => _ActivityTile(activity: activity))
                                  .toList(),
                            );
                          },
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Settings',
                        icon: Icons.settings_outlined,
                        child: Column(
                          children: [
                            _SettingsTile(
                              icon: themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
                              title: 'Theme',
                              subtitle: themeMode == ThemeMode.dark ? 'Dark' : 'Light',
                              trailing: Switch(
                                value: themeMode == ThemeMode.dark,
                                onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
                              ),
                              onTap: () => ref.read(themeModeProvider.notifier).toggle(),
                            ),
                            _SettingsTile(
                              icon: Icons.edit,
                              title: 'Edit Profile',
                              subtitle: 'Update name and avatar',
                              onTap: () => context.push('/edit-profile'),
                            ),
                            _SettingsTile(
                              icon: Icons.privacy_tip,
                              title: 'Privacy Policy',
                              subtitle: 'Open the policy page',
                              onTap: () async {
                                final url = Uri.parse(AppConstants.privacyPolicyUrl);
                                if (await canLaunchUrl(url)) {
                                  await launchUrl(url);
                                } else if (context.mounted) {
                                  context.showSnackBar('Could not launch Privacy Policy', isError: true);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        text: 'Sign Out',
                        isOutlined: true,
                        icon: Icons.logout,
                        onPressed: () => _showLogoutDialog(context, ref),
                      ),
                      const SizedBox(height: 28),
                      Center(
                        child: Text(
                          'Labra v1.0.0',
                          style: context.textTheme.labelSmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Error loading profile')),
      ),
    );
  }

  Future<void> _pickAvatar(BuildContext context, WidgetRef ref, UserModel user) async {
    final selectedAvatar = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choose an Avatar', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: List.generate(3, (index) {
                  final assetPath = 'assets/avatars/avatar_${index + 1}.svg';
                  return GestureDetector(
                    onTap: () => Navigator.pop(context, assetPath),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.transparent,
                      child: ClipOval(
                        child: SvgPicture.asset(assetPath, width: 80, height: 80),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );

    if (selectedAvatar != null) {
      await ref.read(authControllerProvider.notifier).updateProfile(
        photoUrl: selectedAvatar,
      );
      if (context.mounted) {
        context.showSnackBar('Profile photo updated!');
      }
    }
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out?'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authControllerProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

class _AvatarDisplay extends StatelessWidget {
  final UserModel user;

  const _AvatarDisplay({required this.user});

  @override
  Widget build(BuildContext context) {
    final hasAvatar = user.photoUrl != null && user.photoUrl!.isNotEmpty;

    return CircleAvatar(
      radius: 52,
      backgroundColor: Colors.white,
      child: ClipOval(
        child: hasAvatar
            ? _AvatarContent(url: user.photoUrl!)
            : Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: context.textTheme.displaySmall?.copyWith(
                  color: context.colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}

class _AvatarContent extends StatelessWidget {
  final String url;

  const _AvatarContent({required this.url});

  @override
  Widget build(BuildContext context) {
    if (url.startsWith('assets/')) {
      return SvgPicture.asset(url, width: 104, height: 104);
    }

    return Image.network(
      url,
      width: 104,
      height: 104,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Icon(
        Icons.person,
        size: 40,
        color: context.colors.primary,
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (actionLabel != null && onAction != null)
                  TextButton(
                    onPressed: onAction,
                    child: Text(actionLabel!),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.textTheme.bodySmall?.color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: context.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: color.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class _BorrowPreviewTile extends StatelessWidget {
  final BorrowModel borrow;

  const _BorrowPreviewTile({required this.borrow});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final statusColor = switch (borrow.status) {
      BorrowStatus.pending => AppColors.warning,
      BorrowStatus.active => borrow.isOverdue ? AppColors.error : AppColors.secondary,
      BorrowStatus.returned => AppColors.success,
      BorrowStatus.rejected => AppColors.error,
      BorrowStatus.overdue => AppColors.error,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerTheme.color ?? Colors.transparent),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: statusColor.withValues(alpha: 0.12),
            child: Icon(
              borrow.isPending ? Icons.schedule : Icons.menu_book,
              size: 18,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  borrow.bookTitle,
                  style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  borrow.requestedAt.formatted,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              borrow.status.name.capitalize,
              style: theme.textTheme.labelSmall?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final AppNotificationModel activity;

  const _ActivityTile({required this.activity});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final (icon, color) = _activityMeta(activity.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerTheme.color ?? Colors.transparent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  activity.body,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  activity.createdAt.timeAgo,
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  (IconData, Color) _activityMeta(NotificationType type) {
    return switch (type) {
      NotificationType.borrowApproved => (Icons.check_circle, AppColors.success),
      NotificationType.borrowRejected => (Icons.cancel, AppColors.error),
      NotificationType.borrowReturned => (Icons.assignment_returned, AppColors.secondary),
      NotificationType.borrowOverdue => (Icons.warning, AppColors.warning),
      NotificationType.bookAvailable => (Icons.menu_book, AppColors.primary),
      NotificationType.newComment => (Icons.comment, AppColors.secondary),
      NotificationType.system => (Icons.notifications, AppColors.primary),
    };
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: context.colors.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
