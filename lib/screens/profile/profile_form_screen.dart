import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../models/profile_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/profile_avatar.dart';

/// Form ubah profil: nama, email, nomor HP, dan warna avatar.
class ProfileFormScreen extends StatefulWidget {
  const ProfileFormScreen({super.key});

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  late int _color;
  late ProfileModel _original;

  @override
  void initState() {
    super.initState();
    _original = FinanceScope.read(context).profile;
    _name.text = _original.name;
    _email.text = _original.email;
    _phone.text = _original.phone;
    _color = _original.avatarColor;
    _name.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    final store = FinanceScope.read(context);
    final ok = runAction(context, () {
      store.saveProfile(
        name: _name.text,
        email: _email.text,
        phone: _phone.text,
        avatarColor: _color,
      );
    });
    if (!ok) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Profil diperbarui.')));
  }

  @override
  Widget build(BuildContext context) {
    // Pratinjau avatar mengikuti nama yang sedang diketik.
    final preview = ProfileModel(
      name: _name.text,
      joinedAt: _original.joinedAt,
      avatarColor: _color,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(child: ProfileAvatar(profile: preview, radius: 42)),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            children: [
              for (var i = 0; i < avatarColors.length; i++)
                GestureDetector(
                  onTap: () => setState(() => _color = i),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: avatarColors[i].$1,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i == _color
                            ? AppColors.emeraldDark
                            : AppColors.border,
                        width: i == _color ? 2.5 : 1,
                      ),
                    ),
                    child: i == _color
                        ? Icon(Icons.check_rounded,
                            size: 18, color: avatarColors[i].$2)
                        : null,
                  ),
                ),
            ],
          ),
          const FieldLabel('Nama'),
          TextField(
            controller: _name,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Nama lengkap'),
          ),
          const FieldLabel('Email (opsional)'),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'nama@email.com'),
          ),
          const FieldLabel('Nomor HP (opsional)'),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(hintText: '08xxxxxxxxxx'),
          ),
          const SizedBox(height: 8),
          const Text(
            'Nama ditampilkan di Beranda dan tercetak di struk PDF.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _save,
            child: const Text('Simpan Profil'),
          ),
        ],
      ),
    );
  }
}
