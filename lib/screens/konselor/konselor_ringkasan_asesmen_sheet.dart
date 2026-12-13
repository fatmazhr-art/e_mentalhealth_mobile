import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/ringkasan_asesmen.dart';

const _primary = Color(0xFF7B1E2B);
const _textDark = Color(0xFF2B1B1D);
const _textMuted = Color(0xFF7A6869);
const _beige = Color(0xFFF1E3D5);
const _cardBg = Color(0xFFFDECEB);
const _cardBorder = Color(0xFFF3C6C3);
const _quoteBg = Color(0xFFFCF2EC);
const _handleColor = Color(0xFFE0D2CC);

TextStyle _t(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = _textDark,
}) =>
    GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

/// Menampilkan bottom sheet "Ringkasan Asesmen" untuk role Konselor.
Future<void> showRingkasanAsesmenSheet(
  BuildContext context,
  RingkasanAsesmen data,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => _KonselorRingkasanAsesmenSheet(data: data),
  );
}

class _KonselorRingkasanAsesmenSheet extends StatelessWidget {
  final RingkasanAsesmen data;

  const _KonselorRingkasanAsesmenSheet({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle kecil di atas
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _handleColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Judul & subjudul
              Text(
                'Ringkasan Asesmen',
                style: _t(18, weight: FontWeight.w700, color: _textDark),
              ),
              const SizedBox(height: 2),
              Text(
                '${data.kodeMahasiswa} · DASS-21 · ${data.tanggalAsesmen}',
                style: _t(12, color: _textMuted),
              ),
              const SizedBox(height: 16),

              // Kartu hasil utama
              _buildResultCard(),
              const SizedBox(height: 18),

              // Kemungkinan Penyebab
              Text(
                'Kemungkinan Penyebab',
                style: _t(13, weight: FontWeight.w700, color: _primary),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: data.daftarPenyebab
                    .map(
                      (penyebab) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: _primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          penyebab,
                          style: _t(
                            12,
                            weight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),

              // Kutipan cerita mahasiswa
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _quoteBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '“${data.kutipanCerita}”',
                  style: _t(12.5, color: _textDark).copyWith(height: 1.45),
                ),
              ),
              const SizedBox(height: 14),

              // Catatan
              Text(
                'Hasil skrining awal, bukan diagnosis. Identitas mahasiswa tetap anonim.',
                style: _t(11.5, color: _textMuted).copyWith(height: 1.4),
              ),
              const SizedBox(height: 18),

              // Tombol Tutup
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
                    'Tutup',
                    style: _t(14, weight: FontWeight.w700, color: _primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final filledCount = data.jumlahSegmen;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder, width: 1),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '${data.skor}',
                style: _t(34, weight: FontWeight.w800, color: _primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.aspek,
                      style: _t(15, weight: FontWeight.w700, color: _textDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tingkat ${data.tingkat}\n· skor 0–${data.skorMaks}',
                      style: _t(12, weight: FontWeight.w600, color: _primary)
                          .copyWith(height: 1.3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Perlu Perhatian',
                  style: _t(11.5, weight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(5, (index) {
              final isFilled = index < filledCount;
              return Expanded(
                child: Container(
                  height: 6,
                  margin: EdgeInsets.only(right: index < 4 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: isFilled
                        ? _primary
                        : _primary.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
