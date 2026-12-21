class Customer {
  Customer(this.id, String name, String phone)
      : _name = normalizeName(name),
        _phone = normalizePhone(phone);

  final String id;
  String _name;
  String _phone;

  String get name => _name;
  String get phone => _phone;

  /// Changes the details (the owner edits a customer). Everything is checked
  /// first, so nothing changes if one value is not valid.
  void update({String? name, String? phone}) {
    final newName = name == null ? _name : normalizeName(name);
    final newPhone = phone == null ? _phone : normalizePhone(phone);
    _name = newName;
    _phone = newPhone;
  }

  /// "  Sokha   Chan " -> "Sokha Chan"
  static String normalizeName(String raw) {
    final name = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) throw ArgumentError('Name is required');
    if (name.length > 60) throw ArgumentError('Name is too long (maximum 60 characters)');
    return name;
  }

  /// "012 345 678" -> "012345678". Accepts 0xxxxxxxx (9-10 digits) or +855xxxxxxxx.
  static String normalizePhone(String raw) {
    final phone = raw.replaceAll(RegExp(r'[\s-]'), '');
    if (phone.isEmpty) throw ArgumentError('Phone number is required');
    if (!RegExp(r'^(0\d{8,9}|\+855\d{8,9})$').hasMatch(phone)) {
      throw ArgumentError('Phone number is not valid (example: 012345678)');
    }
    return phone;
  }
}
