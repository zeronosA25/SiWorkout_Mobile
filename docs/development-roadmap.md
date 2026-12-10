# Development Roadmap SiWorkout Mobile

**Status:** Sprint 0 selesai (audit + dokumentasi)  
**Tanggal:** 9 Desember 2026  
**Mode:** Approval Mode — setiap sprint berhenti untuk persetujuan pemilik proyek

---

## 1. Prinsip Pelaksanaan

- Sprint mengikuti urutan pada `AGENTS.md`.
- Setiap sprint memiliki gate: audit → rencana → **approval** → implementasi → test → laporan → checkpoint.
- Tidak ada sprint yang dimulai otomatis setelah sprint sebelumnya selesai.
- Perubahan di luar scope sprint harus disetujui terlebih dahulu.
- Laravel tidak diubah pada sprint Flutter-only; Flutter tidak diubah pada sprint backend-only kecuali pekerjaan integrasi disetujui.
- `docs/progress.md` diperbarui pada setiap checkpoint.
- Sprint 8 (FastAPI) tetap *blocked* sampai use case disetujui (D7).
- Sprint 7 (GraphQL) memerlukan keputusan cakupan (D6).

---

## 2. Ringkasan Sprint

| Sprint | Fokus | Deliverable utama | Gate |
|---|---|---|---|
| 0 | Project Audit and Planning | 5 dokumen di `docs/`, laporan audit, rekomendasi Sprint 1 | Selesai setelah dokumen disetujui |
| 1 | Flutter Foundation | Struktur fitur, GetX, Dio, secure storage, envelope adapter, routing, test dasar | Approval terpisah |
| 2 | Design System and UI Components | Warna, tipografi, spacing, komponen reusable, app shell visual | Approval |
| 3 | Home and Muscle Features | Home, Peta Tubuh, daftar otot, daftar gerakan + filter Gym/Home | Approval |
| 4 | Workout Features | Detail gerakan, video YouTube, langkah, kesalahan umum, navigasi sebelumnya/berikutnya | Approval |
| 5 | Schedule, FAQ, and Feedback | Template jadwal, checklist, FAQ, form saran | Approval |
| 6 | Laravel Backend and Authentication | `/api/v1`, Sanctum, auth, profil, settings, subscribe, checklist sync, envelope final | Approval + izin mengubah Laravel |
| 7 | GraphQL Integration | Schema dan endpoint GraphQL Laravel sesuai scope yang disetujui | D6 harus diputuskan |
| 8 | FastAPI Service and Integration | Service FastAPI dan integrasi sesuai use case | D7 harus diputuskan; tetap blocked |
| 9 | Integration, Testing, and Release | End-to-end test, offline test, build APK, dokumentasi rilis | Approval |

---

## 3. Sprint 0 — Project Audit and Planning

**Status:** audit selesai; dokumen dibuat; menunggu persetujuan.

### Deliverable
- `docs/architecture.md`
- `docs/development-roadmap.md`
- `docs/api-contract.md`
- `docs/coding-conventions.md`
- `docs/progress.md`

### Hasil audit ringkas
- Flutter masih template kosong; belum ada dependency inti, struktur fitur, tema, atau routing.
- Laravel memiliki 7 endpoint `/api` tanpa versi, tanpa Sanctum, dan belum memiliki endpoint auth/profil/checklist/subscribe/settings.
- BRD mobile lengkap (`M-01`–`M-35`); PRD yang tersedia adalah PRD web v1.2 dengan spesifikasi 18 endpoint `/api/v1`.
- Checklist backend saat ini level hari, sedangkan BRD meminta level `detail_jadwal`.
- GraphQL dan FastAPI belum memiliki implementasi maupun use case tertulis.
- Mockup memiliki beberapa elemen yang tidak ada di BRD (kalori, Google login, rekomendasi); tidak boleh diimplementasikan tanpa approval.

---

## 4. Rekomendasi Sprint 1 — Flutter Foundation

> **Status: rekomendasi, belum dimulai. Menunggu approval terpisah.**

### 4.1 Tujuan
Membangun fondasi Flutter yang bersih, testable, dan siap dihubungkan ke Laravel tanpa membuat layar fitur final.

### 4.2 Scope

**Termasuk:**
- Struktur feature-first dan layer terpisah.
- GetX untuk state management, DI, dan routing.
- Dio client + interceptor token + error mapper.
- Envelope adapter untuk format lama dan target.
- Secure token storage.
- Konfigurasi base URL via `--dart-define`.
- Skeleton repository/provider/model.
- Skeleton cache/outbox.
- App shell dan halaman placeholder.
- Unit test untuk komponen foundation.
- Update `docs/progress.md`.

**Tidak termasuk:**
- Design system dan komponen UI final (Sprint 2).
- Layar Home, Peta Tubuh, Workout, Jadwal, FAQ, Profil.
- Implementasi offline sync penuh.
- Perubahan Laravel, GraphQL, FastAPI.
- Install package tanpa approval Sprint 1.

### 4.3 Tasks dan subtasks

1. **Project hygiene**
   - Putuskan inisialisasi Git untuk folder Flutter.
   - Rapikan metadata aplikasi (`name`, deskripsi).
   - Pastikan tidak ada file sampingan yang masuk version control.
2. **Core**
   - `core/config`: base URL, environment, konstanta.
   - `core/network`: Dio, auth interceptor, logging aman, envelope adapter, error mapper.
   - `core/storage`: secure storage, preferences, database helper.
   - `core/routing`: route table, auth guard, redirect 401.
   - `core/errors`: exception dan failure terstandar.
3. **Data layer**
   - Model DTO awal untuk otot, gerakan, jadwal, FAQ, profil.
   - Provider remote dan local.
   - Repository interface + implementasi awal.
   - Outbox dan cache scaffold.
4. **Feature skeleton**
   - Folder `features/auth`, `home`, `muscles`, `workouts`, `schedules`, `faq`, `profile`.
   - Binding/controller kosong tanpa business logic final.
5. **App shell**
   - `main.dart`, `app.dart`, splash/login placeholder.
   - Tidak membuat desain final.
6. **Testing**
   - Unit test envelope adapter, error mapper, token storage.
   - Smoke test app shell.
   - Ganti test counter bawaan.

### 4.4 Files yang diperkirakan dibuat/diubah
- `pubspec.yaml`
- `lib/main.dart`
- `lib/app.dart`
- `lib/core/**`
- `lib/data/**`
- `lib/features/**`
- `lib/shared/**`
- `test/**`
- `docs/progress.md`

### 4.5 Dependencies
- D1: Flutter 3.24.3 dipertahankan.
- D5: base URL configurable, default `/api`.
- D2: adapter Flutter untuk envelope.
- Verifikasi package dengan `flutter pub get` pada Sprint 1 setelah approval.

### 4.6 Technical approach
- Feature-first, bukan layer-first global.
- Controller GetX tidak memanggil Dio langsung.
- Repository menjadi satu pintu akses data.
- Token hanya di secure storage.
- Error dipetakan ke tipe yang bisa ditampilkan UI.
- Tidak ada business logic di widget.

### 4.7 Testing plan
- `flutter analyze`
- `flutter test`
- Smoke test app shell di emulator/device.
- Tidak membutuhkan backend nyata.

### 4.8 Estimated scope
**S–M, 1 sprint, ±20–30 file.** Tidak ada layar fitur final.

### 4.9 Definition of Done Sprint 1
- Struktur folder dan layer terbentuk.
- App shell berjalan tanpa error analyzer.
- Dio client, token storage, dan envelope adapter teruji.
- Tidak ada perubahan Laravel, database, `.env`, GraphQL, atau FastAPI.
- `docs/progress.md` diperbarui.
- Laporan sprint disampaikan dan approval berikutnya diminta.

---

## 5. Sprint 2–9 — Ringkasan Scope

### Sprint 2 — Design System and UI Components
- Token warna: dark navy, blue-gray card, white/gray text, orange accent.
- Tipografi, spacing, radius, elevation.
- Komponen reusable: button, card, input, chip, empty state, error state, loading, bottom navigation, app bar.
- App shell visual sesuai mockup; belum mengikat data API.

### Sprint 3 — Home and Muscle Features
- Home: hero personal, statistik dari API, akses cepat.
- Peta Tubuh: grid otot; visual body map.
- Daftar gerakan per otot dengan filter Gym/Home.
- Catatan: statistik kalori dan rekomendasi mockup tidak dibuat tanpa approval (D4).

### Sprint 4 — Workout Features
- Detail gerakan: video YouTube, deskripsi, langkah, kesalahan umum.
- Navigasi sebelumnya/berikutnya.
- Keputusan D9 (HTML vs struktur) harus selesai sebelum implementasi konten.

### Sprint 5 — Schedule, FAQ, and Feedback
- Daftar template jadwal.
- Detail template dan subscribe.
- Checklist level `detail_jadwal` + optimistic UI + outbox.
- FAQ dengan pencarian.
- Form saran/kritik dengan validasi dan rate limit.

### Sprint 6 — Laravel Backend and Authentication
- Pasang Sanctum dan migration token.
- Tambahkan `/api/v1` tanpa menghapus `/api`.
- Auth: register, login, forgot password, logout.
- Profil: GET dan DELETE.
- Settings publik.
- Subscribe jadwal dan tabel `langganan_jadwal`.
- Checklist level `detail_jadwal`, `synced_at`, `client_updated_at`.
- Envelope final `{data, meta, message}`.
- Test API.
- Perubahan database dan migration hanya dengan approval eksplisit.

### Sprint 7 — GraphQL Integration
- Menunggu D6.
- Schema, resolver, auth, dan endpoint ditentukan setelah use case disetujui.
- Tidak menduplikasi business logic Laravel.

### Sprint 8 — FastAPI Service and Integration
- Menunggu D7.
- Service independen; akses data melalui REST Laravel kecuali diizinkan lain.
- Tidak ada AI/ML tanpa approval.

### Sprint 9 — Integration, Testing, and Release
- End-to-end test, offline test, error handling.
- Build APK release, signing, package ID final.
- Dokumentasi rilis dan known issues.
- Demonstrasi sesuai kebutuhan project akhir.

---

## 6. Audit Kompatibilitas Package (D1)

**Lingkungan audit:** Flutter 3.24.3, Dart 3.5.3.  
**Metode:** memeriksa metadata `environment.sdk` dan `environment.flutter` pada pub.dev per 9 Desember 2026.  
**Catatan:** resolusi dependency transitif tetap harus diverifikasi dengan `flutter pub get` pada Sprint 1 setelah approval. Tidak ada package yang diinstal pada Sprint 0.

| Package | Versi kandidat kompatibel | Constraint Dart | Constraint Flutter | Catatan |
|---|---|---|---|---|
| `get` | 4.7.3 | `>=2.15.0 <4.0.0` | `>=3.13.0` | GetX stabil; hindari 5.x RC |
| `dio` | 5.11.1 | `>=2.18.0 <4.0.0` | — | Kompatibel |
| `flutter_secure_storage` | 10.3.4 | `>=3.3.0 <4.0.0` | `>=3.19.0` | 11.x memerlukan Dart 3.8+ |
| `connectivity_plus` | 7.3.2 | `>=3.2.0 <4.0.0` | `>=3.7.0` | Kompatibel |
| `shared_preferences` | 2.5.3 | `^3.5.0` | `>=3.24.0` | 2.5.4+ memerlukan Dart 3.9+ |
| `sqflite` | 2.4.1 | `^3.5.0` | `>=3.7.0` | 2.4.2+ memerlukan Dart lebih baru |
| `path_provider` | 2.1.5 | `^3.4.0` | `>=3.22.0` | 2.1.6 memerlukan Dart 3.10+ |
| `cached_network_image` | 3.4.1 | `^3.0.0` | `>=3.10.0` | 4.x memerlukan Dart 3.12+ |
| `youtube_player_flutter` | 9.1.3 | `^3.5.0` | `>=3.24.0` | 10.x+ memerlukan Dart 3.10+ |
| `flutter_html` | 3.0.0 | `>=3.2.0 <4.0.0` | `>=3.0.0` | Hanya jika D9 memilih render HTML |
| `graphql_flutter` | 5.3.0 | `>=3.0.0 <4.0.0` | `>=2.11.0` | Hanya setelah D6 disetujui |
| `flutter_lints` | 5.0.0 | `^3.5.0` | — | Proyek saat ini memakai 4.0.0; upgrade opsional |

**Kesimpulan D1:** Flutter 3.24.3 masih dapat menjalankan stack inti dengan versi package yang dipin. Jangan memakai versi *latest* secara otomatis karena beberapa package sudah memerlukan Dart/Flutter yang lebih baru. Upgrade Flutter hanya dengan approval terpisah.

---

## 7. Dependency dan Gate

```mermaid
flowchart LR
    S0[Sprint 0<br/>Audit & docs] --> S1[Sprint 1<br/>Flutter Foundation]
    S1 --> S2[Sprint 2<br/>Design System]
    S2 --> S3[Sprint 3<br/>Home & Muscle]
    S3 --> S4[Sprint 4<br/>Workout]
    S4 --> S5[Sprint 5<br/>Schedule/FAQ/Feedback]
    S5 --> S6[Sprint 6<br/>Laravel API & Auth]
    S6 --> S9[Sprint 9<br/>Integration & Release]
    S6 -.-> S7[Sprint 7<br/>GraphQL]
    S6 -.-> S8[Sprint 8<br/>FastAPI]
    D6[D6 GraphQL scope] --> S7
    D7[D7 FastAPI use case] --> S8
```

**Gate wajib:**
- Sprint 6 memerlukan izin eksplisit untuk mengubah Laravel dan database.
- Sprint 7 tidak boleh dimulai sebelum D6.
- Sprint 8 tidak boleh dimulai sebelum D7.
- Sprint 9 tidak boleh dimulai sebelum seluruh scope MVP disetujui.

---

## 8. Risk Register

| Risiko | Level | Mitigasi |
|---|---|---|
| Package terbaru tidak kompatibel dengan Flutter 3.24.3 | Tinggi | Pin versi pada tabel audit; verifikasi `pub get` |
| API Laravel berubah saat Sprint 6 | Tinggi | Adapter envelope; dokumentasi kontrak; test kontrak |
| Checklist level hari vs detail | Tinggi | D3 disetujui; implementasi model di Sprint 6 |
| Konten HTML tidak konsisten | Sedang | D9 sebelum Sprint 4 |
| Mockup menambah fitur tanpa BRD | Sedang | D4; review desain setiap sprint |
| GraphQL/FastAPI tanpa use case | Tinggi | Gate approval Sprint 7/8 |
| Tidak ada Git di Flutter | Sedang | Inisialisasi pada Sprint 1 |
| Repo Laravel milik `root` | Sedang | Backend hanya disentuh dengan izin dan hati-hati |
| Offline sync bug | Tinggi | Test queue, retry, konflik LWW |
| APK melebihi 40 MB | Sedang | Optimasi aset pada Sprint 9 |

---

## 9. Definition of Done Global

Sebuah sprint selesai hanya jika:
- Requirement sprint yang disetujui terimplementasi.
- Kode mengikuti `docs/coding-conventions.md`.
- Test relevan lulus dan analyzer bersih.
- Dokumentasi diperbarui, termasuk `docs/progress.md`.
- Tidak ada file di luar scope yang berubah.
- Known issues dicatat.
- Laporan sprint disampaikan.
- Approval untuk sprint berikutnya diminta.
