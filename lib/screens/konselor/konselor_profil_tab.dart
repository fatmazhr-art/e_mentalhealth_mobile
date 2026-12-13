import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../auth/0003_login.dart';
import 'konselor_kelola_kata_sandi_screen.dart';
import 'konselor_set_pengaktifan_screen.dart';
import 'konselor_ubah_profil_screen.dart';

// Warna
const _primary = Color(0xFF7B1E2B);
const _textDark = Color(0xFF1A1A1A);
const _beige = Color(0xFFF1E3D5);
const _cream = Color(0xFFFCF3EA);
const _badgeBg = Color(0xFFF7D9D6);
const _divider = Color(0xFFBDA9AB);

TextStyle _t(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = _primary,
}) => GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

/// Tab Profil konselor: header gelombang, avatar, kartu nama, dan menu.
class KonselorProfilTab extends StatelessWidget {
  const KonselorProfilTab({super.key});

  // Data contoh. Nanti diganti dari API Laravel.
  static const _nama = 'DR. SARAH V., SP.KJ';
  static const _spesialis = 'Spesialis Kedokteran Jiwa';
  static const _inisial = 'SV';

  void _ubahProfil(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const KonselorUbahProfilScreen(),
      ),
    );
  }

  void _kelolaKataSandi(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const KonselorKelolaKataSandiScreen(),
      ),
    );
  }

  void _openSetPengaktifan(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KonselorSetPengaktifanScreen(
          initialActive: konselorAktifNotifier.value,
        ),
      ),
    );
  }

  Future<void> _keluar(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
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
                  Icons.logout_rounded,
                  color: _primary,
                  size: 26,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Yakin ingin keluar?',
                textAlign: TextAlign.center,
                style: _t(17, weight: FontWeight.w700, color: _primary),
              ),
              const SizedBox(height: 6),
              Text(
                'Kamu akan keluar dari akun konselor. Chat yang belum selesai tetap tersimpan.',
                textAlign: TextAlign.center,
                style: _t(13, color: const Color(0xFF8C7A7B)),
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
                    'Ya, Keluar',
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
                    'Batal',
                    style: _t(14, weight: FontWeight.w600, color: _primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (shouldLogout == true && context.mounted) {
      // TODO: hapus token / sesi login dari penyimpanan.
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // ikon status bar putih di atas maroon
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header gelombang + avatar + kartu nama
          SizedBox(
            height: 264,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 150,
                  child: CustomPaint(painter: _WavePainter()),
                ),
                Positioned(
                  top: 187,
                  left: 0,
                  right: 0,
                  child: Center(child: _buildNameCard()),
                ),
                Positioned(
                  top: 103,
                  left: 0,
                  right: 0,
                  child: Center(child: _buildAvatar()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 42),

          // Menu
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: _primary, width: 1.2),
              ),
              child: Column(
                children: [
                  _MenuRow(
                    label: 'Ubah Profil',
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: _primary,
                      size: 28,
                    ),
                    onTap: () => _ubahProfil(context),
                  ),
                  const _MenuDivider(),
                  _MenuRow(
                    label: 'Kelola Kata Sandi',
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: _primary,
                      size: 28,
                    ),
                    onTap: () => _kelolaKataSandi(context),
                  ),
                  const _MenuDivider(),
                  _MenuRow(
                    label: 'Notifikasi Jam Operasional',
                    trailing: ValueListenableBuilder<bool>(
                      valueListenable: konselorAktifNotifier,
                      builder: (_, aktif, _) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _badgeBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          aktif ? 'Aktif' : 'Tidak aktif',
                          style: _t(12.5, weight: FontWeight.w600),
                        ),
                      ),
                    ),
                    onTap: () => _openSetPengaktifan(context),
                  ),
                  const _MenuDivider(),
                  _MenuRow(
                    label: 'Keluar',
                    trailing: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: _primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    onTap: () => _keluar(context),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 100,
      height: 100,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _beige,
        shape: BoxShape.circle,
        border: Border.all(color: _primary, width: 3),
      ),
      child: Text(_inisial, style: _t(32, weight: FontWeight.w700)),
    );
  }

  Widget _buildNameCard() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 14),
        decoration: BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _primary),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _nama,
              textAlign: TextAlign.center,
              style: _t(15, weight: FontWeight.w700, color: _textDark),
            ),
            const SizedBox(height: 2),
            Text(
              _spesialis,
              textAlign: TextAlign.center,
              style: _t(12, color: _textDark),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Baris menu ───────────────────────────────────────────────────────────────

class _MenuRow extends StatelessWidget {
  final String label;
  final Widget trailing;
  final VoidCallback onTap;

  const _MenuRow({
    required this.label,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
        child: Row(
          children: [
            Expanded(child: Text(label, style: _t(16))),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _MenuDivider extends StatelessWidget {
  const _MenuDivider();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 20),
    child: Divider(height: 1, thickness: 1, color: _divider),
  );
}

// ── Header gelombang (empat lapis warna) ─────────────────────────────────────

class _WavePainter extends CustomPainter {
  const _WavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void layer(Color color, double y0, double c1y, double c2y, double y1) {
      final path = Path()
        ..moveTo(0, 0)
        ..lineTo(0, y0 * h)
        ..cubicTo(w * 0.30, c1y * h, w * 0.62, c2y * h, w, y1 * h)
        ..lineTo(w, 0)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    // Dari lapisan paling belakang (bawah) ke paling depan (atas)
    layer(const Color(0xFFF1E3D5), 0.90, 0.64, 1.00, 0.80);
    layer(const Color(0xFFE3ADA9), 0.76, 0.58, 0.90, 0.66);
    layer(const Color(0xFFBC5A62), 0.54, 0.30, 0.70, 0.34);
    layer(const Color(0xFF7B1E2B), 0.32, 0.16, 0.60, 0.16);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
