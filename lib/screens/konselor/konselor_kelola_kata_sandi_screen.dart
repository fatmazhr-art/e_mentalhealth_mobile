import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../widgets/circle_back_button.dart';
import '../auth/0003_login.dart';

// Warna sesuai desain Kelola Kata Sandi Konselor
const _primary = Color(0xFF7B1E2B);
const _textDark = Color(0xFF2B1B1D);
const _textMuted = Color(0xFF8C7A7B);
const _beige = Color(0xFFF1E3D5);
const _fieldBg = Color(0xFFF9D7D4);
const _hintColor = Color(0xFFA88E8D);
const _divider = Color(0xFFF2E2DE);

TextStyle _t(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = _textDark,
}) =>
    GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

/// Halaman "Kelola Kata Sandi" untuk role Konselor.
class KonselorKelolaKataSandiScreen extends StatefulWidget {
  const KonselorKelolaKataSandiScreen({super.key});

  @override
  State<KonselorKelolaKataSandiScreen> createState() =>
      _KonselorKelolaKataSandiScreenState();
}

class _KonselorKelolaKataSandiScreenState
    extends State<KonselorKelolaKataSandiScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _oldPwController;
  late final TextEditingController _newPwController;
  late final TextEditingController _confirmPwController;

  bool _obscureOld = true;
  bool _obscureNew = false;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _oldPwController = TextEditingController(text: 'Curhatin@2024');
    _newPwController = TextEditingController(text: 'Redeye\$1');
    _confirmPwController = TextEditingController();

    _oldPwController.addListener(_onPasswordChanged);
    _newPwController.addListener(_onPasswordChanged);
  }

  void _onPasswordChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _oldPwController.removeListener(_onPasswordChanged);
    _newPwController.removeListener(_onPasswordChanged);
    _oldPwController.dispose();
    _newPwController.dispose();
    _confirmPwController.dispose();
    super.dispose();
  }

  bool get _hasMinLength => _newPwController.text.length >= 8;

  bool get _hasUpperNumberSpecial {
    final text = _newPwController.text;
    final hasUpper = RegExp(r'[A-Z]').hasMatch(text);
    final hasDigit = RegExp(r'[0-9]').hasMatch(text);
    final hasSpecial = RegExp(r'[^A-Za-z0-9\s]').hasMatch(text);
    return hasUpper && hasDigit && hasSpecial;
  }

  bool get _isDifferentFromOld =>
      _newPwController.text.isNotEmpty &&
      _newPwController.text != _oldPwController.text;

  int get _strengthCount {
    int count = 0;
    if (_hasMinLength) count++;
    if (_hasUpperNumberSpecial) count++;
    if (_isDifferentFromOld) count++;
    return count;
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
                'Kata sandi berhasil diubah',
                textAlign: TextAlign.center,
                style: _t(17, weight: FontWeight.w700, color: _primary),
              ),
              const SizedBox(height: 6),
              Text(
                'Silakan masuk kembali dengan kata sandi barumu.',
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
                    Navigator.of(context, rootNavigator: true)
                        .pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'Masuk',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          'Gunakan password yang kuat supaya akunmu\ntetap aman.',
                          textAlign: TextAlign.center,
                          style: _t(13, color: _textDark).copyWith(height: 1.4),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _buildPasswordField(
                        label: 'Password lama',
                        controller: _oldPwController,
                        obscureText: _obscureOld,
                        onToggleObscure: () =>
                            setState(() => _obscureOld = !_obscureOld),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Password lama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      _buildPasswordField(
                        label: 'Password baru',
                        controller: _newPwController,
                        obscureText: _obscureNew,
                        onToggleObscure: () =>
                            setState(() => _obscureNew = !_obscureNew),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Password baru wajib diisi';
                          }
                          if (!_hasMinLength ||
                              !_hasUpperNumberSpecial ||
                              !_isDifferentFromOld) {
                            return 'Password baru belum memenuhi semua syarat';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildStrengthBars(),
                      const SizedBox(height: 12),
                      Text(
                        'Indikator kekuatan:',
                        style: _t(12.5, color: _primary),
                      ),
                      const SizedBox(height: 8),
                      _buildRuleItem('Minimal 8 karakter', _hasMinLength),
                      const SizedBox(height: 6),
                      _buildRuleItem(
                        'Ada huruf besar, angka, karakter spesial',
                        _hasUpperNumberSpecial,
                      ),
                      const SizedBox(height: 6),
                      _buildRuleItem(
                        'Berbeda dari Password lama',
                        _isDifferentFromOld,
                      ),
                      const SizedBox(height: 18),
                      _buildPasswordField(
                        label: 'Konfirmasi password baru',
                        hint: 'Ulangi password baru',
                        controller: _confirmPwController,
                        obscureText: _obscureConfirm,
                        onToggleObscure: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Konfirmasi password baru wajib diisi';
                          }
                          if (v != _newPwController.text) {
                            return 'Konfirmasi password tidak sama dengan password baru';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 36),
                      _buildActionButtons(),
                    ],
                  ),
                ),
              ),
            ),
          ],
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
          CircleBackButton(onPressed: () => Navigator.of(context).pop()),
          Expanded(
            child: Text(
              'Kelola Kata Sandi',
              textAlign: TextAlign.center,
              style: _t(17, weight: FontWeight.w700, color: _textDark),
            ),
          ),
          const SizedBox(width: 32),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggleObscure,
    String? hint,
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
          obscureText: obscureText,
          validator: validator,
          style: _t(14, color: _textDark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: _t(13.5, color: _hintColor),
            filled: true,
            fillColor: _fieldBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            suffixIcon: IconButton(
              onPressed: onToggleObscure,
              icon: Icon(
                obscureText
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: _primary,
                size: 21,
              ),
            ),
            border: border,
            enabledBorder: border,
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
      ],
    );
  }

  Widget _buildStrengthBars() {
    final strength = _strengthCount;
    return Row(
      children: List.generate(3, (index) {
        final filled = index < strength;
        return Expanded(
          child: Container(
            height: 5,
            margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
            decoration: BoxDecoration(
              color: filled ? _primary : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _primary, width: 1),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildRuleItem(String text, bool met) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: met ? _primary : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: _primary, width: 1.4),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: _t(12, color: _textDark),
          ),
        ),
      ],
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
              'Simpan Password',
              style: _t(14, weight: FontWeight.w700, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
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
