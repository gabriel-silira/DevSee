import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/demo_session_scope.dart';
import '../../app/theme/devsee_tokens.dart';
import '../../data/models/community_models.dart' as model;
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({
    super.key,
    required this.onBack,
    required this.onOpen,
  });

  final VoidCallback onBack;
  final ValueChanged<model.Notification> onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.watch(context);
    final notifications = repository.notificationsFor(
      repository.currentUser.id,
    );
    final hasUnread = notifications.any((item) => !item.isRead);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: onBack),
        title: Text(strings.feedNotifications),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: DevSeeLayout.readingWidth,
            ),
            child: ListView(
              primary: false,
              padding: const EdgeInsets.all(DevSeeSpace.lg),
              children: [
                if (notifications.isEmpty)
                  Text(strings.noticeEmpty)
                else ...[
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: SecondaryButton(
                      label: strings.noticeMarkAll,
                      onPressed: hasUnread
                          ? repository.markAllNotificationsRead
                          : null,
                    ),
                  ),
                  const SizedBox(height: DevSeeSpace.md),
                  for (final notification in notifications)
                    Padding(
                      padding: const EdgeInsets.only(bottom: DevSeeSpace.sm),
                      child: _NoticeRow(
                        key: ValueKey(notification.id),
                        notification: notification,
                        actorName: repository
                            .userById(notification.actorId)!
                            .name,
                        onOpen: () {
                          repository.markNotificationRead(notification.id);
                          onOpen(notification);
                        },
                        onRead: () =>
                            repository.markNotificationRead(notification.id),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({
    super.key,
    required this.notification,
    required this.actorName,
    required this.onOpen,
    required this.onRead,
  });

  final model.Notification notification;
  final String actorName;
  final VoidCallback onOpen;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final read = notification.isRead;
    final (title, icon) = switch (notification.kind) {
      model.NotificationKind.follower => (
        strings.noticeFollower,
        Icons.person_add_alt_1_outlined,
      ),
      model.NotificationKind.like => (
        strings.noticeLike,
        Icons.favorite_border_rounded,
      ),
      model.NotificationKind.comment => (
        strings.noticeComment,
        Icons.chat_bubble_outline_rounded,
      ),
      model.NotificationKind.projectUpdate => (
        strings.noticeProject,
        Icons.folder_outlined,
      ),
      model.NotificationKind.mention => (
        strings.noticeMention,
        Icons.alternate_email_rounded,
      ),
    };
    final muted = theme.colorScheme.onSurfaceVariant;
    final date = DateFormat.yMMMd(strings.localeName)
        .add_jm()
        .format(notification.createdAt.toLocal());
    return Material(
      color: read ? theme.scaffoldBackgroundColor : theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: DevSeeShape.control,
        side: DevSeeShape.border,
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              hint: read ? strings.noticeRead : strings.noticeUnread,
              child: InkWell(
                onTap: onOpen,
                child: Padding(
                  padding: const EdgeInsets.all(DevSeeSpace.md),
                  child: Row(
                    children: [
                      Badge(
                        isLabelVisible: !read,
                        backgroundColor: DevSeeColors.accent,
                        child: Icon(
                          icon,
                          color: read ? muted : DevSeeColors.primary,
                        ),
                      ),
                      const SizedBox(width: DevSeeSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: theme.textTheme.titleMedium),
                            const SizedBox(height: DevSeeSpace.xs),
                            Wrap(
                              spacing: DevSeeSpace.sm,
                              runSpacing: DevSeeSpace.xs,
                              children: [
                                Text(
                                  actorName,
                                  style: theme.textTheme.bodyMedium,
                                ),
                                Text(
                                  date,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (!read)
            IconButton(
              tooltip: strings.noticeMarkRead,
              onPressed: onRead,
              icon: const Icon(Icons.done_rounded),
            )
          else
            Tooltip(
              message: strings.noticeRead,
              child: Padding(
                padding: const EdgeInsets.all(DevSeeSpace.md),
                child: Icon(Icons.done_all_rounded, color: muted),
              ),
            ),
        ],
      ),
    );
  }
}
