# Progress SiWorkout Mobile

**Terakhir diperbarui:** 10 Desember 2026

**Sprint aktif:** Sprint 0 — Project Audit and Planning

**Status:** Revisi dokumentasi Sprint 0 selesai; menunggu review dan approval pemilik proyek. **Sprint 1 belum dimulai** dan menunggu approval terpisah.

---

## 1. Status Sprint

| Sprint | Status | Catatan |
|---|---|---|
| Sprint 0 — Project Audit and Planning | **Revisi selesai (menunggu review/approval)** | Audit read-only + 5 dokumen + revisi konsistensi |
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
- [x] Revisi Sprint 0: rename `AGENTS.md`, koreksi endpoint, penegasan D8, dan pemecahan scope Sprint 1
- [ ] Review dan approval pemilik proyek untuk revisi Sprint 0
- [ ] Approval terpisah untuk Sprint 1

---

## 3. File Sprint 0 (Dibuat/Direvisi)

| File | Status |
|---|---|
| `docs/architecture.md` | Dibuat; direvisi 10 Desember 2026 |
| `docs/development-roadmap.md` | Dibuat; direvisi 10 Desember 2026 |
| `docs/api-contract.md` | Dibuat; direvisi 10 Desember 2026 |
| `docs/coding-conventions.md` | Dibuat; tanggal diperbarui |
| `docs/progress.md` | Dibuat; direvisi 10 Desember 2026 |
| `AGENTS.md` | Di-rename dari nama file lama (lowercase) menjadi `AGENTS.md` |

**Tidak ada source code yang diubah.** Tidak ada package yang diinstal. Tidak ada database yang diubah. Tidak ada migration yang dijalankan. Tidak ada file `.env` yang diubah.

---

## 4. Hasil Audit

### 4.1 Flutter
- Proyek masih template kosong: `main.dart` counter dan `widget_test.dart` counter.
- Dependency hanya `cupertino_icons` dan `flutter_lints`.
- Belum ada GetX, Dio, secure storage, SQLite, cache, video player, atau GraphQL client.
- Belum ada struktur fitur, routing, tema, aset, atau konfigurasi API.
- Flutter 3.24.3 / Dart 3.5.3; dipertahankan sesuai D1.
- Folder Flutter sudah merupakan repository Git pada branch `main`; perubahan Sprint 0 belum di-commit.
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
- Rekap target: auth dan profil 6, katalog 3, jadwal dan checklist 5, FAQ/feedback/settings 3, device token 1.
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
| D8 | Mekanisme cek versi minimum aplikasi | **Ditunda — belum diputuskan** | Tidak diimplementasikan pada Sprint 1; harus diputuskan sebelum fitur version check; tidak ada endpoint/konfigurasi final |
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
| D8 versi minimum | Ditunda; mekanisme belum diputuskan | Tidak diimplementasikan pada Sprint 1; perlu keputusan sebelum fitur version check |
| D9 HTML | Ditunda | Sprint 4 |
| Git Flutter | Sudah ada (branch `main`); perubahan belum di-commit | Commit Sprint 0 menunggu review |
| Backend root ownership | Perlu izin | Sprint 6 |

---

## 8. Rekomendasi Sprint 1 — Flutter Foundation

**Status:** rekomendasi; belum dimulai; menunggu approval terpisah.

**Tujuan:** fondasi Flutter yang bersih, testable, dan siap dihubungkan ke Laravel tanpa membuat layar fitur final.

**Scope utama — fondasi wajib (F1–F8):**
- F1 struktur proyek dan hygiene.
- F2 config/base URL.
- F3 Dio client dan interceptor.
- F4 envelope adapter dan error mapper.
- F5 secure token storage.
- F6 GetX bootstrap, routing, auth guard/401 scaffold.
- F7 app shell dan placeholder.
- F8 test foundation dan dokumentasi.

**Scaffold opsional (boleh ditunda):** DTO model, repository/provider interface, binding/controller placeholder, helper SQLite/outbox, connectivity/cache policy.

**Ditunda:** design system, layar fitur, integrasi API nyata/autentikasi, offline sync penuh, version check (D8), GraphQL (D6), FastAPI (D7), perubahan Laravel/database/.env.

**Estimasi:** M, 1 sprint. Wajib ±18–22 file; opsional ±4–8 file; total maksimum ±22–30 file.

**Definition of Done:** F1–F8 selesai, app shell berjalan, analyzer bersih, test foundation lulus, route guard/401 scaffold tersedia, tidak ada version check, tidak ada perubahan di luar Flutter, progress diperbarui, laporan dan approval berikutnya diminta.

Detail lengkap ada di `docs/development-roadmap.md` bagian 4.

---

## 9. Langkah Berikutnya

1. Pemilik proyek menyetujui dokumen Sprint 0.
2. Pemilik proyek memberikan approval terpisah untuk Sprint 1.
3. Setelah approval Sprint 1: implementasi F1–F8, test, laporan, checkpoint.
4. Jangan memulai Sprint 2 sebelum Sprint 1 disetujui selesai.
5. Jangan memulai Sprint 7/8 sebelum D6/D7 diputuskan.
6. Jangan mengimplementasikan version check sebelum D8 diputuskan.

---

## 10. Change Log

| Tanggal | Perubahan |
|---|---|
| 9 Desember 2026 | Sprint 0: audit Flutter, dokumentasi, mockup, Laravel, REST API, GraphQL, FastAPI; membuat 5 dokumen; mencatat keputusan D1–D5 dan item terbuka D6–D9 |
| 10 Desember 2026 | Revisi Sprint 0: rename file instruksi menjadi `AGENTS.md`; koreksi rekap endpoint 18; penegasan D8; Sprint 1 dipecah menjadi F1–F8 wajib, scaffold opsional, dan pekerjaan ditunda |
