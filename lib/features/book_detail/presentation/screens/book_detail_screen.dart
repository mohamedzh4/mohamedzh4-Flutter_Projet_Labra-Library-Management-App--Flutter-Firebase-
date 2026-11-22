import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../../../data/models/comment_model.dart';
import '../../../../data/models/like_model.dart';
import '../../../../data/models/user_model.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../features/catalog/presentation/providers/catalog_provider.dart';
import '../providers/book_detail_provider.dart';

class BookDetailScreen extends ConsumerWidget {
  final String bookId;

  const BookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(bookDetailProvider(bookId));
    final commentsAsync = ref.watch(bookCommentsProvider(bookId));
    final currentUserAsync = ref.watch(currentUserProvider);

    return Scaffold(
      body: bookAsync.when(
        data: (book) {
          final user = currentUserAsync.valueOrNull;
          final userLikeAsync = user != null
              ? ref.watch(userLikeProvider((bookId: bookId, userId: user.uid)))
              : const AsyncValue<LikeType?>.data(null);

          return CustomScrollView(
            slivers: [
              // App Bar with cover
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Hero(
                    tag: 'book_cover_${book.id}',
                    child: CachedNetworkImage(
                      imageUrl: book.coverUrl ?? '',
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Shimmer.fromColors(
                        baseColor: context.isDark ? const Color(0xFF292524) : const Color(0xFFE7E0D8),
                        highlightColor: context.isDark ? const Color(0xFF44403C) : const Color(0xFFF5EDE4),
                        child: Container(color: Colors.white),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: context.colors.primary.withValues(alpha: 0.1),
                        child: Icon(
                          Icons.book_outlined,
                          size: 80,
                          color: context.colors.primary.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                  ),
                ),
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: context.colors.surface.withValues(alpha: 0.8),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.pop(),
                  ),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status badge
                      _StatusChip(status: book.status),
                      const SizedBox(height: 16),

                      // Title & Author
                      Text(
                        book.title,
                        style: context.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        book.author,
                        style: context.textTheme.titleLarge?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Category & Meta
                      Row(
                        children: [
                          _MetaChip(
                            icon: Icons.category_outlined,
                            label: book.categoryName,
                          ),
                          if (book.publishYear != null) ...[
                            const SizedBox(width: 12),
                            _MetaChip(
                              icon: Icons.calendar_today_outlined,
                              label: '${book.publishYear}',
                            ),
                          ],
                          if (book.isbn != null) ...[
                            const SizedBox(width: 12),
                            const _MetaChip(
                              icon: Icons.qr_code_outlined,
                              label: 'ISBN',
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Like/Dislike
                      userLikeAsync.when(
                        data: (userLike) => _LikeButtons(
                          book: book,
                          user: user,
                          userLike: userLike,
                          onLike: () => _handleLike(ref, bookId, user, LikeType.like),
                          onDislike: () => _handleLike(ref, bookId, user, LikeType.dislike),
                        ),
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 24),

                      // Description
                      Text(
                        'About this book',
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        book.description ?? 'No description available.',
                        style: context.textTheme.bodyLarge?.copyWith(
                          color: context.textTheme.bodySmall?.color,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Borrow/Reserve Button
                      if (user != null && user.isStudent) ...[
                        _BorrowButton(
                          book: book,
                          user: user,
                          onBorrow: () => _handleBorrow(context, ref, book, user),
                        ),
                        const SizedBox(height: 32),
                      ],

                      // Comments section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Comments',
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${commentsAsync.valueOrNull?.length ?? 0}',
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Comments list
              commentsAsync.when(
                data: (comments) {
                  if (comments.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: EmptyState(
                          title: 'No comments yet',
                          subtitle: 'Be the first to share your thoughts',
                          icon: Icons.chat_bubble_outline,
                        ),
                      ),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _CommentTile(
                        comment: comments[index],
                        currentUserId: user?.uid,
                        onDelete: () => ref
                            .read(bookDetailActionsProvider.notifier)
                            .deleteComment(bookId, comments[index].id),
                      ),
                      childCount: comments.length,
                    ),
                  );
                },
                loading: () => SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => ShimmerWidgets.commentItem(context),
                    childCount: 3,
                  ),
                ),
                error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
              ),

              // Add comment
              if (user != null)
                SliverToBoxAdapter(
                  child: _CommentInput(
                    onSubmit: (text) => ref
                        .read(bookDetailActionsProvider.notifier)
                        .addComment(
                          bookId: bookId,
                          userId: user.uid,
                          userName: user.name,
                          userPhotoUrl: user.photoUrl,
                          text: text,
                        ),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(
          title: 'Error loading book',
          subtitle: error.toString(),
          icon: Icons.error_outline,
          onAction: () => ref.invalidate(bookDetailProvider),
          actionLabel: 'Retry',
        ),
      ),
    );
  }

  void _handleLike(WidgetRef ref, String bookId, UserModel? user, LikeType type) {
    if (user == null) return;
    ref.read(bookDetailActionsProvider.notifier).toggleLike(bookId, user.uid, type);
    ref.invalidate(userLikeProvider((bookId: bookId, userId: user.uid)));
  }

  Future<void> _handleBorrow(BuildContext context, WidgetRef ref, var book, UserModel user) async {
    await ref.read(bookDetailActionsProvider.notifier).requestBorrow(
      bookId: book.id,
      bookTitle: book.title,
      bookCoverUrl: book.coverUrl ?? '',
      userId: user.uid,
      userName: user.name,
      userEmail: user.email,
    );

    final error = ref.read(bookDetailActionsProvider).error;
    if (error != null && context.mounted) {
      context.showSnackBar(error.toString(), isError: true);
    } else if (context.mounted) {
      context.showSnackBar('Borrow request submitted!');
      ref.invalidate(bookDetailProvider(bookId));
    }
  }
}

// Supporting widgets
class _StatusChip extends StatelessWidget {
  final dynamic status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    Color color;
    String label;
    IconData icon;

    switch (status.toString()) {
      case 'BookStatus.available':
      case 'available':
        color = AppColors.success;
        label = 'Available';
        icon = Icons.check_circle;
        break;
      case 'BookStatus.borrowed':
      case 'borrowed':
        color = AppColors.error;
        label = 'Borrowed';
        icon = Icons.cancel;
        break;
      default:
        color = AppColors.warning;
        label = 'Reserved';
        icon = Icons.schedule;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerTheme.color ?? Colors.transparent),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.textTheme.bodySmall?.color),
          const SizedBox(width: 6),
          Text(label, style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _LikeButtons extends StatelessWidget {
  final dynamic book;
  final UserModel? user;
  final LikeType? userLike;
  final VoidCallback onLike;
  final VoidCallback onDislike;

  const _LikeButtons({
    required this.book,
    required this.user,
    required this.userLike,
    required this.onLike,
    required this.onDislike,
  });

  @override
  Widget build(BuildContext context) {
    final isLiked = userLike == LikeType.like;
    final isDisliked = userLike == LikeType.dislike;

    return Row(
      children: [
        _AnimatedLikeButton(
          icon: Icons.thumb_up_outlined,
          activeIcon: Icons.thumb_up_rounded,
          count: book.likes,
          isActive: isLiked,
          activeColor: AppColors.success,
          onTap: user != null ? onLike : null,
        ),
        const SizedBox(width: 16),
        _AnimatedLikeButton(
          icon: Icons.thumb_down_outlined,
          activeIcon: Icons.thumb_down_rounded,
          count: book.dislikes,
          isActive: isDisliked,
          activeColor: AppColors.error,
          onTap: user != null ? onDislike : null,
        ),
      ],
    );
  }
}

class _AnimatedLikeButton extends StatefulWidget {
  final IconData icon;
  final IconData activeIcon;
  final int count;
  final bool isActive;
  final Color activeColor;
  final VoidCallback? onTap;

  const _AnimatedLikeButton({
    required this.icon,
    required this.activeIcon,
    required this.count,
    required this.isActive,
    required this.activeColor,
    this.onTap,
  });

  @override
  State<_AnimatedLikeButton> createState() => _AnimatedLikeButtonState();
}

class _AnimatedLikeButtonState extends State<_AnimatedLikeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnim = Tween<double>(begin: 1, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward().then((_) => _controller.reverse());
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return InkWell(
      onTap: widget.onTap != null ? _handleTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: widget.isActive
              ? widget.activeColor.withValues(alpha: 0.1)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: widget.isActive
                ? widget.activeColor.withValues(alpha: 0.3)
                : theme.dividerTheme.color ?? Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _scaleAnim,
              child: Icon(
                widget.isActive ? widget.activeIcon : widget.icon,
                size: 20,
                color: widget.isActive ? widget.activeColor : theme.textTheme.bodySmall?.color,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${widget.count}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: widget.isActive ? widget.activeColor : null,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BorrowButton extends StatelessWidget {
  final dynamic book;
  final UserModel user;
  final VoidCallback onBorrow;

  const _BorrowButton({
    required this.book,
    required this.user,
    required this.onBorrow,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = book.status.toString().contains('available');

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: isAvailable ? onBorrow : null,
        icon: Icon(isAvailable ? Icons.bookmark_add : Icons.bookmark),
        label: Text(isAvailable ? 'Borrow this Book' : 'Currently Unavailable'),
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final CommentModel comment;
  final String? currentUserId;
  final VoidCallback onDelete;

  const _CommentTile({
    required this.comment,
    required this.currentUserId,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isOwner = comment.userId == currentUserId;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundImage: comment.userPhotoUrl != null
                ? NetworkImage(comment.userPhotoUrl!)
                : null,
            child: comment.userPhotoUrl == null
                ? Text(comment.userName[0].toUpperCase())
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.userName,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      comment.createdAt.timeAgo,
                      style: theme.textTheme.labelSmall,
                    ),
                    if (isOwner) ...[
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () => showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Delete Comment?'),
                            content: const Text('This action cannot be undone.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  onDelete();
                                },
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment.text,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentInput extends StatefulWidget {
  final Function(String) onSubmit;

  const _CommentInput({required this.onSubmit});

  @override
  State<_CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends State<_CommentInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.dividerTheme.color ?? Colors.transparent),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: 'Write a comment...',
                  filled: true,
                  fillColor: theme.scaffoldBackgroundColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: () {
                if (_controller.text.trim().isNotEmpty) {
                  widget.onSubmit(_controller.text.trim());
                  _controller.clear();
                }
              },
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}