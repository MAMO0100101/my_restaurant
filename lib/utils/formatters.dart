import 'package:intl/intl.dart';

String formatPrice(int price) {
  return NumberFormat('#,###', 'en_US').format(price);
}

String generateId(String prefix) {
  return '$prefix-${DateTime.now().millisecondsSinceEpoch}-${DateTime.now().microsecond}';
}
