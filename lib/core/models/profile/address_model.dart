/// Хэрэглэгчийн хүргэлтийн хаяг (газрын зургийн байршилтай).
class Address {
  final int id;
  final String title, detail;
  final double? lat, lng;
  final bool isDefault;
  const Address(
    this.id,
    this.title,
    this.detail,
    this.isDefault, {
    this.lat,
    this.lng,
  });

  factory Address.fromJson(Map j) => Address(
    j['id'] as int,
    '${j['title'] ?? ''}',
    '${j['detail'] ?? ''}',
    j['is_default'] == true || j['is_default'] == 1,
    lat: double.tryParse('${j['lat'] ?? ''}'),
    lng: double.tryParse('${j['lng'] ?? ''}'),
  );
}

/// Газрын зургаас сонгосон байршил ба түүний хаяг.
class AddressPick {
  final double lat, lng;
  final String address;
  const AddressPick(this.lat, this.lng, this.address);
}
