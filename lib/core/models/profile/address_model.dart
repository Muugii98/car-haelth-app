import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/utils/json.dart';

/// Хэрэглэгчийн хүргэлтийн хаяг (газрын зургийн байршилтай).
class Address with IdEquality {
  @override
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
    toInt(j['id']),
    '${j['title'] ?? ''}',
    '${j['detail'] ?? ''}',
    toBool(j['is_default']),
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
