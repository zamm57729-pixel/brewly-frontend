class User {
  final int id;
  final String nama;
  final String email;
  final String role;
  final bool isActive;
  final DateTime? createdAt;

  const User({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
    this.isActive = true,
    this.createdAt,
  });

  bool get isAdmin => role == 'admin';
  bool get isKasir => role == 'kasir';
  bool get isUser => role == 'user';

  /// "admin" -> "Admin", "kasir" -> "Kasir", "user" -> "Pelanggan"
  String get roleLabel {
    switch (role) {
      case 'admin':
        return 'Admin';
      case 'kasir':
        return 'Kasir';
      case 'user':
        return 'Pelanggan';
      default:
        return role;
    }
  }

  factory User.fromJson(Map<String, dynamic> json) {
    final aktif = json['is_active'];
    final createdAt = json['created_at'];

    return User(
      id: json['id_user'],
      nama: json['nama'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      isActive: aktif == null
          ? true
          : ('$aktif' == '1' || aktif == true),
      createdAt: createdAt == null
          ? null
          : DateTime.tryParse('$createdAt'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_user': id,
      'nama': nama,
      'email': email,
      'role': role,
      'is_active': isActive ? 1 : 0,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}
