import 'user.dart';

/// Hasil login dari backend: data user + token JWT.
class AuthResult {
  final User user;
  final String token;

  const AuthResult({required this.user, required this.token});

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    return AuthResult(
      user: User.fromJson(Map<String, dynamic>.from(json['user'])),
      token: '${json['token']}',
    );
  }
}

/// Hasil register. Akun kasir belum aktif sehingga token bernilai null.
class RegisterResult {
  final User user;
  final String? token;
  final bool menungguPersetujuan;

  const RegisterResult({
    required this.user,
    this.token,
    this.menungguPersetujuan = false,
  });

  factory RegisterResult.fromJson(Map<String, dynamic> json) {
    final token = json['token'];
    final status = '${json['status'] ?? ''}';

    return RegisterResult(
      user: User.fromJson(Map<String, dynamic>.from(json['user'])),
      token: (token == null || '$token'.isEmpty) ? null : '$token',
      menungguPersetujuan:
          status == 'menunggu_persetujuan' || token == null || '$token'.isEmpty,
    );
  }
}
