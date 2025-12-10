import 'package:intl/intl.dart';

class Validators {
  // Ecuador phone validation:
  // Accepts local mobile format: 09XXXXXXXX (9 + 8 digits = 10 total),
  // or international: +5939XXXXXXX or 5939XXXXXXX
  static bool isValidEcuadorPhone(String phone) {
    final p = phone.trim();
    final local = RegExp(r'^09\d{8}$');
    final intlPlus = RegExp(r'^\+5939\d{7}$');
    final intlNoPlus = RegExp(r'^5939\d{7}$');
    return local.hasMatch(p) || intlPlus.hasMatch(p) || intlNoPlus.hasMatch(p);
  }

  // Validate that a DateTime is in the future (compared to now)
  static bool isFutureDate(DateTime dateTime) {
    return dateTime.toUtc().isAfter(DateTime.now().toUtc());
  }

  // Format DateTime for UI: dd/MM/yyyy HH:mm (locale es_EC)
  static String formatDateTimeForUI(DateTime dt) {
    final df = DateFormat('dd/MM/yyyy HH:mm', 'es_EC');
    return df.format(dt.toLocal());
  }
}
