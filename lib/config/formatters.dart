import 'package:intl/intl.dart';

final NumberFormat _currencyFormat =
    NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0);

String formatCurrency(num value) => _currencyFormat.format(value);

final NumberFormat _thousandsFormat = NumberFormat.decimalPattern('vi_VN');

/// Định dạng số với dấu chấm phân cách hàng nghìn (vd: 100000 -> "100.000"),
/// không kèm ký hiệu tiền tệ - dùng khi cần tự ghép hậu tố (đ, %, ...).
String formatThousands(num value) => _thousandsFormat.format(value);

final DateFormat _dateFormat = DateFormat('dd/MM/yyyy HH:mm');

String formatDate(DateTime? date) {
  if (date == null) return '--';
  return _dateFormat.format(date.toLocal());
}
