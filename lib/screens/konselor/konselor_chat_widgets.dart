import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Warna (perkiraan dari gambar, cocokkan hex-nya dengan Figma).
const _primary = Color(0xFF7B1E2B);
const _bubbleMe = Color(0xFF80001E);
const _textDark = Color(0xFF2B2B2B);
const _textMuted = Color(0xFF7A5A5F);
const _beige = Color(0xFFF1E3D5);
const _lineBorder = Color(0xFFF0C9C9);
const _bubbleBorder = Color(0xFFE6DCD8);
const _yellow = Color(0xFFEFF55E);

TextStyle _t(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = _textDark,
}) => GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

/// Satu pesan dalam percakapan.
class KonselorChatMessage {
  final String text;
  final bool fromKonselor;

  const KonselorChatMessage(this.text, {this.fromKonselor = false});
}

/// Status sesi chat (batas waktu 20 menit).
enum KonselorSessionState { berjalan, hampirHabis, habis }

/// Warna pill timer dan progress bar untuk tiap status sesi.
({Color bg, Color fg, Color bar}) konselorSessionColors(
  KonselorSessionState s,
) {
  switch (s) {
    case KonselorSessionState.berjalan:
      return (bg: _beige, fg: _primary, bar: _primary);
    case KonselorSessionState.hampirHabis:
      return (
        bg: const Color(0xFFFBE3B8),
        fg: const Color(0xFF633806),
        bar: const Color(0xFFC77A12),
      );
    case KonselorSessionState.habis:
      return (
        bg: const Color(0xFFE6DCD9),
        fg: const Color(0xFF6B5A58),
        bar: const Color(0xFFB9A8A5),
      );
  }
}

/// Header: tombol kembali + judul + garis pink di bawah.
///
/// Tanpa [trailing] judul berada di tengah. Dengan [trailing] (mis. pill
/// timer) judul rata kiri dan [trailing] di kanan. [progress] (0..1)
/// menampilkan progress bar tipis di bawah header.
class KonselorChatHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final double? progress;
  final Color progressColor;

  const KonselorChatHeader({
    super.key,
    required this.title,
    this.trailing,
    this.progress,
    this.progressColor = _primary,
  });

  @override
  Widget build(BuildContext context) {
    final back = IconButton(
      onPressed: () => Navigator.pop(context),
      iconSize: 40,
      color: _primary,
      icon: const Icon(Icons.arrow_circle_left_outlined),
    );

    final Widget top = trailing == null
        ? SizedBox(
            height: 72,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 64),
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _t(18, weight: FontWeight.w700, color: Colors.black),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: back,
                  ),
                ),
              ],
            ),
          )
        : SizedBox(
            height: 72,
            child: Padding(
              padding: const EdgeInsets.only(left: 14, right: 16),
              child: Row(
                children: [
                  back,
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _t(
                        16,
                        weight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  trailing!,
                ],
              ),
            ),
          );

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _lineBorder)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          top,
          if (progress != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: progress!.clamp(0.0, 1.0).toDouble(),
                  minHeight: 4,
                  backgroundColor: _beige,
                  valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Pill timer sisa waktu sesi (mm:ss) di header.
class KonselorTimerPill extends StatelessWidget {
  final Duration remaining;
  final KonselorSessionState state;

  const KonselorTimerPill({
    super.key,
    required this.remaining,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final c = konselorSessionColors(state);
    final m = remaining.inMinutes.toString().padLeft(2, '0');
    final s = (remaining.inSeconds % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.access_time_rounded, size: 14, color: c.fg),
          const SizedBox(width: 4),
          Text(
            '$m:$s',
            style: _t(12, weight: FontWeight.w600, color: c.fg),
          ),
        ],
      ),
    );
  }
}

/// Banner peringatan di bawah header: 5 menit terakhir dan waktu habis.
class KonselorSessionBanner extends StatelessWidget {
  final KonselorSessionState state;

  const KonselorSessionBanner({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    if (state == KonselorSessionState.berjalan) return const SizedBox.shrink();

    final habis = state == KonselorSessionState.habis;
    final fg = habis ? const Color(0xFF4A3A38) : const Color(0xFF633806);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: habis ? const Color(0xFFF1EBE9) : const Color(0xFFFDF0D6),
      child: Row(
        children: [
          Icon(
            habis ? Icons.lock_outline_rounded : Icons.warning_amber_rounded,
            size: 16,
            color: fg,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              habis
                  ? 'Waktu sesi 20 menit telah habis. Chat ditutup.'
                  : 'Sesi chat tersisa kurang dari 5 menit.',
              style: _t(12, weight: FontWeight.w500, color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pil tanggal di tengah ("Hari Ini", "24 Oktober 2023").
class KonselorDayLabel extends StatelessWidget {
  final String text;

  const KonselorDayLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(
          color: _beige,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text, style: _t(13, color: _textMuted)),
      ),
    );
  }
}

/// Memilih gelembung yang tepat (mahasiswa / konselor) untuk satu pesan.
class KonselorMessageItem extends StatelessWidget {
  final KonselorChatMessage message;
  final String studentName;

  const KonselorMessageItem({
    super.key,
    required this.message,
    required this.studentName,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: message.fromKonselor
          ? KonselorOwnBubble(text: message.text)
          : KonselorStudentBubble(name: studentName, text: message.text),
    );
  }
}

class KonselorStudentBubble extends StatelessWidget {
  final String name;
  final String text;

  const KonselorStudentBubble({
    super.key,
    required this.name,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width * 0.75;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Avatar mahasiswa
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _beige,
            shape: BoxShape.circle,
            border: Border.all(color: _primary, width: 1.8),
          ),
          child: Text(
            'M',
            style: _t(15, weight: FontWeight.w700, color: _primary),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: _t(10.5, color: _textMuted)),
              const SizedBox(height: 3),
              Container(
                constraints: BoxConstraints(maxWidth: maxWidth),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _bubbleBorder),
                ),
                child: Text(text, style: _t(13.5, color: _textDark)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class KonselorOwnBubble extends StatelessWidget {
  final String text;

  const KonselorOwnBubble({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width * 0.75;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Anda', style: _t(10.5, color: _textMuted)),
              const SizedBox(height: 3),
              Container(
                constraints: BoxConstraints(maxWidth: maxWidth),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _bubbleMe,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(text, style: _t(13.5, color: Colors.white)),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Avatar konselor
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: _yellow,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.star_border_rounded,
            color: _primary,
            size: 22,
          ),
        ),
      ],
    );
  }
}
