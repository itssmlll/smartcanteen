enum UserRole {
  customer('customer', 'Mahasiswa / Pelanggan'),
  vendor('vendor', 'Mitra Kantin'),
  administrator('administrator', 'Administrator');

  const UserRole(this.value, this.labelId);
  final String value;
  final String labelId;

  static UserRole fromString(String? raw) {
    return UserRole.values.firstWhere(
      (r) => r.value == raw,
      orElse: () => UserRole.customer,
    );
  }
}
