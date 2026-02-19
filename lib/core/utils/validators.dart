class Validators {
  static bool isValidPhone(String value) {
    final normalized = normalizePhone(value);
    if (normalized.isEmpty) return false;
    final reg = RegExp(r'^[0-9]{7,15}$');
    return reg.hasMatch(normalized);
  }

  static bool isValidPin(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    final reg = RegExp(r'^[0-9]{3,8}$');
    return reg.hasMatch(trimmed);
  }

  static String normalizePhone(String value) {
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    return digitsOnly;
  }
}
