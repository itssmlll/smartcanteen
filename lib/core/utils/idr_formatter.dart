import 'package:intl/intl.dart';

class IdrFormatter {
  const IdrFormatter._();

  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String format(int amount) => _currency.format(amount);
}
