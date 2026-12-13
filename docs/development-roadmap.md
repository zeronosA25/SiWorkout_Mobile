# Development Roadmap SiWorkout Mobile

**Status:** Sprint 0 selesai (audit + dokumentasi); revisi 10 Desember 2026

**Tanggal audit:** 9 Desember 2026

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
| 1 | Flutter Foundation | Fondasi wajib F1–F8, GetX, Dio, secure storage, envelope adapter, routing, test dasar; scaffold opsional terukur | Approval terpisah |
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

Sprint 1 dibagi menjadi tiga kategori agar scope terukur dan tidak melebar.

**A. Fondasi wajib — harus selesai agar Sprint 1 dinyatakan selesai:**
- Struktur layer `core`, `data`, `features`, `shared`.
- GetX untuk bootstrap, DI, dan routing.
- Dio client + auth interceptor + safe logging.
- Envelope adapter untuk format lama dan target.
- Error mapper.
- Secure token storage.
- Konfigurasi base URL via `--dart-define`.
- App shell dan halaman placeholder.
- Unit test foundation.
- Update `docs/progress.md`.

**B. Scaffold opsional — boleh ditunda tanpa menggagalkan Sprint 1:**
- DTO model awal.
- Repository/provider interface.
- Binding/controller placeholder per fitur.
- Helper SQLite/outbox.
- Connectivity listener/cache policy interface.

**C. Ditunda — tidak boleh dikerjakan pada Sprint 1:**
- Design system dan komponen UI final (Sprint 2).
- Layar Home, Peta Tubuh, Workout, Jadwal, FAQ, Profil (Sprint 3–5).
- Integrasi API nyata dan autentikasi (Sprint 6).
- Offline sync penuh (Sprint 5–6).
- Version check/minimum app version (D8, mekanisme belum diputuskan).
- GraphQL client/schema (D6, Sprint 7).
- FastAPI (D7, Sprint 8).
- Perubahan Laravel, database, atau `.env`.

**Teknologi wajib tidak dikurangi.** GetX, Dio, `flutter_secure_storage`, GraphQL client, Laravel, REST API, GraphQL, dan FastAPI tetap menjadi bagian proyek. Sprint 1 hanya menempatkan fondasi Flutter; GraphQL dan FastAPI tetap berada di Sprint 7 dan 8 sesuai gate keputusan.

### 4.3 Tasks dan subtasks

**Arti estimasi:** S = perubahan kecil (≤2 file inti + 1 test), M = perubahan sedang (3–6 file + 1–2 test). Estimasi bukan janji waktu.

| ID | Subtask | Kategori | Output | Acceptance criteria | Estimasi |
|---|---|---|---|---|---|
| F1 | Struktur proyek dan hygiene | Wajib | Folder layer, metadata, `.gitignore` | Struktur sesuai architecture; tidak ada file sampingan; analyzer baseline dicatat | S |
| F2 | Config dan base URL | Wajib | `core/config` | Base URL hanya dari `--dart-define`/satu sumber; default `/api`; tidak ada URL hardcode tersebar | S |
| F3 | Dio client dan interceptor | Wajib | `core/network` | Timeout eksplisit; token interceptor; logging tidak mencetak token/password | M |
| F4 | Envelope adapter dan error mapper | Wajib | `core/network`, `core/errors` | Test untuk `{success,data}` dan `{data,meta,message}`; mapping 401/422/429/5xx | M |
| F5 | Secure token storage | Wajib | `core/storage` | Read/write/delete token; test dengan mock; tidak memakai preferences biasa | S |
| F6 | GetX bootstrap, routing, auth guard | Wajib | `app.dart`, `core/routing` | App boots; route guard dan redirect 401 tersedia sebagai scaffold; outbox tidak dihapus saat 401 | M |
| F7 | App shell dan placeholder | Wajib | Halaman placeholder | App shell tampil; tidak ada layar fitur final/desain final | S |
| F8 | Test foundation dan dokumentasi | Wajib | Test + `docs/progress.md` | `flutter analyze` bersih; `flutter test` lulus; progress diperbarui | S |
| O1 | DTO model awal | Opsional | `data/models` | Model null-safe; `fromJson`/`toJson` untuk sampel kontrak | M |
| O2 | Repository/provider interface | Opsional | `data/providers`, `data/repositories` | Interface compile; tidak ada pemanggilan Dio dari controller | M |
| O3 | Binding/controller placeholder | Opsional | `features/*/bindings`, `features/*/controllers` | DI berjalan; tidak ada business logic final | S |
| O4 | Helper SQLite/outbox | Opsional | `core/storage/database_helper.dart` | Schema helper dan test dasar; belum sync penuh | M |
| O5 | Connectivity/cache policy | Opsional | `core/network`/`core/storage` | Listener koneksi dan interface cache policy tersedia | S |

### 4.4 Files yang diperkirakan dibuat/diubah

**Wajib:**
- `pubspec.yaml` (hanya dependency inti yang disetujui)
- `lib/main.dart`
- `lib/app.dart`
- `lib/core/config/**`
- `lib/core/network/**`
- `lib/core/errors/**`
- `lib/core/storage/secure_storage.dart`
- `lib/core/routing/**`
- `test/core/**`
- `docs/progress.md`

**Opsional (hanya jika F1–F8 selesai):**
- `lib/data/models/**`
- `lib/data/providers/**`
- `lib/data/repositories/**`
- `lib/features/**/bindings/**`
- `lib/features/**/controllers/**`
- `lib/core/storage/database_helper.dart`
- `lib/core/network/connectivity/**`

**Tidak dibuat pada Sprint 1:** layar fitur, komponen design system final, schema GraphQL, service FastAPI.

### 4.5 Dependencies

- D1: Flutter 3.24.3 dipertahankan; paket memakai versi hasil audit.
- D2: adapter Flutter untuk envelope.
- D5: base URL configurable, default `/api`.
- Approval daftar package inti sebelum `flutter pub get`.
- Verifikasi repo Git (sudah ada pada branch `main`); commit Sprint 0 menunggu review.
- D8 **tidak diperlukan** pada Sprint 1 karena version check tidak termasuk scope.
- Backend tidak diperlukan untuk fondasi; test memakai fake/mock.

**Kandidat package inti Sprint 1:** `get`, `dio`, `flutter_secure_storage`.
**Kandidat scaffold opsional:** `shared_preferences`, `sqflite`, `path_provider`, `connectivity_plus`.
**Ditunda ke sprint fitur:** `cached_network_image`, `youtube_player_flutter`, `flutter_html`.
**Status Sprint 4:** `youtube_player_flutter 9.1.2` dan `flutter_html 3.0.0-beta.2` sudah dipakai; `cached_network_image` belum ditambahkan.
**Ditunda sampai D6:** `graphql_flutter`.

### 4.6 Technical approach
- Feature-first, bukan layer-first global.
- Controller GetX tidak memanggil Dio langsung.
- Repository menjadi satu pintu akses data.
- Token hanya di secure storage.
- Error dipetakan ke tipe yang bisa ditampilkan UI.
- Tidak ada business logic di widget.
- Tidak ada version check pada Sprint 1.

### 4.7 Testing plan
- `flutter analyze`.
- `flutter test`.
- Test unit: envelope adapter, error mapper, secure token storage.
- Smoke test app shell.
- Test route guard/401 scaffold tanpa backend nyata.
- Tidak membutuhkan Laravel, database, atau GraphQL/FastAPI.

### 4.8 Estimated scope
**M, 1 sprint.**
- Wajib: ±18–22 file.
- Opsional: ±4–8 file tambahan, tidak menghambat Definition of Done.
- Total maksimum: ±22–30 file.
- Tidak ada layar fitur final.

### 4.9 Definition of Done Sprint 1
- F1–F8 selesai dan acceptance criteria terpenuhi.
- App shell berjalan tanpa error analyzer.
- Dio client, token storage, envelope adapter, dan error mapper teruji.
- Route guard/401 scaffold tersedia; outbox tidak dihapus saat 401.
- Tidak ada version check (D8).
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

### Sprint 4 — Workout Features (selesai)
- Detail gerakan: video YouTube, deskripsi, langkah, kesalahan umum.
- Renderer HTML aman (`flutter_html 3.0.0-beta.2`); script/style dibuang, media/iframe/gambar dilarang, tautan nonaktif.
- Video Android/iOS dengan `youtube_player_flutter 9.1.2`; web poster-only; controller player di-dispose.
- Navigasi sebelumnya/berikutnya mengikuti filter Gym/Home aktif dan mengganti route detail (tanpa menumpuk).
- Route detail `/latihan/gerakan/:slug/detail` terproteksi; query `tipe=gym|home` opsional.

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
| `youtube_player_flutter` | 9.1.2 | `^3.5.0` | `>=3.24.0` | 9.1.3 memakai `Color.withValues` yang tidak ada di Flutter 3.24.3; 10.x+ memerlukan Dart 3.10+ |
| `flutter_html` | 3.0.0-beta.2 | `>=3.2.0 <4.0.0` | `>=3.0.0` | 3.0.0 membutuhkan `collection ^1.19.0`, sedangkan Flutter 3.24.3 mem-pin `1.18.0`; beta.2 resolve dan dipakai Sprint 4 |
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
- Fitur version check/minimum app version tidak boleh diimplementasikan sebelum D8; mekanismenya belum diputuskan dan tidak ada endpoint/konfigurasi final.
- Sprint 9 tidak boleh dimulai sebelum seluruh scope MVP disetujui.

---

## 8. Risk Register

| Risiko | Level | Mitigasi |
|---|---|---|
| Package terbaru tidak kompatibel dengan Flutter 3.24.3 | Tinggi | Pin versi pada tabel audit; verifikasi `pub get` |
| API Laravel berubah saat Sprint 6 | Tinggi | Adapter envelope; dokumentasi kontrak; test kontrak |
| Checklist level hari vs detail | Tinggi | D3 disetujui; implementasi model di Sprint 6 |
| Konten HTML tidak konsisten | Sedang | D9 final: `AppRichContent` sanitasi script/style + denylist tag; tag tak dikenal fail-safe |
| Mockup menambah fitur tanpa BRD | Sedang | D4; review desain setiap sprint |
| GraphQL/FastAPI tanpa use case | Tinggi | Gate approval Sprint 7/8 |
| Git belum di-commit setelah audit/revisi | Sedang | Repo sudah ada (`main`); commit Sprint 0 menunggu review |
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
