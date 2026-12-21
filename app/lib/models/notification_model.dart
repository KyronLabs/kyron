import 'package:intl/intl.dart';

import '../repositories/moderation_repository.dart';
import 'account_standing.dart';
import 'gift.dart';

/// What somebody did. The screen's tabs narrow to likes, replies, mentions
/// and follows.
///
/// [mention] is somebody writing your @handle in a post or a reply, and
/// [gift] somebody sending a gift to one of your posts.
/// [account] and [report] are Kyron's, not a person's: a decision about this
/// account, an appeal answered or a decision reversed, and what came of
/// something this account reported.
enum NotificationType {
  like,
  comment,
  follow,
  repost,
  mention,
  account,
  report,
  gift,
  purchase,
  refund,
  withdrawal,
}

/// What the team decided, as a row says it. The words are the app's, in the
/// reader's language; this is only what happened.
class AccountNoticeRow {
  /// decision, appeal or reversal.
  final String event;
  final String actionId;
  final int number;
  final ModerationKind kind;
  final ReportReason rule;
  final ReportTarget? target;
  final DateTime? endsAt;

  /// For an appeal: accepted, and the decision undone.
  final bool overturned;

  const AccountNoticeRow({
    required this.event,
    required this.actionId,
    required this.number,
    required this.kind,
    required this.rule,
    this.target,
    this.endsAt,
    this.overturned = false,
  });

  factory AccountNoticeRow.fromJson(Map<String, dynamic> json) =>
      AccountNoticeRow(
        event: json['event'] as String? ?? 'decision',
        actionId: json['actionId'] as String? ?? '',
        number: (json['number'] as num?)?.toInt() ?? 0,
        kind: ModerationKind.fromWire(json['kind']),
        rule: ReportReason.fromWire(json['rule']),
        target: ReportTarget.fromWire(json['target']),
        endsAt: DateTime.tryParse(json['endsAt'] as String? ?? '')?.toLocal(),
        overturned: json['overturned'] == true,
      );
}

/// What came of something the reader reported. Never who looked at it.
class ReportOutcomeRow {
  final bool actioned;
  final ReportTarget? target;
  final ReportReason reason;

  const ReportOutcomeRow({
    required this.actioned,
    required this.reason,
    this.target,
  });

  factory ReportOutcomeRow.fromJson(Map<String, dynamic> json) =>
      ReportOutcomeRow(
        actioned: json['outcome'] == 'ACTIONED',
        target: ReportTarget.fromWire(json['target']),
        reason: ReportReason.fromWire(json['reason']),
      );
}

/// Who did it.
class NotificationActor {
  final String id;
  final String? name;
  final String? username;
  final String? avatarUrl;

  /// Somebody on the Kyron team checked it is who it says it is.
  final bool verified;

  const NotificationActor({
    required this.id,
    this.name,
    this.username,
    this.avatarUrl,
    this.verified = false,
  });

  factory NotificationActor.fromJson(Map<String, dynamic> json) =>
      NotificationActor(
        id: json['id'] as String? ?? '',
        name: json['name'] as String?,
        username: json['username'] as String?,
        avatarUrl: json['avatarUrl'] as String?,
        verified: json['verified'] == true,
      );

  /// What the row calls them. Falls back through the display name and the
  /// handle rather than showing a blank where a name should be.
  String get label {
    final name = this.name?.trim();
    if (name != null && name.isNotEmpty) return name;
    final username = this.username?.trim();
    if (username != null && username.isNotEmpty) return '@$username';
    return 'Someone';
  }
}

class NotificationModel {
  final String id;
  final NotificationType type;

  /// Who did it. Null for [NotificationType.account] and
  /// [NotificationType.report], which are Kyron's.
  final NotificationActor? actor;

  /// The post it happened to. Null for a follow.
  final String? postId;

  /// The reply it is about, when it is about one: a reply to the reader's
  /// post, the reply that named them, or the reply a gift went to.
  final String? commentId;

  /// The start of that post, so the row says which one.
  final String? postSnippet;

  /// The post's first picture, shown at the end of the row. Null for a post
  /// of words alone, and from a server older than it.
  final String? postImage;

  /// What was written, for a comment or a mention.
  final String? content;

  final DateTime timestamp;
  final bool isRead;

  final AccountNoticeRow? account;
  final ReportOutcomeRow? report;

  /// Which gift, for a [NotificationType.gift] row.
  final GiftNote? gift;

  /// What moved in the wallet, for a purchase or a refund row.
  final WalletNoticeRow? wallet;

  /// What came of a withdrawal request, for a
  /// [NotificationType.withdrawal] row.
  final WithdrawalNoticeRow? withdrawal;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.timestamp,
    required this.isRead,
    this.actor,
    this.postId,
    this.commentId,
    this.postSnippet,
    this.postImage,
    this.content,
    this.account,
    this.report,
    this.gift,
    this.wallet,
    this.withdrawal,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final at = DateTime.tryParse(json['createdAt'] as String? ?? '');
    return NotificationModel(
      id: json['id'] as String? ?? '',
      type: switch (json['kind'] as String?) {
        'comment' => NotificationType.comment,
        'follow' => NotificationType.follow,
        'repost' => NotificationType.repost,
        'mention' => NotificationType.mention,
        'account' => NotificationType.account,
        'report' => NotificationType.report,
        'gift' => NotificationType.gift,
        'purchase' => NotificationType.purchase,
        'refund' => NotificationType.refund,
        'withdrawal' => NotificationType.withdrawal,
        _ => NotificationType.like,
      },
      actor: json['actor'] is Map<String, dynamic>
          ? NotificationActor.fromJson(json['actor'] as Map<String, dynamic>)
          : null,
      account: json['account'] is Map<String, dynamic>
          ? AccountNoticeRow.fromJson(json['account'] as Map<String, dynamic>)
          : null,
      report: json['report'] is Map<String, dynamic>
          ? ReportOutcomeRow.fromJson(json['report'] as Map<String, dynamic>)
          : null,
      gift: json['gift'] is Map<String, dynamic>
          ? GiftNote.fromJson(json['gift'] as Map<String, dynamic>)
          : null,
      wallet: json['wallet'] is Map<String, dynamic>
          ? WalletNoticeRow.fromJson(json['wallet'] as Map<String, dynamic>)
          : null,
      withdrawal: json['withdrawal'] is Map<String, dynamic>
          ? WithdrawalNoticeRow.fromJson(
              json['withdrawal'] as Map<String, dynamic>,
            )
          : null,
      postId: json['postId'] as String?,
      commentId: (json['commentId'] as String?)?.trim().isEmpty ?? true
          ? null
          : json['commentId'] as String,
      postSnippet: json['postSnippet'] as String?,
      postImage: (json['postImage'] as String?)?.trim().isEmpty ?? true
          ? null
          : json['postImage'] as String,
      content: json['content'] as String?,
      timestamp: (at ?? DateTime.now()).toLocal(),
      isRead: json['unread'] != true,
    );
  }

  String get displayTimestamp {
    final diff = DateTime.now().difference(timestamp);

    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return DateFormat('MMM d').format(timestamp);
  }

  String get groupKey {
    final diff = DateTime.now().difference(timestamp);

    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return 'This week';
    return 'Older';
  }

  /// Kyron's, not a person's. So are the wallet rows: no one did them but
  /// the reader's own purchase, or a verified refund.
  bool get fromKyron =>
      type == NotificationType.account ||
      type == NotificationType.report ||
      type == NotificationType.purchase ||
      type == NotificationType.refund ||
      type == NotificationType.withdrawal;
}

/// What came of a withdrawal request, for a [NotificationType.withdrawal]
/// row.
class WithdrawalNoticeRow {
  final String withdrawalId;
  final int coins;

  /// PAID, or FAILED.
  final String status;
  final String currency;
  final String fiatAmountMinor;

  const WithdrawalNoticeRow({
    required this.withdrawalId,
    required this.coins,
    required this.status,
    required this.currency,
    required this.fiatAmountMinor,
  });

  factory WithdrawalNoticeRow.fromJson(Map<String, dynamic> json) {
    final withdrawalId = json['withdrawalId'];
    final coins = json['coins'];
    final status = json['status'];
    final currency = json['currency'];
    final fiatAmountMinor = json['fiatAmountMinor'];
    return WithdrawalNoticeRow(
      withdrawalId: withdrawalId is String ? withdrawalId : '',
      coins: coins is int ? coins : 0,
      status: status is String ? status : '',
      currency: currency is String ? currency : '',
      fiatAmountMinor: fiatAmountMinor is String ? fiatAmountMinor : '',
    );
  }

  bool get failed => status == 'FAILED';
}

/// What moved in the reader's wallet, for a purchase or a refund row.
class WalletNoticeRow {
  final int coins;
  final String? productId;
  final String? orderId;

  const WalletNoticeRow({
    required this.coins,
    this.productId,
    this.orderId,
  });

  factory WalletNoticeRow.fromJson(Map<String, dynamic> json) =>
      WalletNoticeRow(
        coins: (json['coins'] as num?)?.toInt() ?? 0,
        productId: json['productId'] as String?,
        orderId: json['orderId'] as String?,
      );
}

/// One page of them.
class NotificationPage {
  final List<NotificationModel> items;
  final String? nextCursor;

  const NotificationPage({required this.items, this.nextCursor});

  factory NotificationPage.fromJson(Map<String, dynamic> json) =>
      NotificationPage(
        items: ((json['items'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(NotificationModel.fromJson)
            .toList(),
        nextCursor: json['nextCursor'] as String?,
      );
}
