import 'package:intl/intl.dart';

final formatter = new NumberFormat("#,###");

final formatterInt = new NumberFormat("#,###");

String number(int value) {
  return formatter.format(value);
}
