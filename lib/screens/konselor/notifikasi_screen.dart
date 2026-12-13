import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Warna
const _primary = Color(0xFF7B1E2B);
const _textDark = Color(0xFF4A1420);
const _textMuted = Color(0xFF7A5A5F);
const _beige = Color(0xFFF1E3D5);
const _cardNew = Color(0xFFFCF3EA);
const _line = Color(0xFFF2E2DE);
const _shadow = Color(0x14000000);

TextStyle _t(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = _textDark,
}) => GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

class _NotifItem {
  final String title;
  final String body;
  final String time;
  final bool isNew;
  final bool isToday; // true = grup "Hari Ini", false = grup "Kemarin"
  final IconData icon;

  const _NotifItem({
    required this.title,
    required this.body,
    required this.time,
    required this.isToday,
    required this.icon,
    this.isNew = false,
  });

  _NotifItem copyWith({bool? isNew}) => _NotifItem(
    title: title,
    body: body,
    time: time,
    isToday: isToday,
    icon: icon,
    isNew: isNew ?? this.isNew,
  );
}

class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  // Data contoh. Nanti diganti dari API Laravel.
  List<_NotifItem> _notifications = const [
    _NotifItem(
      title: 'Jam operasional dimulai',
      body: 'Jam operasional dimulai pukul 08.00 WIB. Pastikan status Anda aktif.',
      time: '07.45',
      isToday: true,
      isNew: true,
      icon: Icons.access_time_rounded,
    ),
    _NotifItem(
      title: 'Chat baru masuk',
      body: 'Mahasiswa Anonim #2456 mengirim 1 pesan baru.',
      time: '10.22',
      isToday: true,
      isNew: true,
      icon: Icons.chat_bubble_outline_rounded,
    ),
    _NotifItem(
      title: 'Chat baru masuk',
      body: 'Mahasiswa Anonim #104 mengirim 2 pesan baru.',
      time: '10.15',
      isToday: true,
      icon: Icons.chat_bubble_outline_rounded,
    ),
    _NotifItem(
      title: 'Jam operasional berakhir',
      body: 'Jam operasional berakhir pukul 16.00 WIB. Sampai jumpa besok.',
      time: '16.00',
      isToday: false,
      icon: Icons.access_time_rounded,
    ),
    _NotifItem(
      title: 'Jam operasional dimulai',
      body: 'Jam operasional dimulai pukul 08.00 WIB. Pastikan status Anda aktif.',
      time: '07.45',
      isToday: false,
      icon: Icons.access_time_rounded,
    ),
  ];

  void _tandaiSemuaDibaca() {
    // TODO: tandai semua dibaca via API
    setState(() {
      _notifications = _notifications
          .map((n) => n.copyWith(isNew: false))
          .toList();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Semua notifikasi telah ditandai dibaca',
          style: _t(13.5, color: Colors.white),
        ),
        backgroundColor: _primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = _notifications.where((n) => n.isToday).toList();
    final yesterday = _notifications.where((n) => !n.isToday).toList();
    final hasUnread = _notifications.any((n) => n.isNew);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: _notifications.isEmpty
                  ? _buildEmptyState()
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                      children: [
                        if (today.isNotEmpty) ...[
                          _sectionHeader('Hari Ini', showAction: hasUnread),
                          const SizedBox(height: 12),
                          for (final n in today) ...[
                            _NotifCard(item: n),
                            const SizedBox(height: 12),
                          ],
                          const SizedBox(height: 8),
                        ],
                        if (yesterday.isNotEmpty) ...[
                          _sectionHeader('Kemarin'),
                          const SizedBox(height: 12),
                          for (final n in yesterday) ...[
                            _NotifCard(item: n),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            iconSize: 40,
            color: _primary,
            icon: const Icon(Icons.arrow_circle_left_outlined),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          Expanded(
            child: Text(
              'Notifikasi',
              textAlign: TextAlign.center,
              style: _t(16, weight: FontWeight.w700, color: Colors.black),
            ),
          ),
          // Penyeimbang lebar tombol kembali supaya judul tepat di tengah
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  // ── Label grup ("Hari Ini" / "Kemarin") ───────────────────────────────────

  Widget _sectionHeader(String label, {bool showAction = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: _t(15, weight: FontWeight.w700)),
        if (showAction)
          GestureDetector(
            onTap: _tandaiSemuaDibaca,
            child: Text(
              'Tandai semua dibaca',
              style: _t(13, weight: FontWeight.w600, color: _primary).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: _primary,
              ),
            ),
          ),
      ],
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              color: _beige,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_off_outlined,
              color: _primary,
              size: 44,
            ),
          ),
          const SizedBox(height: 18),
          Text('Belum ada notifikasi', style: _t(16, weight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(
            'Notifikasi baru akan muncul di sini.',
            style: _t(13.5, color: _textMuted),
          ),
        ],
      ),
    );
  }
}

// ── Kartu notifikasi ─────────────────────────────────────────────────────────

class _NotifCard extends StatelessWidget {
  final _NotifItem item;

  const _NotifCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: item.isNew ? _cardNew : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: _shadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Lingkaran ikon selalu beige (baik baru maupun sudah dibaca)
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                color: _beige,
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, color: _primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul + jam di kanan atas
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: _t(13.5, weight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(item.time, style: _t(12, color: _textMuted)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Isi pesan + titik belum dibaca di sisi kanan
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          item.body,
                          style: _t(12, color: _textMuted),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (item.isNew) ...[
                        const SizedBox(width: 10),
                        Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: _primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
