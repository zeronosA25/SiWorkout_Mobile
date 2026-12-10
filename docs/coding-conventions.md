# Coding Conventions SiWorkout

**Status:** Sprint 0 — berlaku untuk seluruh sprint berikutnya

**Tanggal:** 10 Desember 2026

---

## 1. Prinsip Umum

1. **Konsisten dengan arsitektur.** Ikuti `docs/architecture.md`; jangan membuat layer baru tanpa alasan.
2. **Scope ketat.** Jangan memperbaiki atau merapikan file di luar scope sprint.
3. **Kontrak dulu.** Perubahan API, model data, atau perilaku lintas layer harus dicatat di `docs/api-contract.md` sebelum implementasi.
4. **Tidak ada fitur tanpa requirement.** BRD adalah sumber kebutuhan fungsional (D4).
5. **Tidak ada rahasia di kode.** Token, password, API key, dan kredensial tidak boleh di-commit.
6. **Kode berbahasa Inggris, UI berbahasa Indonesia.** Nama class, variable, function, dan komentar teknis memakai bahasa Inggris; teks yang dilihat pengguna memakai bahasa Indonesia.
7. **Perubahan kecil dan terfokus.** Satu commit/PR sebaiknya menyelesaikan satu hal yang jelas.

---

## 2. Flutter / Dart

### 2.1 Versi dan Dependency

- Flutter **3.24.3** dan Dart **3.5.3** dipertahankan sampai ada approval upgrade (D1).
- Gunakan versi package yang sudah diaudit di `docs/development-roadmap.md`.
- Jangan memakai `latest` tanpa memeriksa constraint `environment.sdk` dan `environment.flutter`.
- Verifikasi dengan `flutter pub get` setelah dependency disetujui; jangan menambah package di luar scope sprint.
- Hindari dependency yang tidak dipakai.

### 2.2 Struktur Folder

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   ├── storage/
│   ├── routing/
│   └── utils/
├── data/
│   ├── models/
│   ├── providers/
│   └── repositories/
├── features/<feature>/
│   ├── controllers/
│   ├── bindings/
│   └── presentation/
│       ├── screens/
│       └── widgets/
└── shared/
    └── widgets/
```

Aturan:
- Satu fitur memiliki controller, binding, dan presentation sendiri.
- Widget yang dipakai lebih dari satu fitur masuk `shared/widgets`.
- Jangan menaruh file fitur di `core`.
- Jangan menaruh logika HTTP di widget.

### 2.3 Penamaan

| Elemen | Gaya | Contoh |
|---|---|---|
| File | `snake_case.dart` | `workout_repository.dart` |
| Class | `PascalCase` | `WorkoutRepository` |
| Variabel/function | `camelCase` | `fetchWorkouts()` |
| Konstanta | `camelCase` atau `lowerCamelCase` | `apiBaseUrl` |
| Controller | akhiran `Controller` | `WorkoutController` |
| Binding | akhiran `Binding` | `WorkoutBinding` |
| Repository | akhiran `Repository` | `WorkoutRepository` |
| Provider | akhiran `Provider`/`DataSource` | `WorkoutRemoteProvider` |
| Model | nama domain | `Workout`, `ChecklistItem` |

### 2.4 GetX

- Gunakan `GetxController` untuk state dan aksi.
- Gunakan `Binding` untuk dependency injection.
- Gunakan `Obx`/`GetBuilder` secara minimal dan terarah.
- Controller tidak boleh memanggil `Dio` langsung; gunakan repository.
- Controller tidak boleh berisi query database.
- Hindari `Get.put` tersebar; daftarkan dependency di binding.
- Route dan middleware didefinisikan di `core/routing`.
- Jangan memakai package Provider/ChangeNotifier; BRD bagian 11 sudah digantikan oleh keputusan `AGENTS.md`.

### 2.5 Model dan Serialization

- Model harus null-safe.
- Sediakan `fromJson` dan `toJson` untuk DTO yang dikirim/diterima API.
- Jangan memakai dynamic tanpa validasi.
- Nama field JSON mengikuti kontrak API (`snake_case`).
- Jangan mengubah model domain hanya untuk menyesuaikan satu widget.
- Untuk data tanggal, simpan sebagai `DateTime` dan format di layer UI.

### 2.6 Network

- Satu instance Dio di `core/network`.
- Interceptor bertanggung jawab untuk:
  - menambahkan token,
  - menangani `401`,
  - logging aman (tanpa token/password),
  - mapping error.
- Semua respons dinormalisasi oleh envelope adapter (D2).
- Timeout harus eksplisit.
- Retry hanya untuk operasi idempoten atau lewat outbox; jangan retry POST secara membabi buta.
- URL gambar dari API harus dipakai apa adanya; jangan menyusun ulang path storage di klien.

### 2.7 Error Handling

- Gunakan tipe error/failure yang konsisten: network, timeout, unauthorized, forbidden, not found, validation, rate limit, server.
- Jangan menampilkan pesan mentah dari server kecuali sudah aman.
- Validation error 422 harus bisa dipetakan per field.
- `401` harus menghapus sesi dan mengarahkan ke login.
- Jangan menelan exception tanpa log yang berguna.

### 2.8 Secure Storage dan Offline

- Token hanya di `flutter_secure_storage`.
- Preferensi non-sensitif boleh di `shared_preferences`.
- Cache dan outbox checklist di `sqflite`.
- Outbox harus persisten dan tidak hilang saat aplikasi ditutup.
- Sinkronisasi checklist memakai `client_updated_at` dan `synced_at` (D3).
- Jangan menyimpan password di perangkat.

### 2.9 UI

- Ikuti identitas visual: dark navy, blue-gray card, teks putih/abu-abu, aksen oranye.
- Gunakan komponen reusable; jangan menduplikasi style.
- Target sentuh minimal 48 dp.
- Desain untuk mode potret dan penggunaan satu tangan.
- Sediakan state loading, empty, error, dan success.
- Jangan membuat fitur mockup yang tidak ada di BRD tanpa approval (D4).

### 2.10 Testing

- Unit test untuk parser, mapper, repository, dan outbox.
- Widget test untuk komponen penting dan app shell.
- Jangan memakai backend nyata dalam unit test; gunakan fake/mock.
- Test harus deterministik.
- Jalankan `flutter analyze` dan `flutter test` sebelum laporan sprint.

---

## 3. Laravel / PHP

### 3.1 Gaya Kode

- Ikuti PSR-12 dan konfigurasi `pint.json`.
- Jalankan `./vendor/bin/pint` sebelum commit (setelah izin backend).
- Gunakan type declaration dan return type.
- Nama class `PascalCase`, method `camelCase`, tabel `snake_case`.
- Gunakan `declare(strict_types=1)` hanya jika konsisten dengan pola proyek; jangan menambahkannya secara massal tanpa kebutuhan.

### 3.2 Controller

- Controller harus tipis.
- Validasi di FormRequest, bukan di controller.
- Business logic kompleks di service class.
- Gunakan API Resource/transformer untuk respons konsisten.
- Jangan mengembalikan model Eloquent mentah jika membocorkan field sensitif.
- Gunakan status code yang tepat.

### 3.3 Database

- Jangan mengubah database atau menjalankan migration tanpa approval eksplisit.
- Migration harus reversible.
- Gunakan foreign key dan unique constraint yang mencerminkan aturan bisnis.
- Untuk checklist, kunci unik target: `(user_id, hari_jadwal_id, detail_jadwal_id)`.
- Jangan menghapus data produksi.
- Jangan melakukan query langsung dari FastAPI tanpa approval.

### 3.4 API

- Gunakan prefix `/api/v1` untuk kontrak baru.
- Pertahankan `/api` selama transisi; jangan menghapus endpoint lama secara mendadak.
- Envelope target: `{data, meta, message}` (Sprint 6).
- Autentikasi API memakai Sanctum.
- Rate limit saran/kritik 3/jam/IP.
- Jangan mencampur logika web session dan API token dalam satu controller tanpa pemisahan yang jelas.
- Semua perubahan kontrak dicatat di `docs/api-contract.md`.

### 3.5 Testing

- Gunakan Pest.
- Test endpoint API: sukses, validasi, unauthorized, not found, rate limit.
- Test business logic subscribe/checklist sync, termasuk konflik LWW.
- Test tidak boleh bergantung pada data produksi.
- Jangan menjalankan migration/test yang menghapus database pengembangan tanpa izin.

---

## 4. GraphQL

- Cakupan dan library menunggu D6.
- Jangan menambah package/schema sebelum disetujui.
- GraphQL harus memakai service/domain Laravel yang sama; jangan menduplikasi business logic.
- Naming schema mengikuti domain Laravel.
- Autentikasi dan otorisasi mengikuti aturan Laravel.
- Jangan mengekspos field sensitif.
- Kontrak GraphQL dicatat di `docs/api-contract.md` setelah disetujui.

---

## 5. FastAPI

- Use case menunggu D7; jangan mengimplementasikan fitur bisnis.
- Service harus independen.
- Akses data melalui REST Laravel, bukan database langsung, kecuali disetujui.
- Gunakan autentikasi service yang disepakati.
- Terapkan timeout, retry, dan idempotency pada integrasi.
- Jangan menambahkan AI/ML tanpa approval.
- Gaya kode Python mengikuti PEP 8 dan tooling yang disepakati saat Sprint 8.

---

## 6. Git

### 6.1 Branch

- `main` adalah branch stabil.
- Fitur: `feature/<nama-singkat>`.
- Perbaikan: `fix/<nama-singkat>`.
- Dokumentasi: `docs/<nama-singkat>`.

### 6.2 Commit

Gunakan Conventional Commits:

```text
feat(flutter): add dio client and envelope adapter
fix(api): handle checklist last-write-wins conflict
docs(sprint-0): add architecture and api contract
test(flutter): cover token storage failure
```

Aturan:
- Commit kecil dan fokus.
- Jangan commit `.env`, token, password, atau file build.
- Jangan commit file sampingan OS/IDE yang tidak relevan.

### 6.3 Review

- Periksa diff sebelum commit.
- Jangan mencampur refactor besar dengan fitur.
- Jangan mengubah file di luar scope sprint.

---

## 7. Dokumentasi

- `docs/progress.md` diperbarui setiap checkpoint.
- Keputusan baru dicatat di progress dan, jika arsitektural, di architecture.
- Perubahan API dicatat di api-contract.
- Perubahan konvensi dicatat di dokumen ini.
- Gunakan bahasa Indonesia untuk dokumen proyek; istilah teknis boleh tetap Inggris.
- Sertakan tanggal dan status pada keputusan.

---

## 8. Definition of Done Teknis

- `flutter analyze` bersih (atau error yang ada sudah dijelaskan).
- `flutter test` lulus.
- Test Laravel relevan lulus (untuk sprint backend).
- Tidak ada secret di diff.
- Tidak ada file di luar scope.
- Dokumentasi diperbarui.
- Known issues dicatat.
