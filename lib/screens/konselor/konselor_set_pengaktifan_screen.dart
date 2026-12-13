import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Warna
const _primary = Color(0xFF7B1E2B);
const _textDark = Color(0xFF4A1420);
const _textMuted = Color(0xFF7A5A5F);
const _beige = Color(0xFFF1E3D5);
const _line = Color(0xFFF2E2DE);
const _border = Color(0xFFEFD6D2);
const _lockedBg = Color(0xFFF9DCD9);
const _infoBorder = Color(0xFFEFC4C0);
const _hint = Color(0xFFB09A98);
const _trackOff = Color(0xFFCDBDB9);

TextStyle _t(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = _textDark,
}) => GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

/// Model sederhana untuk sesi praktik yang ditetapkan Admin.
class SesiPraktik {
  final String nama;
  final String jamMulai;
  final String jamSelesai;
  final int kapasitasMaks;
  final bool aktif;

  const SesiPraktik({
    required this.nama,
    required this.jamMulai,
    required this.jamSelesai,
    required this.kapasitasMaks,
    this.aktif = true,
  });
}

/// Daftar dummy sesi harian dari Admin (zona WIB).
/// Ditaruh terpisah supaya mudah diganti dengan data dari API.
const List<SesiPraktik> dummySesiAdmin = [
  SesiPraktik(
    nama: 'Sesi 1',
    jamMulai: '07.00',
    jamSelesai: '08.00',
    kapasitasMaks: 6,
    aktif: true,
  ),
  SesiPraktik(
    nama: 'Sesi 2',
    jamMulai: '09.00',
    jamSelesai: '10.00',
    kapasitasMaks: 6,
    aktif: true,
  ),
  SesiPraktik(
    nama: 'Sesi 3',
    jamMulai: '11.00',
    jamSelesai: '12.00',
    kapasitasMaks: 6,
    aktif: true,
  ),
];

/// Status aktif konselor, dipakai bersama oleh tab Chat dan tab Profil.
/// Nanti diganti dengan state management / data dari API.
final ValueNotifier<bool> konselorAktifNotifier = ValueNotifier<bool>(true);

/// Daftar nama sesi yang dipilih konselor.
final ValueNotifier<Set<String>> konselorSesiNotifier =
    ValueNotifier<Set<String>>({'Sesi 1', 'Sesi 2'});

/// Layar "Notifikasi Jam Operasional" dengan kartu Set Pengaktifan.
/// Mengembalikan Map berisi status aktif dan sesi terpilih lewat Navigator.pop saat disimpan.
class KonselorSetPengaktifanScreen extends StatefulWidget {
  final bool initialActive;
  final Set<String>? initialSelectedSessions;

  const KonselorSetPengaktifanScreen({
    super.key,
    this.initialActive = true,
    this.initialSelectedSessions,
  });

  @override
  State<KonselorSetPengaktifanScreen> createState() =>
      _KonselorSetPengaktifanScreenState();
}

class _KonselorSetPengaktifanScreenState
    extends State<KonselorSetPengaktifanScreen> {
  static const _hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _pengingat = [
    'Tepat waktu',
    '15 menit sebelum',
    '30 menit sebelum',
  ];

  late bool _active = widget.initialActive;
  late final Set<String> _selectedSessions = Set<String>.from(
    widget.initialSelectedSessions ?? konselorSesiNotifier.value,
  );
  final Set<int> _days = {0, 1, 2, 3, 4}; // Senin sampai Jumat
  int _remind = 1; // 15 menit sebelum
  String? _sessionError;

  void _simpan() {
    if (_active && _selectedSessions.isEmpty) {
      setState(() {
        _sessionError = 'Pilih minimal satu sesi praktik terlebih dahulu.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal satu sesi praktik terlebih dahulu.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // TODO: simpan pengaturan ke API Laravel.
    konselorAktifNotifier.value = _active; // dipakai Chat dan Profil
    konselorSesiNotifier.value = Set<String>.from(_selectedSessions);
    Navigator.pop(context, {
      'active': _active,
      'sessions': _selectedSessions.toList(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                children: [
                  _buildActivationCard(),
                  const SizedBox(height: 18),
                  // Bagian di bawah diredupkan saat status tidak aktif
                  Opacity(
                    opacity: _active ? 1 : 0.45,
                    child: IgnorePointer(
                      ignoring: !_active,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSesiPraktik(),
                          const SizedBox(height: 18),
                          _buildHariPraktik(),
                          const SizedBox(height: 18),
                          _buildIngatkan(),
                          const SizedBox(height: 18),
                          _buildInfo(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildButtons(),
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
              'Notifikasi Jam Operasional',
              textAlign: TextAlign.center,
              style: _t(17, weight: FontWeight.w700, color: Colors.black),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  // ── Kartu Set Pengaktifan (toggle + label Aktif / Tidak aktif) ────────────

  Widget _buildActivationCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Set Pengaktifan', style: _t(15, weight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(
                  _active
                      ? 'Aktifkan agar mahasiswa bisa memulai chat'
                      : 'Mahasiswa tidak bisa memulai chat',
                  style: _t(12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Switch(
                value: _active,
                onChanged: (v) => setState(() => _active = v),
                thumbColor: WidgetStateProperty.all(Colors.white),
                trackColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? _primary
                      : _trackOff,
                ),
                trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
              ),
              Text(
                _active ? 'Aktif' : 'Tidak aktif',
                style: _t(
                  12,
                  weight: FontWeight.w600,
                  color: _active ? _primary : _textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Sesi praktik (multi-select dari daftar sesi Admin) ──────────────────

  Widget _buildSesiPraktik() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sesi Praktik', style: _t(14)),
        const SizedBox(height: 4),
        Text(
          'Sesi ditetapkan oleh Admin. Pilih sesi yang kamu ikuti.',
          style: _t(11.5, color: _hint),
        ),
        const SizedBox(height: 10),
        Column(
          children: [
            for (var i = 0; i < dummySesiAdmin.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _buildSesiItem(dummySesiAdmin[i]),
            ],
          ],
        ),
        if (_sessionError != null) ...[
          const SizedBox(height: 8),
          Text(
            _sessionError!,
            style: _t(12, color: Colors.red.shade700),
          ),
        ],
      ],
    );
  }

  Widget _buildSesiItem(SesiPraktik sesi) {
    final enabled = sesi.aktif;
    final selected = enabled && _selectedSessions.contains(sesi.nama);

    return GestureDetector(
      onTap: enabled
          ? () => setState(() {
                _sessionError = null;
                if (!_selectedSessions.add(sesi.nama)) {
                  _selectedSessions.remove(sesi.nama);
                }
              })
          : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: !enabled
              ? const Color(0xFFF3F0EF)
              : (selected ? _primary : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: !enabled
                ? const Color(0xFFD9D2D0)
                : (selected ? _primary : _border),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${sesi.nama} · ${sesi.jamMulai}-${sesi.jamSelesai} WIB',
                    style: _t(
                      13,
                      weight: FontWeight.w600,
                      color: !enabled
                          ? _textMuted
                          : (selected ? Colors.white : _textDark),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Maks ${sesi.kapasitasMaks} mahasiswa',
                    style: _t(
                      11.5,
                      color: !enabled
                          ? _hint
                          : (selected
                              ? Colors.white.withValues(alpha: 0.85)
                              : _textMuted),
                    ),
                  ),
                ],
              ),
            ),
            if (!enabled)
              Text(
                'Nonaktif',
                style: _t(11, weight: FontWeight.w500, color: _hint),
              )
            else
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: selected ? Colors.white : _primary,
              ),
          ],
        ),
      ),
    );
  }

  // ── Hari praktik (bisa pilih lebih dari satu) ─────────────────────────────

  Widget _buildHariPraktik() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hari Praktik', style: _t(14)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < _hari.length; i++)
              _ChoiceChip(
                label: _hari[i],
                selected: _days.contains(i),
                onTap: () => setState(() {
                  if (!_days.add(i)) _days.remove(i);
                }),
              ),
          ],
        ),
      ],
    );
  }

  // ── Ingatkan saya (pilih satu) ────────────────────────────────────────────

  Widget _buildIngatkan() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ingatkan Saya', style: _t(14)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < _pengingat.length; i++)
              _ChoiceChip(
                label: _pengingat[i],
                selected: _remind == i,
                onTap: () => setState(() => _remind = i),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _lockedBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _infoBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_outlined, color: _primary, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Mahasiswa hanya dapat memulai chat saat status kamu Aktif '
              'pada sesi yang kamu pilih.',
              style: _t(12).copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  // ── Tombol bawah ──────────────────────────────────────────────────────────

  Widget _buildButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _simpan,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
              child: Text(
                'Simpan Perubahan',
                style: _t(15, weight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: _beige,
                foregroundColor: _primary,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
              child: Text(
                'Batal',
                style: _t(15, weight: FontWeight.w600, color: _primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? _primary : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? _primary : _border),
        ),
        child: Text(
          label,
          style: _t(
            13,
            weight: FontWeight.w500,
            color: selected ? Colors.white : _primary,
          ),
        ),
      ),
    );
  }
}
