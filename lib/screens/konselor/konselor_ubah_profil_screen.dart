import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../widgets/circle_back_button.dart';

// Warna sesuai desain Ubah Profil Konselor
const _primary = Color(0xFF7B1E2B);
const _textDark = Color(0xFF2B1B1D);
const _textMuted = Color(0xFF8C7A7B);
const _beige = Color(0xFFF1E3D5);
const _fieldBg = Color(0xFFF9D7D4);
const _infoBg = Color(0xFFFCE6E4);
const _infoBorder = Color(0xFFEFC4C0);
const _divider = Color(0xFFF2E2DE);

TextStyle _t(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = _textDark,
}) =>
    GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

/// Halaman "Ubah Profil" untuk role Konselor.
class KonselorUbahProfilScreen extends StatefulWidget {
  const KonselorUbahProfilScreen({super.key});

  @override
  State<KonselorUbahProfilScreen> createState() =>
      _KonselorUbahProfilScreenState();
}

class _KonselorUbahProfilScreenState extends State<KonselorUbahProfilScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaController;
  late final TextEditingController _sipController;
  late final TextEditingController _emailController;
  late final TextEditingController _hpController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: 'dr. Sarah V., Sp.KJ');
    _sipController = TextEditingController(text: '446.1/0482/SIP-DS/2021');
    _emailController = TextEditingController(text: 'konselor@curhatin.id');
    _hpController = TextEditingController(text: '0812-3456-7890');
  }

  @override
  void dispose() {
    _namaController.dispose();
    _sipController.dispose();
    _emailController.dispose();
    _hpController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _showSuccessDialog();
  }

  Future<void> _showSuccessDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: _primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 18),
              Text(
                'Perubahan berhasil disimpan',
                textAlign: TextAlign.center,
                style: _t(17, weight: FontWeight.w700, color: _primary),
              ),
              const SizedBox(height: 6),
              Text(
                'Data kamu sudah diperbarui.',
                textAlign: TextAlign.center,
                style: _t(13, color: _textMuted),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    Navigator.of(context).pop(true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'Oke',
                    style: _t(14, weight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCancelDialog() async {
    final shouldDiscard = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Color(0xFFF5ECE4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: _primary,
                  size: 28,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Batalkan perubahan?',
                textAlign: TextAlign.center,
                style: _t(17, weight: FontWeight.w700, color: _primary),
              ),
              const SizedBox(height: 6),
              Text(
                'Perubahan yang belum disimpan akan hilang.',
                textAlign: TextAlign.center,
                style: _t(13, color: _textMuted),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'Ya, Batalkan',
                    style: _t(14, weight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _beige,
                    foregroundColor: _primary,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'Lanjut Mengedit',
                    style: _t(14, weight: FontWeight.w600, color: _primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (shouldDiscard == true && mounted) {
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showCancelDialog();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAvatarSection(),
                        const SizedBox(height: 22),
                        _buildField(
                          label: 'Nama Lengkap',
                          controller: _namaController,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nama lengkap wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        _buildField(
                          label: 'Nomor SIP',
                          controller: _sipController,
                          enabled: false,
                          helperText: 'Tidak dapat diubah',
                          suffixIcon: const Icon(
                            Icons.lock_outline,
                            color: _primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _buildField(
                          label: 'Email',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Email wajib diisi';
                            }
                            if (!v.contains('@')) {
                              return 'Format email tidak valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildField(
                          label: 'Nomor HP',
                          controller: _hpController,
                          keyboardType: TextInputType.phone,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nomor HP wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 18),
                        _buildPrivacyCard(),
                        const SizedBox(height: 24),
                        _buildActionButtons(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _divider, width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      child: Row(
        children: [
          CircleBackButton(onPressed: _showCancelDialog),
          Expanded(
            child: Text(
              'Ubah Profil',
              textAlign: TextAlign.center,
              style: _t(17, weight: FontWeight.w700, color: _textDark),
            ),
          ),
          const SizedBox(width: 32),
        ],
      ),
    );
  }

  Widget _buildAvatarSection() {
    return Center(
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: _beige,
                  shape: BoxShape.circle,
                  border: Border.all(color: _primary, width: 2.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  'SV',
                  style: _t(24, weight: FontWeight.w700, color: _primary),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Fitur ganti foto profil segera hadir'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: _primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Fitur ganti foto profil segera hadir'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              'Ganti Foto Profil',
              style: _t(13, weight: FontWeight.w700, color: _primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    bool enabled = true,
    String? helperText,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: _t(13, weight: FontWeight.w500, color: _textDark),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          validator: validator,
          style: _t(14, color: _textDark),
          decoration: InputDecoration(
            filled: true,
            fillColor: _fieldBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            suffixIcon: suffixIcon,
            border: border,
            enabledBorder: border,
            disabledBorder: border,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _primary, width: 1.4),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.red.shade700, width: 1.2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.red.shade700, width: 1.4),
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 5),
          Text(
            helperText,
            style: _t(11.5, color: _textMuted),
          ),
        ],
      ],
    );
  }

  Widget _buildPrivacyCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _infoBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _infoBorder, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.shield_outlined, color: _primary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Data pribadi kamu terlindungi enkripsi end-to-end. '
              'Curhatin menjamin kerahasiaan identitas dalam setiap sesi konseling.',
              style: _t(12, color: _textDark).copyWith(height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Simpan Perubahan',
              style: _t(14, weight: FontWeight.w700, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _showCancelDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: _beige,
              foregroundColor: _primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Batal',
              style: _t(14, weight: FontWeight.w700, color: _primary),
            ),
          ),
        ),
      ],
    );
  }
}
