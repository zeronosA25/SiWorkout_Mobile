# Arsitektur SiWorkout Mobile

**Status:** Sprint 0 — Project Audit and Planning (revisi 10 Desember 2026)

**Tanggal audit:** 9 Desember 2026

**Sumber kebutuhan:** BRD Mobile (`M-01`–`M-35`), PRD Web v1.2 bagian 7.17, mockup SiWorkout, dan `AGENTS.md`

**Keputusan yang sudah disetujui:** D1–D5

**Keputusan yang masih terbuka:** D6–D8

---

## 1. Tujuan Dokumen

Dokumen ini menjelaskan arsitektur sistem SiWorkout Mobile pada kondisi saat ini dan target arsitektur yang akan dibangun bertahap sesuai roadmap sprint. Dokumen ini menjadi acuan agar:

- Flutter tidak menduplikasi business logic Laravel.
- Laravel tetap menjadi *single source of truth*.
- REST API menjadi jalur komunikasi utama aplikasi mobile.
- GraphQL dan FastAPI diintegrasikan tanpa saling menduplikasi tanggung jawab.
- Pekerjaan offline, autentikasi, dan sinkronisasi checklist memiliki batas tanggung jawab yang jelas.

Dokumen ini **bukan** spesifikasi implementasi Sprint 1. Implementasi baru dimulai setelah approval terpisah.

---

## 2. Prinsip Arsitektur

1. **Laravel adalah sumber kebenaran data.** Seluruh data utama (otot, gerakan, jadwal, FAQ, pengguna, checklist, saran) berada di Laravel dan database relasionalnya.
2. **Flutter adalah klien.** Flutter tidak memiliki database sumber kebenaran; perangkat hanya menyimpan cache, preferensi, token, dan antrean sinkronisasi.
3. **REST API adalah kontrak mobile.** BRD mobile mewajibkan REST API. GraphQL tidak menggantikan REST untuk aplikasi mobile tanpa keputusan pemilik proyek.
4. **GraphQL bersifat komplementer.** GraphQL wajib terintegrasi di Laravel, tetapi konsumen dan cakupannya belum diputuskan (D6). GraphQL tidak boleh menduplikasi business logic Laravel.
5. **FastAPI adalah service independen.** Fungsi bisnisnya belum ditentukan (D7). FastAPI tidak boleh mengakses database Laravel secara langsung tanpa approval, dan tidak boleh menduplikasi tanggung jawab Laravel.
6. **Offline-first untuk data yang tepat.** Katalog, detail gerakan, FAQ, dan jadwal boleh di-cache. Checklist memakai optimistic UI + outbox + sinkronisasi.
7. **Keamanan token.** Token disimpan di `flutter_secure_storage`, bukan di preferences biasa. Password tidak pernah disimpan di perangkat.
8. **Approval mode.** Setiap sprint berhenti pada checkpoint persetujuan sebelum implementasi berikutnya.

---

## 3. Konteks Sistem

```mermaid
flowchart LR
    U[Pengguna Mobile] --> F[Aplikasi Flutter]
    A[Admin] --> W[Dashboard Web Filament]
    F -->|HTTPS / REST /api atau /api/v1| N[Nginx]
    W --> N
    N --> L[Laravel 12]
    L --> DB[(MariaDB)]
    L --> S[Storage Gambar]
    L --> M[SMTP / Mail]
    L -.->|GraphQL /graphql - scope TBD| G[GraphQL Layer di Laravel]
    L <-->|REST service - use case TBD| P[FastAPI Service]
    P -.->|Dilarang akses DB langsung tanpa approval| DB
```

### Aktor

| Aktor | Kanal | Tanggung jawab |
|---|---|---|
| Pelanggan / Trainee | Aplikasi Flutter | Melihat katalog, detail gerakan, jadwal, checklist, FAQ, saran, profil |
| Admin | Dashboard web Filament | Mengelola konten, jadwal, FAQ, saran, pengaturan website |
| Dosen / Penguji | Demonstrasi APK | Menilai kesesuaian dengan BRD |

---

## 4. Komponen Sistem

### 4.1 Aplikasi Flutter

**Stack yang disetujui:**

- Flutter 3.24.3 / Dart 3.5.3 (D1: dipertahankan untuk sementara).
- GetX untuk state management, dependency injection, dan navigasi.
- Dio untuk REST API.
- GraphQL client disiapkan hanya setelah cakupan GraphQL disetujui (D6).
- `flutter_secure_storage` untuk token.
- `sqflite`/`shared_preferences` untuk cache dan antrean offline.
- `connectivity_plus` untuk status koneksi.
- `cached_network_image` untuk gambar.
- `youtube_player_flutter` untuk pemutar video.

**Struktur target (feature-first):**

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/          # base URL, environment, feature flags
│   ├── constants/       # konstanta aplikasi
│   ├── errors/          # exception, failure, error mapper
│   ├── network/         # Dio client, interceptor, envelope adapter
│   ├── storage/         # secure storage, preferences, database helper
│   ├── routing/         # GetX routes, auth guard
│   └── utils/           # helper umum
├── data/
│   ├── models/          # DTO dan model data
│   ├── providers/       # remote dan local data source
│   └── repositories/    # kontrak dan implementasi repository
├── features/
│   ├── auth/
│   ├── home/
│   ├── muscles/
│   ├── workouts/
│   ├── schedules/
│   ├── faq/
│   └── profile/
│       ├── controllers/ # GetX controller
│       ├── bindings/    # GetX binding
│       └── presentation/ # screens dan widgets
└── shared/
    └── widgets/         # widget lintas fitur
```

**Aturan layer:**

| Layer | Boleh tahu | Tidak boleh |
|---|---|---|
| Presentation | Controller, model tampilan | Memanggil Dio langsung |
| Controller (GetX) | Repository, state | Mengandung query database/HTTP mentah |
| Repository | Provider remote/local | Mengandung detail widget |
| Provider remote | Dio, envelope adapter | Mengandung aturan bisnis produk |

**Catatan implementasi Sprint 4:**

- Detail gerakan memakai route `/latihan/gerakan/:slug/detail` dengan query opsional `tipe=gym|home`.
- Navigasi sebelumnya/berikutnya memakai `Get.offNamed` agar route detail tidak menumpuk dan URL selalu mencerminkan slug aktif.
- Controller detail diberi tag slug; layar menangkap slug sekali di `initState` agar route pengganti tidak memakai controller lama.
- Player YouTube dibuat hanya untuk platform Android/iOS dan `videoId` valid; controller di-dispose saat widget berubah atau dilepas. Web menampilkan poster.
- Konten HTML dirender `AppRichContent`, bukan WebView; tidak ada eksekusi JavaScript, pemuatan gambar, atau navigasi tautan.
| Provider local | SQLite/preferences/secure storage | Mengandung aturan bisnis produk |

**Catatan konflik dokumen:** BRD bagian 11 menyebut `provider/ChangeNotifier`, sedangkan `AGENTS.md` mewajibkan GetX. Proyek mengikuti `AGENTS.md`; istilah “provider” dalam struktur di atas berarti *data provider* (remote/local), bukan package Provider.

### 4.2 Laravel

**Stack:** Laravel 12, PHP 8.3, Filament 3, Livewire 3, MariaDB, Breeze, Spatie Permission/ActivityLog.

**Tanggung jawab:**

- Autentikasi dan otorisasi web/API.
- Business logic konten dan jadwal.
- REST API utama.
- Integrasi GraphQL (scope TBD).
- Pengelolaan database dan storage.
- Pengiriman email pengingat.
- Rate limiting saran/kritik.

**Kondisi REST API saat ini:**

- 7 endpoint di `/api`, bukan `/api/v1`.
- Belum memakai Sanctum.
- Belum ada endpoint auth, profil, checklist, subscribe, settings, device token.
- Response memakai `{success, data}`.
- Beberapa field konten masih berupa HTML mentah.

Penyelarasan API dilakukan pada Sprint 6, bukan pada Sprint 1.

### 4.3 GraphQL

- Wajib terintegrasi di Laravel.
- Belum ada package, schema, resolver, atau route GraphQL.
- BRD/PRD tidak mendefinisikan kebutuhan GraphQL.
- Cakupan, konsumen, autentikasi, dan library belum diputuskan (D6).
- Prinsip: GraphQL memanggil service/domain Laravel yang sama; tidak menulis query bisnis duplikat.
- Endpoint dan schema belum menjadi kontrak final.

### 4.4 FastAPI

- Wajib ada sebagai service Python independen.
- Tidak ditemukan implementasi di Flutter maupun Laravel.
- Tidak ada use case di BRD/PRD.
- Fungsi bisnis tidak ditentukan dalam dokumen ini (D7).
- Pola integrasi yang perlu diputuskan: arah komunikasi, autentikasi service, akses data melalui REST Laravel, timeout/retry/idempotency, dan deployment.
- Sprint 8 tetap *blocked* sampai use case disetujui.

---

## 5. Alur Data

### 5.1 Pembacaan katalog online

```mermaid
sequenceDiagram
    participant UI as Flutter UI
    participant C as GetX Controller
    participant R as Repository
    participant D as Dio
    participant L as Laravel REST API
    participant DB as MariaDB
    UI->>C: aksi pengguna
    C->>R: getMuscles()
    R->>D: GET /api/muscles
    D->>L: HTTP + token (jika ada)
    L->>DB: query
    DB-->>L: data
    L-->>D: {success, data} atau {data, meta, message}
    D-->>R: respons mentah
    R->>R: envelope adapter + mapping model
    R-->>C: List<Muscle>
    C-->>UI: state berubah (Obx)
```

### 5.2 Autentikasi

Target Sprint 6:

1. Flutter mengirim `POST /api/v1/auth/login`.
2. Laravel memvalidasi kredensial dan menerbitkan Sanctum token.
3. Flutter menyimpan token di `flutter_secure_storage`.
4. Dio interceptor menambahkan `Authorization: Bearer <token>`.
5. Jika server mengembalikan `401`, Flutter menghapus sesi dan mengarahkan ke login tanpa menghapus antrean checklist.

Sampai Sprint 6 selesai, foundation Flutter hanya menyiapkan antarmuka dan adapter; tidak ada autentikasi nyata.

### 5.3 Checklist offline dan sinkronisasi

```mermaid
sequenceDiagram
    participant UI as Checklist UI
    participant C as Checklist Controller
    participant LQ as Local Queue
    participant API as Laravel /checklists/sync
    UI->>C: centang/uncheck
    C->>C: optimistic update
    C->>LQ: simpan item + client_updated_at
    alt koneksi tersedia
        LQ->>API: POST batch item
        API->>API: last-write-wins per user+hari+detail
        API-->>LQ: status server + synced_at
        LQ->>LQ: hapus item yang sudah tersinkron
    else offline
        LQ-->>C: tetap antre
    end
```

**Aturan sinkronisasi (D3):**

- Granularitas: `detail_jadwal`.
- Kunci konflik: `(user_id, hari_jadwal_id, detail_jadwal_id)`.
- Pemenang: `client_updated_at` terbaru (*last-write-wins*).
- `synced_at` diisi server setelah item diterima.
- Status checklist tidak membatasi akses ke hari lain.

### 5.4 Cache

- Cache katalog, detail gerakan, FAQ, dan jadwal memiliki masa berlaku.
- Data cache dipakai saat jaringan tidak tersedia.
- Cache bukan sumber kebenaran; data server tetap menang saat berhasil dimuat.
- Token tidak disimpan di cache biasa.

---

## 6. Kontrak dan Kompatibilitas

### 6.1 Base URL (D5)

- Configurable melalui `--dart-define=API_BASE_URL=...`.
- Default development: `/api` (endpoint Laravel saat ini).
- Target: `/api/v1` setelah Sprint 6.
- Contoh emulator Android: `http://10.0.2.2:8000/api`.
- Contoh environment web/dev: `https://simpleworkout.test/api`.

### 6.2 Envelope adapter (D2)

Flutter harus menormalkan dua bentuk respons:

```json
{ "success": true, "data": {} }
```

```json
{ "data": {}, "meta": { "page": 1, "per_page": 20, "total": 120 }, "message": "OK" }
```

Adapter berada di `core/network`; layer repository tidak boleh bergantung pada bentuk mentah respons. Penyelarasan envelope Laravel dilakukan pada Sprint 6.

### 6.3 Versi API

- Endpoint lama tetap dipertahankan selama masa transisi.
- `/api/v1` ditambahkan pada Sprint 6 tanpa menghapus `/api` secara langsung.
- Mobile cukup mengubah konfigurasi base URL.
- Perubahan kontrak harus dicatat di `docs/api-contract.md`.

---

## 7. Keamanan

| Aspek | Ketentuan |
|---|---|
| Transport | HTTPS di semua environment non-lokal |
| Token | Sanctum Bearer token; disimpan di secure storage; dihapus saat logout |
| Password | Tidak disimpan di perangkat; hanya dikirim pada login/registrasi |
| Otorisasi | Endpoint data pengguna wajib token; admin tetap melalui Filament |
| Rate limit | Saran/kritik 3 kali/jam/IP |
| Logging | Jangan mencatat token, password, atau data sensitif |
| FastAPI | Tidak boleh akses database Laravel langsung tanpa approval |
| GraphQL | Autentikasi dan otorisasi harus mengikuti aturan Laravel |

---

## 8. Non-Functional Requirements

| Aspek | Target |
|---|---|
| Cold start | Maksimal 3 detik pada perangkat kelas menengah |
| Daftar otot/gerakan | Maksimal 2 detik pada jaringan 3G |
| API response | P95 maksimal 500 ms (target PRD web) |
| Offline | Cache tersedia; antrean checklist persisten |
| Kompatibilitas | Android 8.0+ dan iOS 14+; mode potret |
| Ukuran APK | Maksimal 40 MB |
| Aksesibilitas | Target sentuh minimal 48 dp; navigasi utama maksimal dua ketukan dari Beranda |
| Ketersediaan | API 24/7; aplikasi menampilkan cache dan pesan jelas saat API gagal |

---

## 9. Environment dan Konfigurasi

| Environment | Base URL | Catatan |
|---|---|---|
| Android emulator | `http://10.0.2.2:8000/api` | Default dev yang disarankan |
| Device fisik | URL host Laravel di jaringan lokal | Perlu konfigurasi manual |
| Web/dev domain | `https://simpleworkout.test/api` | Mengikuti APP_URL Laravel |
| Target | `/api/v1` | Setelah Sprint 6 |

Konfigurasi tidak boleh ditanam sebagai konstanta yang tersebar. Semua akses base URL melalui `core/config`.

---

## 10. Keputusan dan Item Terbuka

| ID | Keputusan | Status |
|---|---|---|
| D1 | Pertahankan Flutter 3.24.3; audit package sebelum upgrade | Disetujui |
| D2 | Adapter Flutter untuk envelope; Laravel diselaraskan Sprint 6 | Disetujui |
| D3 | Checklist level `detail_jadwal` dengan `client_updated_at` dan `synced_at` | Disetujui |
| D4 | BRD sumber kebutuhan; mockup acuan visual; fitur mockup tanpa BRD tidak dibuat tanpa approval | Disetujui |
| D5 | Base URL configurable; default `/api`, siap `/api/v1` | Disetujui |
| D6 | GraphQL: konsumen, scope, auth, library | Ditunda |
| D7 | FastAPI: use case dan arah integrasi | Ditunda |
| D8 | Mekanisme cek versi minimum aplikasi | Ditunda — belum diputuskan; tidak diimplementasikan pada Sprint 1; harus diputuskan sebelum fitur version check dibuat; tidak ada endpoint/konfigurasi final yang ditetapkan |
| D9 | Representasi konten HTML (`guide`, `common_mistakes`) | **Diputuskan (Sprint 4):** `flutter_html 3.0.0-beta.2`, denylist tag berbahaya, tautan nonaktif, tag tak dikenal fail-safe |

---

## 11. Risiko Arsitektur

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Flutter 3.24.3 tertinggal dari package terbaru | Dependency tidak bisa di-upgrade | Pin versi kompatibel; audit sebelum menambah package |
| API Laravel belum `/api/v1` dan belum Sanctum | Auth/checklist belum bisa diintegrasikan | Adapter + base URL configurable; Sprint 6 |
| Checklist backend level hari | Tidak sesuai BRD/mockup | Perluas model ke `detail_jadwal` pada Sprint 6 |
| HTML mentah dari API | Flutter perlu renderer atau transformasi | D9 final: `AppRichContent` menghapus script/style, melarang media/iframe/gambar, dan menonaktifkan tautan |
| GraphQL/FastAPI tanpa use case | Pekerjaan berisiko mengarang fitur | Gate approval Sprint 7/8 |
| Git belum di-commit setelah audit/revisi | Perubahan sulit dilacak | Repo Git sudah ada (`main`); commit Sprint 0 menunggu review |
| Laravel dimiliki `root` | Sulit diubah dari user biasa | Backend hanya disentuh pada sprint backend dengan izin |
