// lib/models/gift.dart
import 'feed_post.dart';

/// The gift types from least to most valuable, as the catalogue prices them.
///
/// Only for ordering the stack on a post's heart when this reader adds to it,
/// before the server has said; the server's order wins on the next read.
const giftRank = [
  'spark',
  'rose',
  'fire',
  'star',
  'gem',
  'cake',
  'crown',
  'rocket',
];

/// [types] with [type] added, most valuable first, three at most.
List<String> withGift(List<String> types, String type) {
  int rank(String t) => giftRank.indexOf(t);
  final all = {...types, type}.toList()
    ..sort((a, b) => rank(b).compareTo(rank(a)));
  return all.take(3).toList();
}

/// One gift a reader can send, as GET /gifts lists it.
///
/// The catalogue is the server's: names and prices come from there, so a
/// price change never needs an app release, and the app never shows a price
/// the server would not charge.
class GiftType {
  final String type;
  final String name;
  final String emoji;
  final int coins;

  const GiftType({
    required this.type,
    required this.name,
    required this.emoji,
    required this.coins,
  });

  factory GiftType.fromJson(Map<String, dynamic> json) => GiftType(
        type: json['type'] as String? ?? '',
        name: json['name'] as String? ?? 'Gift',
        emoji: json['emoji'] as String? ?? '🎁',
        coins: (json['coins'] as num?)?.toInt() ?? 0,
      );

  static List<GiftType> listFrom(Object? json) => json is List
      ? json
          .whereType<Map<String, dynamic>>()
          .map(GiftType.fromJson)
          .where((gift) => gift.type.isNotEmpty)
          .toList()
      : const [];
}

class WalletRecoveryNotice {
  final String id;
  final bool correction;
  final String? orderReference;
  final int coins;
  final int? verifiedRefundCoins;
  final DateTime? occurredAt;

  const WalletRecoveryNotice({
    required this.id,
    required this.correction,
    required this.coins,
    this.orderReference,
    this.verifiedRefundCoins,
    this.occurredAt,
  });

  factory WalletRecoveryNotice.fromJson(Map<String, dynamic> json) =>
      WalletRecoveryNotice(
        id: json['id'] as String,
        correction: json['kind'] == 'CORRECTION',
        orderReference: json['orderReference'] as String?,
        coins: json['coins'] as int,
        verifiedRefundCoins: json['verifiedRefundCoins'] as int?,
        occurredAt: DateTime.tryParse(json['occurredAt'] as String? ?? ''),
      );
}

/// One row of the wallet's transaction history: a coin entry, or a wallet
/// adjustment (a verified refund's claw-back, or its correction) folded in as
/// a row of its own.
class WalletTransaction {
  final String id;
  final String kind;

  /// Signed: grants and restorations positive, spends and recoveries
  /// negative.
  final int amount;
  final DateTime time;

  /// The gift that spent or earned these coins, when there was one.
  final String? giftId;

  /// The Google Play order, on a coin purchase or on the adjustment that
  /// clawed one back.
  final String? orderId;
  final String? productId;

  /// The purchase record's state, on a purchase row: VERIFIED, CONSUMED,
  /// VOIDED or REFUNDED.
  final String? purchaseStatus;

  /// The reader-facing refund policy, on a purchase row: false once any of
  /// the account's coins have been used after the purchase, or once the
  /// order was refunded or recovered. Null on every other row.
  final bool? refundable;

  /// The local purchase record, on a purchase row.
  final String? purchaseId;

  /// The number of coin packages bought, on a purchase row.
  final int? quantity;

  /// The three-letter currency the buyer paid in, on a purchase row.
  final String? currency;

  /// What the buyer paid, including tax, in 10^-9 currency units, on a
  /// purchase row. A string because it crosses JSON as a BigInt.
  final String? totalNanos;

  /// When Google recorded the purchase, on a purchase row.
  final DateTime? purchaseTime;

  /// The wallet adjustment's own reference, on an adjustment row.
  final String? adjustmentId;

  /// What Google verified as refunded, on a recovery row.
  final int? verifiedRefundCoins;

  const WalletTransaction({
    required this.id,
    required this.kind,
    required this.amount,
    required this.time,
    this.giftId,
    this.orderId,
    this.productId,
    this.purchaseId,
    this.quantity,
    this.currency,
    this.totalNanos,
    this.purchaseTime,
    this.purchaseStatus,
    this.refundable,
    this.adjustmentId,
    this.verifiedRefundCoins,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) =>
      WalletTransaction(
        id: json['id'] as String,
        kind: json['kind'] as String,
        amount: (json['amount'] as num).toInt(),
        time: DateTime.parse(json['createdAt'] as String).toLocal(),
        giftId: json['giftId'] as String?,
        orderId: json['orderId'] as String?,
        productId: json['productId'] as String?,
        purchaseId: json['purchaseId'] as String?,
        quantity: (json['quantity'] as num?)?.toInt(),
        currency: json['currency'] as String?,
        totalNanos: json['totalNanos'] as String?,
        purchaseTime: json['purchaseTime'] == null
            ? null
            : DateTime.parse(json['purchaseTime'] as String).toLocal(),
        purchaseStatus: json['purchaseStatus'] as String?,
        refundable: json['refundable'] as bool?,
        adjustmentId: json['adjustmentId'] as String?,
        verifiedRefundCoins: (json['verifiedRefundCoins'] as num?)?.toInt(),
      );
}

/// What the reader has to send gifts with, and what their posts were given.
///
/// Coins are not automatically replenished. New coins are issued through
/// Kyron's post-reward programmes; promotional credits are not cashable.
class GiftWallet {
  /// What can be spent.
  final int coins;

  /// All gift proceeds received. Never spendable.
  final int earned;

  /// Proceeds eligible for withdrawal, from purchased or approved reward coins.
  final int withdrawableEarned;
  final int? availableEarned;

  /// Source breakdown; purchased-coin proceeds are withdrawable.
  final int purchaseFundedEarned;

  /// Source breakdown; approved reward-funded proceeds are also withdrawable.
  final int rewardFundedEarned;

  /// Historical proceeds from the retired weekly complimentary credits.
  /// These legacy proceeds are not withdrawable.
  final int promotionalEarned;

  /// Unspent promotional reward credits, also spendable on gifts.
  final int promotional;

  /// Unspent balance from the retired weekly complimentary grants.
  final int legacyComplimentary;

  /// Unspent purchased coins, distinct from promotional credits.
  final int purchased;

  final List<WalletRecoveryNotice> recoveryNotices;

  const GiftWallet({
    required this.coins,
    required this.earned,
    this.withdrawableEarned = 0,
    this.availableEarned,
    this.purchaseFundedEarned = 0,
    this.rewardFundedEarned = 0,
    this.promotionalEarned = 0,
    this.legacyComplimentary = 0,
    this.promotional = 0,
    this.purchased = 0,
    this.recoveryNotices = const [],
  });

  factory GiftWallet.fromJson(Map<String, dynamic> json) => GiftWallet(
        coins: (json['coins'] as num?)?.toInt() ?? 0,
        earned: (json['earned'] as num?)?.toInt() ?? 0,
        withdrawableEarned: (json['withdrawableEarned'] as num?)?.toInt() ?? 0,
        availableEarned:
            (json['earningAvailability']?['availableCoins'] as num?)?.toInt(),
        purchaseFundedEarned:
            (json['purchaseFundedEarned'] as num?)?.toInt() ?? 0,
        rewardFundedEarned: (json['rewardFundedEarned'] as num?)?.toInt() ?? 0,
        promotionalEarned: (json['promotionalEarned'] as num?)?.toInt() ?? 0,
        legacyComplimentary:
            (json['legacyComplimentary'] as num?)?.toInt() ?? 0,
        promotional: (json['promotional'] as num?)?.toInt() ?? 0,
        purchased: (json['purchased'] as num?)?.toInt() ?? 0,
        recoveryNotices: (json['recoveryNotices'] as List<Object?>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .where(
              (notice) =>
                  notice['kind'] == 'RECOVERY' ||
                  notice['kind'] == 'CORRECTION',
            )
            .map(WalletRecoveryNotice.fromJson)
            .toList(growable: false),
      );
}

/// Everything the gift sheet needs, in the one call that opens it.
class GiftSheetData {
  final List<GiftType> catalogue;
  final GiftWallet wallet;

  const GiftSheetData({required this.catalogue, required this.wallet});

  factory GiftSheetData.fromJson(Map<String, dynamic> json) => GiftSheetData(
        catalogue: GiftType.listFrom(json['catalogue']),
        wallet: GiftWallet.fromJson(
          (json['wallet'] as Map<String, dynamic>?) ?? const {},
        ),
      );
}

/// What sending one answers with.
class SentGift {
  final String giftId;

  /// Which gift it was, by catalogue type.
  final String type;
  final GiftWallet wallet;

  /// The post's gift count after this one.
  final int gifts;

  const SentGift({
    required this.giftId,
    this.type = '',
    required this.wallet,
    required this.gifts,
  });

  factory SentGift.fromJson(Map<String, dynamic> json) => SentGift(
        giftId: (json['gift'] as Map<String, dynamic>?)?['id'] as String? ?? '',
        type: (json['gift'] as Map<String, dynamic>?)?['type'] as String? ?? '',
        wallet: GiftWallet.fromJson(
          (json['wallet'] as Map<String, dynamic>?) ?? const {},
        ),
        gifts: (json['gifts'] as num?)?.toInt() ?? 0,
      );
}

/// Which gift a notification row is about.
class GiftNote {
  final String type;
  final String name;
  final String emoji;
  final int coins;

  /// Sent to the reader's reply rather than their post: the row then says
  /// "to your comment", and quotes it.
  final bool onComment;

  const GiftNote({
    required this.type,
    required this.name,
    required this.emoji,
    required this.coins,
    this.onComment = false,
  });

  factory GiftNote.fromJson(Map<String, dynamic> json) => GiftNote(
        type: json['type'] as String? ?? '',
        name: json['name'] as String? ?? 'Gift',
        emoji: json['emoji'] as String? ?? '🎁',
        coins: (json['coins'] as num?)?.toInt() ?? 0,
        onComment: json['onComment'] == true,
      );
}

/// Who gave a post gifts, and what -- the list the gift pill opens.
class PostGifts {
  /// Every gift the post was given, from anyone.
  final int total;

  /// The people, the biggest giver first.
  final List<GiftGiver> givers;

  const PostGifts({required this.total, required this.givers});

  factory PostGifts.fromJson(Map<String, dynamic> json) => PostGifts(
        total: (json['total'] as num?)?.toInt() ?? 0,
        givers: [
          for (final row in json['senders'] as List? ?? const [])
            if (row is Map<String, dynamic>) GiftGiver.fromJson(row),
        ],
      );
}

/// One person who gave a post gifts, and every gift they gave it.
class GiftGiver {
  final FeedAuthor user;

  /// What they spent on it in all.
  final int coins;

  /// Each kind and how many, most valuable first.
  final List<({String type, String name, int count})> gifts;

  const GiftGiver({
    required this.user,
    required this.coins,
    required this.gifts,
  });

  /// How many gifts in all, of every kind.
  int get count => gifts.fold(0, (sum, g) => sum + g.count);

  factory GiftGiver.fromJson(Map<String, dynamic> json) => GiftGiver(
        user: FeedAuthor.fromJson(
          json['user'] as Map<String, dynamic>? ?? const {},
        ),
        coins: (json['coins'] as num?)?.toInt() ?? 0,
        gifts: [
          for (final g in json['gifts'] as List? ?? const [])
            if (g is Map<String, dynamic> && g['type'] is String)
              (
                type: g['type'] as String,
                name: g['name'] as String? ?? 'Gift',
                count: (g['count'] as num?)?.toInt() ?? 1,
              ),
        ],
      );
}
