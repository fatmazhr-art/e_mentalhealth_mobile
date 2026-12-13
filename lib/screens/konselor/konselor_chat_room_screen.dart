import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:e_mentalhealth_mobile/models/ringkasan_asesmen.dart';
import 'package:e_mentalhealth_mobile/screens/konselor/konselor_chat_widgets.dart';
import 'package:e_mentalhealth_mobile/screens/konselor/konselor_ringkasan_asesmen_card.dart';
import 'package:e_mentalhealth_mobile/screens/konselor/konselor_ringkasan_asesmen_sheet.dart';

// Warna yang dipakai hanya untuk input bar
const _primary = Color(0xFF7B1E2B);
const _textDark = Color(0xFF2B2B2B);
const _textMuted = Color(0xFF7A5A5F);
const _inputBg = Color(0xFFF1D0C8);
const _inputBgClosed = Color(0xFFEFE6E3);
const _sendClosed = Color(0xFFC9B8B4);

TextStyle _t(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = _textDark,
}) => GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

class KonselorChatRoomScreen extends StatefulWidget {
  final String studentName;

  /// Waktu sesi dimulai. Nanti diisi dari API Laravel supaya timer tetap
  /// akurat saat layar ditutup lalu dibuka lagi. Kalau null, dihitung sejak
  /// layar ini dibuka (untuk contoh).
  final DateTime? sessionStart;

  const KonselorChatRoomScreen({
    super.key,
    required this.studentName,
    this.sessionStart,
  });

  @override
  State<KonselorChatRoomScreen> createState() => _KonselorChatRoomScreenState();
}

class _KonselorChatRoomScreenState extends State<KonselorChatRoomScreen> {
  // Batas waktu sesi dan batas peringatan
  static const _sessionLimit = Duration(minutes: 20);
  static const _warnAt = Duration(minutes: 5);

  final _inputC = TextEditingController();
  final _scrollC = ScrollController();

  late final DateTime _start;
  Timer? _ticker;
  Duration _remaining = _sessionLimit;

  // Data contoh. Nanti diganti data dari API Laravel.
  final List<KonselorChatMessage> _messages = [
    const KonselorChatMessage(
      'Halo, Dok. Saya akhir-akhir ini merasa cukup kewalahan dengan '
      'kuliah dan tugas akhir.',
    ),
    const KonselorChatMessage(
      'Halo. Terima kasih sudah mau bercerita. Boleh ceritakan lebih '
      'lanjut, apa yang membuat kamu merasa kewalahan akhir-akhir ini?',
      fromKonselor: true,
    ),
    const KonselorChatMessage(
      'Saya sedang magang sambil mengerjakan skripsi, Dok. Rasanya hampir '
      'setiap hari kepikiran tugas sampai sulit untuk benar-benar beristirahat.',
    ),
    const KonselorChatMessage(
      'Saya mengerti. Menjalani magang dan skripsi bersamaan memang bisa '
      'terasa berat. Sejak kapan kamu mulai merasa kondisi ini mengganggu '
      'keseharianmu?',
      fromKonselor: true,
    ),
  ];

  KonselorSessionState get _state {
    if (_remaining == Duration.zero) return KonselorSessionState.habis;
    if (_remaining <= _warnAt) return KonselorSessionState.hampirHabis;
    return KonselorSessionState.berjalan;
  }

  bool get _closed => _state == KonselorSessionState.habis;

  @override
  void initState() {
    super.initState();
    _start = widget.sessionStart ?? DateTime.now();
    _updateRemaining();
    if (!_closed) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
    _scrollToBottom(animate: false);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _inputC.dispose();
    _scrollC.dispose();
    super.dispose();
  }

  void _updateRemaining() {
    final left = _sessionLimit - DateTime.now().difference(_start);
    _remaining = left.isNegative ? Duration.zero : left;
  }

  void _tick() {
    if (!mounted) return;
    setState(_updateRemaining);
    if (_closed) _ticker?.cancel();
  }

  void _scrollToBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollC.hasClients) return;
      final pos = _scrollC.position.maxScrollExtent;
      if (animate) {
        _scrollC.animateTo(
          pos,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      } else {
        _scrollC.jumpTo(pos);
      }
    });
  }

  void _send() {
    if (_closed) return; // sesi sudah ditutup
    final text = _inputC.text.trim();
    if (text.isEmpty) return;

    setState(
      () => _messages.add(KonselorChatMessage(text, fromKonselor: true)),
    );
    _inputC.clear();
    _scrollToBottom();

    // TODO: kirim pesan ke API Laravel.
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final colors = konselorSessionColors(state);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header + pill timer + progress bar
            KonselorChatHeader(
              title: widget.studentName,
              trailing: KonselorTimerPill(remaining: _remaining, state: state),
              progress: _remaining.inSeconds / _sessionLimit.inSeconds,
              progressColor: colors.bar,
            ),
            // Banner 5 menit terakhir / waktu habis
            KonselorSessionBanner(state: state),
            Builder(
              builder: (context) {
                final ringkasan = RingkasanAsesmen.dummy();
                return RingkasanAsesmenCard(
                  data: ringkasan,
                  onTap: () => showRingkasanAsesmenSheet(context, ringkasan),
                );
              },
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollC,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                itemCount: _messages.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) return const KonselorDayLabel('Hari Ini');
                  final m = _messages[i - 1];
                  return KonselorMessageItem(
                    message: m,
                    studentName: widget.studentName,
                  );
                },
              ),
            ),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    final closed = _closed;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDE3DC))),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _inputC,
              enabled: !closed,
              minLines: 1,
              maxLines: 4,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              style: _t(13.5),
              decoration: InputDecoration(
                hintText: closed
                    ? 'Sesi chat telah berakhir'
                    : 'Ketik disini..',
                hintStyle: _t(13.5, color: _textMuted.withValues(alpha: 0.7)),
                filled: true,
                fillColor: closed ? _inputBgClosed : _inputBg,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: closed ? null : _send,
            iconSize: 26,
            color: _primary,
            disabledColor: _sendClosed,
            icon: const Icon(Icons.send_outlined),
          ),
        ],
      ),
    );
  }
}
