# Progress SiWorkout Mobile

**Terakhir diperbarui:** 9 Desember 2026  
**Sprint aktif:** Sprint 0 — Project Audit and Planning  
**Status:** Dokumen Sprint 0 selesai; **Sprint 1 belum dimulai** dan menunggu approval terpisah.

---

## 1. Status Sprint

| Sprint | Status | Catatan |
|---|---|---|
| Sprint 0 — Project Audit and Planning | **Selesai (menunggu persetujuan dokumen)** | Audit read-only + 5 dokumen dibuat |
| Sprint 1 — Flutter Foundation | **Belum dimulai** | Rekomendasi sudah disusun; menunggu approval |
| Sprint 2–9 | Belum dimulai | Mengikuti roadmap |

---

## 2. Checklist Sprint 0

- [x] Membaca `AGENTS.md`
- [x] Audit proyek Flutter
- [x] Audit BRD dan PRD
- [x] Audit mockup SiWorkout
- [x] Audit proyek Laravel
- [x] Audit REST API yang tersedia
- [x] Audit kebutuhan GraphQL
- [x] Audit kemungkinan integrasi FastAPI
- [x] Menyusun rekomendasi arsitektur
- [x] Menyusun rekomendasi roadmap
- [x] Menyusun draft kontrak API
- [x] Menyusun coding conventions
- [x] Membuat `docs/architecture.md`
- [x] Membuat `docs/development-roadmap.md`
- [x] Membuat `docs/api-contract.md`
- [x] Membuat `docs/coding-conventions.md`
- [x] Membuat `docs/progress.md`
- [ ] Approval pemilik proyek untuk Sprint 0
- [ ] Approval terpisah untuk Sprint 1

---

## 3. File yang Dibuat pada Sprint 0

| File | Status |
|---|---|
| `docs/architecture.md` | Dibuat |
| `docs/development-roadmap.md` | Dibuat |
| `docs/api-contract.md` | Dibuat |
| `docs/coding-conventions.md` | Dibuat |
| `docs/progress.md` | Dibuat |

**Tidak ada source code yang diubah.** Tidak ada package yang diinstal. Tidak ada database yang diubah. Tidak ada migration yang dijalankan. Tidak ada file `.env` yang diubah.

---

## 4. Hasil Audit

### 4.1 Flutter
- Proyek masih template kosong: `main.dart` counter dan `widget_test.dart` counter.
- Dependency hanya `cupertino_icons` dan `flutter_lints`.
- Belum ada GetX, Dio, secure storage, SQLite, cache, video player, atau GraphQL client.
- Belum ada struktur fitur, routing, tema, aset, atau konfigurasi API.
- Flutter 3.24.3 / Dart 3.5.3; dipertahankan sesuai D1.
- Folder Flutter belum merupakan repository Git.
- Android masih memakai `applicationId com.example.siworkout_mobile` dan release signed debug.

### 4.2 Dokumentasi
- BRD mobile 19 halaman (`M-01`–`M-35`) tersedia di folder project.
- PRD yang tersedia adalah PRD web v1.2; memuat 18 endpoint `/api/v1` dan aturan sinkronisasi.
- BRD/PRD tidak mendefinisikan GraphQL atau FastAPI.
- BRD memakai envelope `{data, meta, message}`; implementasi Laravel memakai `{success, data}`.
- BRD menyebut provider/ChangeNotifier; `AGENTS.md` mewajibkan GetX. Proyek mengikuti `AGENTS.md`.

### 4.3 Mockup
- 9 layar: Registrasi, Home, Peta Tubuh, Daftar Gerakan, Detail Gerakan, Daftar Jadwal, Checklist, FAQ & Saran, Profil.
- Identitas visual konsisten: dark navy, blue-gray card, teks putih/abu-abu, aksen oranye.
- Elemen mockup yang tidak ada di BRD: kalori, Google login, rekomendasi, durasi template, Statistik Saya.
- Checklist mockup level gerakan; backend saat ini level hari.
- Splash dan lupa password tidak ada di mockup, tetapi diwajibkan BRD.

### 4.4 Laravel
- Laravel 12, PHP 8.3.6, Filament 3, Livewire 3, MariaDB, Breeze, Spatie.
- 7 endpoint `/api`, tanpa versi dan tanpa Sanctum.
- Belum ada auth API, profil, subscribe, checklist, settings, device token.
- Checklist disimpan level hari (`user_id`, `hari_jadwal_id`).
- Belum ada tabel `langganan_jadwal`, `device_tokens`, `synced_at`, `client_updated_at`, atau `detail_jadwal_id` pada checklist.
- Belum ada package/config/route GraphQL.
- Test hanya Breeze auth/profile; belum ada test API.
- Repo Laravel milik `root`; Git menolak karena dubious ownership.

### 4.5 REST API
- 7 endpoint tersedia; target 18 endpoint `/api/v1`.
- Katalog tersedia sebagian, tetapi path dan bentuk respons berbeda.
- FAQ belum mendukung pencarian.
- Feedback belum memakai token.
- Settings publik belum tersedia.
- Gambar memakai URL absolut `asset('storage/...')`.
- `guide` dan `common_mistakes` masih HTML mentah.

### 4.6 GraphQL
- Belum ada implementasi.
- Tidak ada requirement di BRD/PRD.
- Wajib menurut `AGENTS.md`; scope, konsumen, auth, dan library menunggu D6.
- Tidak boleh menduplikasi business logic Laravel.

### 4.7 FastAPI
- Tidak ditemukan service FastAPI di Flutter atau Laravel.
- Tidak ada use case di BRD/PRD.
- Fungsi bisnis tidak ditentukan (D7).
- Sprint 8 tetap blocked.
- Pola integrasi yang perlu diputuskan: arah komunikasi, auth service, akses data via REST Laravel, timeout/retry/idempotency, deployment.

---

## 5. Keputusan Pemilik Proyek

| ID | Keputusan | Status | Dampak |
|---|---|---|---|
| D1 | Pertahankan Flutter 3.24.3; audit package sebelum upgrade | **Disetujui** | Package dipin ke versi kompatibel |
| D2 | Adapter Flutter untuk envelope; Laravel diselaraskan Sprint 6 | **Disetujui** | `core/network` menangani dua format |
| D3 | Checklist level `detail_jadwal` + `client_updated_at` + `synced_at` | **Disetujui** | Model dan API Sprint 6 harus diperluas |
| D4 | BRD sumber kebutuhan; mockup acuan visual | **Disetujui** | Fitur mockup tanpa BRD tidak dibuat tanpa approval |
| D5 | Base URL configurable; default `/api`, siap `/api/v1` | **Disetujui** | Satu titik konfigurasi |
| D6 | GraphQL: konsumen, scope, auth, library | **Ditunda** | Sprint 7 belum bisa direncanakan detail |
| D7 | FastAPI: use case dan arah integrasi | **Ditunda** | Sprint 8 blocked |
| D8 | Mekanisme cek versi minimum aplikasi | **Ditunda** | Belum masuk kontrak settings |
| D9 | Representasi HTML `guide`/`common_mistakes` | **Ditunda** | Perlu diputuskan sebelum Sprint 4 |

---

## 6. Audit Kompatibilitas Package (Ringkas)

Lingkungan: Flutter 3.24.3 / Dart 3.5.3. Detail lengkap ada di `docs/development-roadmap.md`.

| Package | Versi kandidat | Catatan |
|---|---|---|
| `get` | 4.7.3 | Hindari 5.x RC |
| `dio` | 5.11.1 | Kompatibel |
| `flutter_secure_storage` | 10.3.4 | 11.x butuh Dart 3.8+ |
| `connectivity_plus` | 7.3.2 | Kompatibel |
| `shared_preferences` | 2.5.3 | 2.5.4+ butuh Dart 3.9+ |
| `sqflite` | 2.4.1 | 2.4.2+ butuh Dart lebih baru |
| `path_provider` | 2.1.5 | 2.1.6 butuh Dart 3.10+ |
| `cached_network_image` | 3.4.1 | 4.x butuh Dart 3.12+ |
| `youtube_player_flutter` | 9.1.3 | 10.x+ butuh Dart 3.10+ |
| `flutter_html` | 3.0.0 | Hanya jika D9 memilih HTML |
| `graphql_flutter` | 5.3.0 | Hanya setelah D6 |

**Catatan:** belum ada package yang diinstal. Resolusi final diverifikasi dengan `flutter pub get` pada Sprint 1 setelah approval.

---

## 7. Blocker dan Item Terbuka

| Item | Status | Dibutuhkan untuk |
|---|---|---|
| API `/api/v1` + Sanctum | Belum ada | Sprint 6, auth mobile |
| Checklist level detail | Belum ada di backend | Sprint 5/6 |
| Subscribe + `langganan_jadwal` | Belum ada | Sprint 5/6 |
| Settings publik | Belum ada | Home/statistik, Sprint 3/6 |
| D6 GraphQL | Ditunda | Sprint 7 |
| D7 FastAPI | Ditunda | Sprint 8 |
| D8 versi minimum | Ditunda | Splash/version check |
| D9 HTML | Ditunda | Sprint 4 |
| Git Flutter | Belum ada | Sprint 1 (rekomendasi) |
| Backend root ownership | Perlu izin | Sprint 6 |

---

## 8. Rekomendasi Sprint 1 — Flutter Foundation

**Status:** rekomendasi; belum dimulai; menunggu approval terpisah.

**Tujuan:** fondasi Flutter yang bersih, testable, dan siap dihubungkan ke Laravel tanpa membuat layar fitur final.

**Scope utama:**
- Struktur feature-first dan layer terpisah.
- GetX, Dio, secure storage, cache/outbox scaffold, routing, error mapper.
- Envelope adapter untuk format lama dan target.
- Model/repository/provider skeleton.
- App shell dan halaman placeholder.
- Unit test foundation.
- Update `docs/progress.md`.

**Tidak termasuk:** design system final, layar fitur, offline sync penuh, perubahan Laravel/GraphQL/FastAPI, install package tanpa approval.

**Estimasi:** S–M, 1 sprint, ±20–30 file.

**Definition of Done:** struktur dan app shell berjalan, analyzer bersih, test foundation lulus, tidak ada perubahan di luar Flutter, progress diperbarui, laporan dan approval berikutnya diminta.

Detail lengkap ada di `docs/development-roadmap.md` bagian 4.

---

## 9. Langkah Berikutnya

1. Pemilik proyek menyetujui dokumen Sprint 0.
2. Pemilik proyek memberikan approval terpisah untuk Sprint 1.
3. Setelah approval Sprint 1: implementasi foundation, test, laporan, checkpoint.
4. Jangan memulai Sprint 2 sebelum Sprint 1 disetujui selesai.
5. Jangan memulai Sprint 7/8 sebelum D6/D7 diputuskan.

---

## 10. Change Log

| Tanggal | Perubahan |
|---|---|
| 9 Desember 2026 | Sprint 0: audit Flutter, dokumentasi, mockup, Laravel, REST API, GraphQL, FastAPI; membuat 5 dokumen; mencatat keputusan D1–D5 dan item terbuka D6–D9 |
