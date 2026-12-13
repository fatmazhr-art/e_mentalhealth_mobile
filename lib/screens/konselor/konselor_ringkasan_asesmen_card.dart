import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/ringkasan_asesmen.dart';

const _primary = Color(0xFF7B1E2B);
const _textDark = Color(0xFF2B1B1D);
const _cardBg = Color(0xFFFDECEB);
const _cardBorder = Color(0xFFF3C6C3);

TextStyle _t(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = _textDark,
}) =>
    GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

/// Kartu ringkas "Ringkasan Asesmen" di ruang chat konselor.
class RingkasanAsesmenCard extends StatelessWidget {
  final RingkasanAsesmen data;
  final VoidCallback onTap;

  const RingkasanAsesmenCard({
    super.key,
    required this.data,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: Material(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _cardBorder, width: 1),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.assignment_outlined,
                  color: _primary,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Ringkasan Asesmen',
                        style: _t(13, weight: FontWeight.w700, color: _textDark),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${data.aspek} · ${data.tingkat}',
                          style: _t(
                            11,
                            weight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: _primary,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
