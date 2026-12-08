/// The identity of a seller inside a channel — the SDK's v8 seller contract.
///
/// Both halves are mandatory, so a seller-scoped document, a listing and a
/// price can never be written without the seller they belong to: a bare-SKU
/// lookup and a cross-seller merge are not representable in the v8 surface
/// (issue #19; the canonical contract is `dart_web_scraper` DWS-V8-000's
/// `$SellerKey` — this type mirrors it, it is not a second source of truth).
///
/// `channelId` names the channel registry the seller lives in (the legacy
/// `ChannelConfig.id`); `sellerId` names the seller inside that channel (the
/// legacy `ChannelConfig.website`).
final class SellerKey {
  const SellerKey({required this.channelId, required this.sellerId});

  /// The channel registry the seller lives in.
  final String channelId;

  /// The seller inside [channelId].
  final String sellerId;

  /// The wire shape, identical to the canonical contract's `/sellerKey` map.
  Map<String, Object?> toWire() => {
    'channelId': channelId,
    'sellerId': sellerId,
  };

  @override
  bool operator ==(Object other) =>
      other is SellerKey &&
      other.channelId == channelId &&
      other.sellerId == sellerId;

  @override
  int get hashCode => Object.hash(channelId, sellerId);

  @override
  String toString() => 'SellerKey($channelId/$sellerId)';
}
