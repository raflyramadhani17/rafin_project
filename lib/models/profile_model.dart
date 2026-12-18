/// Data profil pemilik aplikasi. Disimpan di perangkat bersama data keuangan.
class ProfileModel {
  final String name;
  final String email;
  final String phone;

  /// Indeks warna avatar (lihat `avatarColors` di profile_avatar.dart).
  final int avatarColor;

  /// Tanggal pertama kali profil dibuat.
  final DateTime joinedAt;

  const ProfileModel({
    required this.name,
    this.email = '',
    this.phone = '',
    this.avatarColor = 0,
    required this.joinedAt,
  });

  /// "Rafly Ramadhani" -> "RR", "Rafly" -> "R".
  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts[1][0]).toUpperCase();
  }

  /// Nama depan untuk sapaan di Beranda.
  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.first.isEmpty ? 'Pengguna' : parts.first;
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'avatarColor': avatarColor,
        'joinedAt': joinedAt.toIso8601String(),
      };

  factory ProfileModel.fromMap(Map<String, dynamic> map) => ProfileModel(
        name: map['name'] as String? ?? 'Pengguna',
        email: map['email'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        avatarColor: map['avatarColor'] as int? ?? 0,
        joinedAt: DateTime.tryParse(map['joinedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
