import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/models/notification_model.dart';
import '../../../../data/repositories/notification_repository.dart';

final userNotificationsProvider = StreamProvider.family<List<AppNotificationModel>, String>((ref, userId) {
  return ref.watch(notificationRepositoryProvider).watchUserNotifications(userId);
});
