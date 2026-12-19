# e_mentalhealth_mobile

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# E-Mental Health (Curhatin) - Mobile

Aplikasi Flutter untuk mahasiswa dan konselor. Backend ada di repo terpisah `e-mentalhealth` (Laravel).

| Role | Memakai app ini untuk |
|---|---|
| Mahasiswa (`user`) | Asesmen, mood, rehat, forum anonim, chatbot, memesan sesi konsultasi |
| Konselor | Mengaktifkan ketersediaan, melayani sesi, notifikasi |

Admin memakai web (repo backend), bukan app ini.

---

## 1. Setup (pertama kali)

Prasyarat: Flutter SDK, Android Studio atau VS Code, Git, dan backend yang sudah jalan (lihat README backend).

```bash
git clone <url-repo-mobile>
cd e_mentalhealth_mobile
flutter pub get
flutter devices
flutter run -d windows     # atau -d chrome / -d <id emulator>
```

### Alamat backend (base URL)

| Cara menjalankan | Base URL |
|---|---|
| Windows desktop / Chrome / Edge | `http://127.0.0.1:8000/api/v1` |
| Emulator Android | `http://10.0.2.2:8000/api/v1` |
| HP asli (satu Wi-Fi dengan laptop) | `http://IP_LAPTOP:8000/api/v1` |

- Backend dijalankan dengan `php artisan serve --host=0.0.0.0 --port=8000` kalau dites dari HP asli.
- Base URL ditulis di **satu file saja** (`<lib/core/config.dart>`). Jangan menulis alamat di banyak tempat.
- Chrome/Edge bisa terkena CORS. Untuk tes cepat, pakai target Windows desktop.
- Android versi baru menolak HTTP biasa. Untuk development, tambahkan `android:usesCleartextTraffic="true"` di `AndroidManifest.xml`. Jangan dibawa ke rilis.

### Akun uji (hasil seeder backend, hanya untuk development)

- user: `user01@ementalhealth.test`
- konselor: `konselor.sari@ementalhealth.test`
- Kata sandi: lihat README backend atau tanya di grup. **Jangan menulis kata sandi di repo ini.**

---

## 2. Git (wajib dibaca)

- Branch utama: `main` (stabil). **Jangan push langsung ke `main`.**
- Satu modul = satu branch, namanya sama dengan di backend:

| Modul | Branch |
|---|---|
| Auth dan pengguna | `feature/auth-pengguna` |
| Asesmen dan dashboard | `feature/asesmen-dashboard` |
| Mood dan rehat | `feature/mood-rehat` |
| Jadwal, sesi, notifikasi | `feature/jadwal-sesi-notifikasi` |
| Chat dan chatbot | `feature/chat-chatbot` |
| Forum dan moderasi | `feature/forum-moderasi` |

- Jangan mengerjakan modul orang lain di branch-mu.
- Alur harian:

```bash
git fetch origin
git checkout feature/nama-branch-kamu
git merge origin/main        # ambil update terbaru dulu
# ... kerjakan ...
git add <file yang diubah>   # hindari "git add -A"
git commit -m "feat(modul): isi singkat"
git push origin feature/nama-branch-kamu
```

- Buka Pull Request ke `main` sering (tiap beberapa layar selesai), minta minimal **1 reviewer**.
- Pesan commit: `feat(modul): ...`, `fix(modul): ...`.
- **Jangan ikut-commit:** `.env`, token, file tes pribadi, folder `build/`, `.dart_tool/`.
- Sebelum push, cek `git status` dan pastikan hanya file modulmu yang ada.

---

## 3. Aturan kode

1. **Satu pintu API.** Semua panggilan ke backend lewat satu kelas (`<ApiClient>`). Jangan memanggil `http.post` langsung dari layar.
2. **Token.** Simpan di secure storage, bukan SharedPreferences biasa. Hapus saat logout dan saat server membalas 401.
3. **Format respons backend** selalu `{ "success": true|false, "message": "...", "data" | "errors": ... }`. Cek field `success`, jangan hanya status code.
4. **Pesan error** ambil dari `message` (sudah bahasa Indonesia). Tangani juga jaringan mati dan timeout.
5. **Privasi.** Jangan menyimpan atau mencetak (`print`/log) isi curhatan, jurnal, pesan chat, atau token.
6. **Anonimitas.** Forum dan sesi hanya menampilkan `nama_anonim`, tidak pernah nama asli.
7. **Zona waktu.** Jam dan tanggal dari backend memakai `Asia/Jakarta`.
8. **Tidak ada data dummy atau login palsu** di layar yang diserahkan. Login harus benar-benar memanggil backend dan menolak sandi salah.

---

## 4. Kesepakatan dengan backend

- Endpoint baru atau perubahan endpoint dikabari ke pemilik modul backend lebih dulu.
- Tulis di deskripsi PR: endpoint apa yang dipakai, contoh request, dan contoh respons.
- Kalau endpoint yang dibutuhkan belum ada, catat di dokumen pembagian tugas (bagian "Menunggu backend"), jangan membuat data tiruan permanen.

---

## 5. Definisi selesai

- Jalan di minimal satu target (Windows/Chrome/Android) tanpa error.
- Kasus berhasil dan gagal sudah dicoba: sandi salah, jaringan mati, 401, 403, 422.
- Tidak ada data dummy, login palsu, atau `print` berisi data pribadi.
- PR sudah di-review satu orang.

---

## 6. Masalah yang sering muncul

| Gejala | Penyebab dan solusi |
|---|---|
| `flutter devices` tidak menampilkan emulator | Buat atau nyalakan emulator di Android Studio, atau pakai `-d windows` / `-d chrome` |
| Request tidak sampai ke server | Base URL salah untuk targetmu (lihat tabel di atas), atau `php artisan serve` belum jalan |
| Selalu langsung masuk padahal sandi salah | Token lama tersimpan. Hapus data app, dan pastikan login membaca `success` dari respons |
| Error `401` di semua endpoint | Token kosong atau kedaluwarsa. Login ulang |
| Error CORS di Chrome | Pakai target Windows desktop untuk development |

# Tugas Tim Mobile CURHATIN

Repo mobile: `<url-repo-mobile>`. Backend: repo `e-mentalhealth`.
Baca `README.md` dulu (setup, aturan Git, aturan kode), lalu cari modulmu di bagian 2.

## 1. Pembagian modul

Penanggung jawab diisi tim. Nama branch sama dengan modul di backend.

| Modul | Nama modul | Penanggung jawab | Branch |
|---|---|---|---|
| A | Auth dan pengguna | `<nama>` | `feature/auth-pengguna` |
| B | Asesmen dan dashboard | `<nama>` | `feature/asesmen-dashboard` |
| C | Mood tracker dan Rehat | `<nama>` | `feature/mood-rehat` |
| D | Jadwal, sesi konsultasi, notifikasi | `<nama>` | `feature/jadwal-sesi-notifikasi` |
| E | Chat konsultasi dan chatbot | `<nama>` | `feature/chat-chatbot` |
| F | Forum dan moderasi | `<nama>` | `feature/forum-moderasi` |

Satu orang boleh memegang lebih dari satu modul, tapi satu modul hanya satu penanggung jawab.

Urutan pengerjaan tiap modul: layar baca (daftar dan detail) dulu, lalu layar tulis (kirim, ubah, hapus), lalu kasus gagal dan tampilan akhir.

Semua endpoint di bawah memakai prefix `/api/v1` dan butuh header `Authorization: Bearer <token>` kecuali disebut lain.

---

## 2. Tugas tiap modul

### Modul A. Auth dan pengguna

Status backend: **siap**.

| Layar | Endpoint |
|---|---|
| Daftar | `POST /auth/register` (nama, email, nim, prodi, jurusan, password, password_confirmation) |
| Login | `POST /auth/login` (email, password) |
| Lupa sandi, langkah 1 | `POST /auth/password/otp` (email) |
| Lupa sandi, langkah 2 | `POST /auth/password/verify` (email, otp) mengembalikan `reset_token` |
| Lupa sandi, langkah 3 | `POST /auth/password/reset` (email, reset_token, password, password_confirmation) |
| Profil | `GET` dan `PUT /profile`, `POST` dan `DELETE /profile/photo`, `PUT /profile/password` (kata_sandi_lama, kata_sandi, kata_sandi_confirmation) |
| Logout | `POST /auth/logout` |

Catatan:
- Di path `/api/v1/auth/*`, field sandi bisa `password` atau `kata_sandi`. Pilih satu dan konsisten.
- Login harus menolak sandi salah (backend membalas 401). Simpan token hanya kalau `success` bernilai true.
- Batasi percobaan: backend punya throttle (login 5 per menit, OTP 3 per menit). Tampilkan pesan saat kena 429.
- Setelah logout dan setelah ganti sandi di perangkat lain (token dicabut), arahkan ke layar login.

### Modul B. Asesmen dan dashboard

Status backend: **menunggu**. API asesmen (ambil soal, kirim jawaban, riwayat) belum tersedia. Soal DASS-21 asli dan rumus skor masih menunggu dosen.

Rencana layar: kuesioner DASS-21, soal penyebab, hasil, riwayat. Endpoint rencana: `GET /assessments/questions`, `POST /assessments`, `GET /assessments/history`, `GET /assessments/{id}`.

Yang bisa dikerjakan sekarang: kerangka layar dan navigasi. Jangan mengarang rumus skor di mobile, skor dihitung server.

### Modul C. Mood tracker dan Rehat

Status backend: **menunggu**.

Rencana layar: pilih perasaan, jurnal harian (satu catatan per hari), riwayat per bulan, daftar dan pencarian konten Rehat (artikel, audio, video), pemutar. Endpoint rencana: `GET /feelings`, `POST` dan `GET /moods`, `GET /rehat`, `GET /rehat/{id}`.

Catatan: jurnal tersimpan terenkripsi di server. Di mobile jangan menyimpan salinan jurnal di penyimpanan lokal tanpa enkripsi.

### Modul D. Jadwal, sesi konsultasi, notifikasi

Status backend: **sebagian siap**. Alur jam konsultasi sedang direvisi.

| Layar | Endpoint | Status |
|---|---|---|
| Daftar slot dan konselor aktif | `GET /schedules` | siap |
| Pesan sesi | `POST /consultations` (id_jadwal, id_konselor) | siap |
| Sesi saya | `GET /consultations` | siap |
| Batalkan sesi | `PATCH /consultations/{id}/cancel` | siap |
| Daftar notifikasi | `GET /notifications` | siap |
| Tandai dibaca | `PATCH /notifications/{id}/read`, `PATCH /notifications/read-all` | siap |
| Hapus notifikasi | `DELETE /notifications/{id}` | siap |
| Konselor: ketersediaan | `GET /counselor/availability`, `PATCH /counselor/availability/{idJadwal}` | **versi lama** |

Kode error yang perlu ditangani di layar pesan sesi: 409 (kuota penuh, sudah memesan, konselor tidak tersedia) dan 422 (jadwal sudah lewat, konselor tidak valid).

**Sisi konselor (butuh keputusan bersama backend).** Desain terbaru: satu saklar "Set Pengaktifan" untuk semua sesi, jam operasional diatur admin dan tidak bisa diubah konselor, hari praktik ditampilkan (baca saja), dan pilihan pengingat (tepat waktu, 15 atau 30 menit sebelum). Endpoint backend saat ini masih per slot, jadi:
- Jangan merilis layar konselor sebelum bentuk endpoint disepakati.
- Tuliskan di bagian "Menunggu backend" endpoint yang dibutuhkan: ambil status dan jam operasional, ubah saklar aktif, simpan pengingat.

### Modul E. Chat konsultasi dan chatbot

Status backend: **menunggu**. Chat konsultasi belum dikerjakan, chatbot masih dalam review.

Rencana layar: chat dalam sesi (hanya peserta sesi), polling pesan baru, tanda dibaca; chatbot dengan riwayat.

Catatan: kondisi darurat (kata krisis) ditangani server. Di mobile, pesan balasan darurat harus tampil jelas dan mudah dibaca, dan jangan di-log. Isi pesan dan nomor bantuan menunggu keputusan tim.

### Modul F. Forum dan moderasi

Status backend: **siap**.

| Layar | Endpoint |
|---|---|
| Komunitas | `GET /forum/communities` |
| Daftar postingan (filter komunitas, paginasi) | `GET /forum/posts?id_komunitas=&per_page=` |
| Buat postingan | `POST /forum/posts` (judul, isi_pesan, kategori, id_komunitas) |
| Balas | `POST /forum/posts/{id}/replies` (isi_pesan) |
| Like dan batal like | `POST` dan `DELETE /forum/posts/{id}/like` |
| Laporkan | `POST /forum/posts/{id}/report` (kategori: ancaman, perundungan, spam, lainnya; alasan opsional) |

Catatan:
- Tampilkan hanya `nama_anonim`.
- Respons 403 berarti akun sedang di-mute atau diblokir. Tampilkan `message` apa adanya.
- Pengguna tidak boleh melaporkan konten sendiri, dan satu konten hanya sekali dilaporkan.

---

## 3. Menunggu backend

Isi daftar ini saat menemukan endpoint yang belum ada, supaya tidak ada yang membuat data tiruan permanen.

| Kebutuhan | Modul | Dicatat oleh | Status |
|---|---|---|---|
| Endpoint ketersediaan konselor versi satu saklar | D | | menunggu keputusan |
| Endpoint pengingat konselor | D | | menunggu keputusan |
| API asesmen | B | | belum ada |
| API mood dan rehat | C | | belum ada |
| API chat konsultasi dan chatbot | E | | belum ada |

---

## 4. Definisi selesai (semua modul)

- Memakai satu kelas API dan membaca format `success`, `message`, `data`.
- Pesan error berasal dari `message` dan jaringan mati ditangani.
- Sudah dicoba untuk kasus berhasil dan gagal (401, 403, 409, 422, 429).
- Tidak ada data dummy atau login palsu pada layar yang diserahkan.
- Tidak ada data pribadi di log, dan token disimpan di secure storage.
- PR dibuka ke `main` dan sudah di-review minimal 1 orang.
- 
