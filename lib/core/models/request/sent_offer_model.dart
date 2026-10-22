import 'package:car_health/core/models/request/shop_request_model.dart';

/// Дэлгүүрээс илгээсэн үнийн санал.
class SentOffer {
  final ShopRequest request;
  final int price;
  final String status;
  const SentOffer(this.request, this.price, {this.status = 'sent'});

  factory SentOffer.from(ShopRequest r) =>
      SentOffer(r, r.offerPrice ?? 0, status: r.offerStatus ?? 'sent');

  String get statusLabel => switch (status) {
    'accepted' => 'Сонгогдсон',
    'rejected' => 'Татгалзсан',
    'withdrawn' => 'Цуцалсан',
    _ => 'Хариу хүлээж байна',
  };
}
