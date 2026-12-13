/// Model ringan untuk ringkasan hasil asesmen DASS-21 yang ditampilkan ke konselor.
class RingkasanAsesmen {
  final String kodeMahasiswa;
  final String aspek;
  final int skor;
  final int skorMaks;
  final String tingkat;
  final List<String> daftarPenyebab;
  final String kutipanCerita;
  final String tanggalAsesmen;

  const RingkasanAsesmen({
    required this.kodeMahasiswa,
    required this.aspek,
    required this.skor,
    this.skorMaks = 42,
    required this.tingkat,
    required this.daftarPenyebab,
    required this.kutipanCerita,
    required this.tanggalAsesmen,
  });

  /// Jumlah segmen terisi (1..5) berdasarkan tingkat keparahan.
  int get jumlahSegmen {
    switch (tingkat.toLowerCase()) {
      case 'normal':
        return 1;
      case 'ringan':
        return 2;
      case 'sedang':
        return 3;
      case 'berat':
        return 4;
      case 'sangat berat':
        return 5;
      default:
        return 1;
    }
  }

  /// Factory dummy sesuai acuan desain.
  factory RingkasanAsesmen.dummy() {
    return const RingkasanAsesmen(
      kodeMahasiswa: 'Mahasiswa Anonim #088',
      aspek: 'Stres',
      skor: 40,
      skorMaks: 42,
      tingkat: 'Sangat Berat',
      daftarPenyebab: ['Tugas Akhir', 'Masa depan dan karier'],
      kutipanCerita:
          'Takut tidak diterima kerja setelah lulus karena persaingannya ketat dan pengalamanku masih sedikit.',
      tanggalAsesmen: '10 Des 2026',
    );
  }
}
