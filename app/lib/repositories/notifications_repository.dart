// lib/repositories/notifications_repository.dart
import '../config/financial_features.dart';
import '../models/notification_model.dart';
import '../services/api_client.dart';

class NotificationsRepository {
  final ApiClient _api;

  NotificationsRepository(this._api);

  /// The rows this app knows how to show, beyond the original four.
  static String get include => financialFeaturesEnabled
      ? 'moderation,mentions,gifts'
      : 'moderation,mentions';

  /// What other people did, newest first.
  Future<NotificationPage> list({
    String? cursor,
    int limit = 30,
    NotificationType? kind,
  }) async {
    final res = await _api.dio.get<Map<String, dynamic>>(
      '/notifications',
      queryParameters: {
        'limit': limit,
        if (cursor != null) 'cursor': cursor,
        if (kind != null) 'kind': kind.name,
        // Decisions about the account, what came of its reports, and
        // mentions, as rows. Asked for: an older app reads them as likes.
        'include': include,
      },
    );
    return NotificationPage.fromJson(res.data ?? const {});
  }

  /// How many have arrived since the screen was last opened.
  Future<int> unreadCount() async {
    final res = await _api.dio.get<Map<String, dynamic>>(
      '/notifications/unread',
      queryParameters: {'include': include},
    );
    return (res.data?['count'] as num?)?.toInt() ?? 0;
  }

  /// Opening the screen clears the badge.
  Future<void> markSeen() =>
      _api.dio.put<Map<String, dynamic>>('/notifications/seen');

  /// Not seeing [notificationId] again -- the composite id the list served,
  /// `like:<row id>` and friends, which is why it carries colons.
  Future<void> delete(String notificationId) => _api.dio
      .delete<void>('/notifications/${Uri.encodeComponent(notificationId)}');
}
