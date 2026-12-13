# Progress SiWorkout Mobile

**Terakhir diperbarui:** 13 Desember 2026

**Sprint aktif:** Sprint 4 — Workout Features (menunggu review)

**Status:** Sprint 1–3 selesai. **Sprint 4 S4-1–S4-8 selesai**: detail gerakan, renderer HTML aman, player YouTube dengan lifecycle benar, navigasi sebelumnya/berikutnya berbasis filter, routing detail terproteksi, 231 test lulus, analyzer bersih, dan build web berhasil. **Sprint 5 belum dimulai.**

---

## 1. Status Sprint

| Sprint | Status | Catatan |
|---|---|---|
| Sprint 0 — Project Audit and Planning | **Selesai; disetujui** | Audit read-only + 5 dokumen + revisi konsistensi |
| Sprint 1 — Flutter Foundation | **Selesai; dilanjutkan ke Sprint 2** | 63 test lulus, analyzer bersih, Gradle wrapper 8.5, ownership cache benar; build APK gagal di `jlink` JDK 21 (known issue) |
| Sprint 2 — Design System and UI Components | **S2-1–S2-7 selesai; disetujui dan di-commit** | 92 test lulus, analyzer bersih, build web berhasil; commit `babe0bd sprint 2 berhasil` |
| Sprint 3 — Home and Muscle Features | **S3-1–S3-7 selesai; di-commit** | 158 test lulus, analyzer bersih, build web berhasil; commit `3655784 Menyelesaikan Sprint 3` |
| Sprint 4 — Workout Features | **S4-1–S4-8 selesai; menunggu review** | 231 test lulus, analyzer bersih, build web berhasil; detail gerakan + HTML aman + video + navigasi filter |
| Sprint 5–9 | Belum dimulai | Mengikuti roadmap |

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
- [x] Review dan approval pemilik proyek untuk revisi Sprint 0
- [x] Approval terpisah untuk Sprint 1 (fokus F1–F8)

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
| D9 | Representasi HTML `guide`/`common_mistakes` | **Diputuskan (Sprint 4)** | `flutter_html 3.0.0-beta.2`, sanitasi script/style, denylist media, tautan nonaktif |

### 5.1 Keputusan implementasi Sprint 1 (disetujui)

| Keputusan | Isi |
|---|---|
| Versi secure storage | `flutter_secure_storage` **9.2.4**; 10.3.4 menuntut `compileSdk 36`/`minSdk 23` sehingga butuh upgrade toolchain |
| Lint | `flutter_lints` tetap `^4.0.0`; upgrade lint ditunda |
| `cupertino_icons` | Dihapus dari dependency (keputusan A3); menimbulkan warning font pada build web |
| Toolchain Android | Flutter 3.24.3, AGP 8.1.0, Kotlin 1.8.22, Java 21 dipertahankan; Gradle wrapper **8.5** setelah remediasi 12 Desember 2026 |

---

## 6. Audit Kompatibilitas Package (Ringkas)

Lingkungan: Flutter 3.24.3 / Dart 3.5.3. Detail lengkap ada di `docs/development-roadmap.md`.

| Package | Versi kandidat | Catatan |
|---|---|---|
| `get` | 4.7.3 | **Diinstal Sprint 1**; hindari 5.x RC |
| `dio` | 5.11.1 | **Diinstal Sprint 1**; kompatibel |
| `flutter_secure_storage` | 9.2.4 | **Diinstal Sprint 1**; 10.3.4 butuh `compileSdk 36` + `minSdk 23` sehingga menuntut upgrade toolchain |
| `connectivity_plus` | 7.3.2 | Kompatibel |
| `shared_preferences` | 2.5.3 | 2.5.4+ butuh Dart 3.9+ |
| `sqflite` | 2.4.1 | 2.4.2+ butuh Dart lebih baru |
| `path_provider` | 2.1.5 | 2.1.6 butuh Dart 3.10+ |
| `cached_network_image` | 3.4.1 | 4.x butuh Dart 3.12+ |
| `youtube_player_flutter` | 9.1.2 | **Diinstal Sprint 4**; 9.1.3 gagal compile (`Color.withValues`), 10.x+ butuh Dart 3.10+ |
| `flutter_html` | 3.0.0-beta.2 | **Diinstal Sprint 4**; 3.0.0 menuntut `collection ^1.19.0` yang bentrok dengan Flutter 3.24.3 |
| `graphql_flutter` | 5.3.0 | Hanya setelah D6 |

**Catatan:** `get`, `dio`, dan `flutter_secure_storage` diinstal pada Sprint 1; `flutter_html` dan `youtube_player_flutter` diinstal pada Sprint 4. Semua resolusi dependency berhasil tanpa upgrade Flutter. Package scaffold opsional (O1–O5) belum diinstal.

---

## 7. Blocker dan Item Terbuka

| Item | Status | Dibutuhkan untuk |
|---|---|---|
| API `/api/v1` + Sanctum | Belum ada | Sprint 6, auth mobile |
| Checklist level detail | Belum ada di backend | Sprint 5/6 |
| Subscribe + `langganan_jadwal` | Belum ada | Sprint 5/6 |
| Settings publik | Belum ada | Sprint 6 |
| `image` gerakan absolut di `/api/muscles/{slug}` | Masih relatif/null | Sprint 6; sementara placeholder |
| D6 GraphQL | Ditunda | Sprint 7 |
| D7 FastAPI | Ditunda | Sprint 8 |
| D8 versi minimum | Ditunda; mekanisme belum diputuskan | Tidak diimplementasikan pada Sprint 1; perlu keputusan sebelum fitur version check |
| D9 HTML | **Selesai** — `flutter_html 3.0.0-beta.2` | Sprint 4 |
| Git Flutter | Sudah ada (branch `main`); perubahan Sprint 1 belum di-commit | Commit Sprint 1 menunggu review |
| Gradle wrapper Android | **Selesai** — diturunkan ke `8.5`; error `groovy.xml.QName` tidak lagi muncul | Build Android |
| Cache Gradle `android/.gradle` | **Selesai** — sudah `aditzero:aditzero`; tidak ada entri milik user/grup lain | Build APK |
| Build APK Android | **Gagal** — `:path_provider_android:compileDebugJavaWithJavac` gagal karena `jlink` JDK 21 (`ModuleTarget is malformed: platformString missing delimiter: android`) | Perlu keputusan terpisah; toolchain tidak diubah |
| Backend root ownership | Perlu izin | Sprint 6 |

---

## 8. Hasil Sprint 1 — Flutter Foundation

**Status:** F1–F8 selesai dan diuji; menunggu review pemilik proyek.

### 8.1 Status subtugas

| ID | Subtask | Status |
|---|---|---|
| F1 | Struktur proyek dan hygiene | Selesai |
| F2 | Config dan base URL | Selesai |
| F3 | Dio client dan interceptor | Selesai |
| F4 | Envelope adapter dan error mapper | Selesai |
| F5 | Secure token storage | Selesai |
| F6 | GetX bootstrap, routing, auth guard/401 | Selesai |
| F7 | App shell dan placeholder | Selesai |
| F8 | Test foundation dan dokumentasi | Selesai |

O1–O5 (DTO, repository/provider, binding/controller, SQLite/outbox, connectivity/cache) **tidak dikerjakan** sesuai approval.

### 8.2 File dibuat

| File | Fungsi |
|---|---|
| `lib/app.dart` | Root `GetMaterialApp`, tema sementara, initial route |
| `lib/core/config/app_config.dart` | Base URL `--dart-define`, timeout |
| `lib/core/errors/app_exception.dart` | `ErrorKind` dan pesan aman |
| `lib/core/errors/error_mapper.dart` | Mapping status HTTP dan error transport |
| `lib/core/network/api_client.dart` | Instance Dio tunggal + request ter-normalisasi |
| `lib/core/network/api_response.dart` | Bentuk respons ternormalisasi |
| `lib/core/network/envelope_adapter.dart` | Adapter D2 (`{data,meta,message}` dan `{success,data}`) |
| `lib/core/network/auth_interceptor.dart` | Bearer token dan penanganan 401 |
| `lib/core/network/safe_log_interceptor.dart` | Log debug tanpa token/password |
| `lib/core/storage/secure_key_value_store.dart` | Pembungkus `flutter_secure_storage` |
| `lib/core/storage/token_storage.dart` | Baca/tulis/hapus token |
| `lib/core/routing/app_routes.dart` | Nama route |
| `lib/core/routing/app_pages.dart` | Daftar `GetPage` |
| `lib/core/routing/auth_middleware.dart` | Guard sesi dan fungsi redirect teruji |
| `lib/core/session/session_manager.dart` | Status sesi dari keberadaan token |
| `lib/features/shell/presentation/screens/app_shell_screen.dart` | App shell placeholder |
| `lib/features/auth/presentation/screens/login_placeholder_screen.dart` | Halaman masuk placeholder |
| `test/support/fake_secure_key_value_store.dart` | Fake secure storage untuk test |
| `test/core/network/safe_log_interceptor_test.dart` | Test redaksi header/body/URI (remediasi 12 Desember 2026) |

### 8.3 File diubah / dihapus

| File | Perubahan |
|---|---|
| `lib/main.dart` | Bootstrap dependency dan `runApp(SiWorkoutApp)` |
| `pubspec.yaml` | +`get 4.7.3`, +`dio 5.11.1`, +`flutter_secure_storage 9.2.4`; -`cupertino_icons` |
| `pubspec.lock` | Hasil `flutter pub get` |
| `docs/progress.md` | Bagian ini |
| `test/widget_test.dart` | Dihapus (diganti `test/app_shell_test.dart`) |
| `android/gradle/wrapper/gradle-wrapper.properties` | Remediasi: Gradle `9.7.1` → `8.5` |
| `lib/core/network/safe_log_interceptor.dart` | Remediasi: sanitasi URI dan tambahan key sensitif |

### 8.4 Hasil pengujian

| Perintah | Hasil |
|---|---|
| `dart format lib test` | Bersih (0 file berubah) |
| `flutter analyze` | **No issues found** |
| `flutter test` | **63 test lulus**, 0 gagal |
| `flutter build web` | **Berhasil** (`build/web`), 1 warning font Cupertino sekali muncul |
| `flutter build apk --debug` | **Gagal** — ownership sudah benar; berhenti di `:path_provider_android:compileDebugJavaWithJavac` karena `jlink` (lihat 8.5) |
| `flutter run -d chrome` | Tidak dijalankan (opsional) |

Cakupan test: `AppConfig` (5), envelope adapter (6), error mapper (12), API client/interceptor (6), token storage + sesi (10), auth guard (7), app shell (2), SafeLogInterceptor (15).

### 8.5 Known issues

1. **Build APK gagal pada transformasi JDK plugin.** Kepemilikan `android/.gradle` sudah benar dan Gradle 8.5 berhasil dijalankan, tetapi build berhenti di `:path_provider_android:compileDebugJavaWithJavac`:

   ```
   Execution failed for task ':path_provider_android:compileDebugJavaWithJavac'.
   > Could not resolve all files for configuration ':path_provider_android:androidJdkImage'.
      > Failed to transform core-for-system-modules.jar ...
         > Error while executing process /usr/lib/jvm/java-21-openjdk-amd64/bin/jlink ...
   Error: jdk.tools.jlink.plugin.PluginException:
   ModuleTarget is malformed: platformString missing delimiter: android
   ```

   Build APK belum dinyatakan berhasil. Artefak `build/app/outputs/flutter-apk/app-debug.apk` yang ditemukan saat Sprint 2 masih memuat kode pra-Sprint 2 (`_buildPlaceholderTheme`), sehingga bukan bukti build Sprint 2. Perbaikan kemungkinan menyentuh JDK/AGP/SDK sehingga **di luar scope remediasi** dan membutuhkan approval terpisah.
2. **Warning font Cupertino pada `flutter build web`.** Muncul kembali pada build web Sprint 2 (`Expected to find fonts for (MaterialIcons, packages/cupertino_icons/CupertinoIcons)`) meskipun build tetap **berhasil**. `cupertino_icons` tidak ditambahkan karena perubahan dependency di luar scope; warning tidak berdampak pada komponen Sprint 2.

### 8.6 Konfirmasi batas scope

- Tidak ada panggilan API nyata dan tidak ada autentikasi nyata.
- Tidak ada perubahan Laravel, database, `.env` backend, GraphQL, atau FastAPI.
- Tidak ada version check (D8).
- Tidak ada design system final atau layar fitur.
- Flutter, AGP, Kotlin, dan Java tidak diubah.

Detail rencana ada di `docs/development-roadmap.md` bagian 4.

### 8.7 Remediasi Sprint 1 (12 Desember 2026)

**Disetujui pemilik proyek:** penurunan Gradle wrapper, perbaikan kepemilikan `android/.gradle`, dan redaksi query parameter pada `SafeLogInterceptor`.

| Task | Status | Keterangan |
|---|---|---|
| Gradle wrapper `9.7.1` → `8.5` | **Selesai** | Hanya `android/gradle/wrapper/gradle-wrapper.properties` yang diubah; AGP 8.1.0, Kotlin 1.8.22, Java 21 tetap |
| Kepemilikan `android/.gradle` | **Selesai** | Pemilik sudah menjalankan `chown`; seluruh isi terverifikasi `aditzero:aditzero` |
| Build APK setelah ownership diperbaiki | **Gagal** | `:path_provider_android:compileDebugJavaWithJavac` gagal karena `jlink` JDK 21; tidak ada APK; tidak ada perubahan toolchain |
| Redaksi query parameter `SafeLogInterceptor` | **Selesai** | `sanitizeUri` dipakai pada `onRequest`, `onResponse`, `onError`; 15 test baru |

**Detail redaksi URI:**
- Nama parameter dibandingkan case-insensitive memakai `_isSensitive` yang sama dengan header/body.
- Key sensitif: `token`, `access_token`, `refresh_token`, `password`, `password_confirmation`, `secret`, `client_secret`, `api_key`, `api-key`, `apikey`, `authorization`, `cookie`, `set-cookie`.
- Path dan parameter non-sensitif dipertahankan; parameter berulang dipertahankan jumlahnya dengan nilai `[REDACTED]`.
- `RequestOptions`/`Uri` milik Dio tidak diubah; sanitasi hanya menghasilkan string untuk log.
- Logging tetap nonaktif secara default (`enabled = false`).

**Hasil:** `flutter analyze` bersih, 63 test lulus, ownership cache benar, Gradle 8.5 berjalan. Build APK tetap **gagal** pada `jlink` JDK 21 dan **belum** dinyatakan berhasil; tidak ada APK.

---

## 9. Hasil Sprint 2 — Design System and UI Components

**Status:** S2-1–S2-7 selesai; menunggu review. Belum ada data API, autentikasi nyata, atau layar fitur final.

### 9.1 Status subtugas

| ID | Subtask | Status | Keterangan |
|---|---|---|---|
| S2-1 | Design token dan tema | **Selesai** | Warna, spacing, radius, tipografi, dan `ThemeData` global |
| S2-2 | Komponen aksi dan input | **Selesai** | `AppButton`, `AppTextField`, `AppChip` |
| S2-3 | Surface dan feedback state | **Selesai** | `AppCard`, `AppEmptyState`, `AppErrorState`, `AppLoadingState` |
| S2-4 | Navigation components | **Selesai** | `AppTopBar`, `AppBottomNavigationBar` |
| S2-5 | App shell visual | **Selesai** | Empat tab placeholder, `ShellController`, `ShellBinding`, `IndexedStack` |
| S2-6 | Test komponen dan shell | **Selesai** | 29 test baru; total 92 test lulus |
| S2-7 | Verifikasi dan dokumentasi | **Selesai** | Format, analyze, test, build web, dan dokumen ini |

### 9.2 File dibuat

| File | Isi |
|---|---|
| `lib/core/theme/app_colors.dart` | Palet warna inti |
| `lib/core/theme/app_spacing.dart` | Skala spacing dan padding |
| `lib/core/theme/app_radius.dart` | Radius 12/16/24/pill |
| `lib/core/theme/app_typography.dart` | Text theme Roboto |
| `lib/core/theme/app_theme.dart` | `ThemeData` gelap global |
| `lib/shared/widgets/app_button.dart` | Tombol primary, outline, danger, loading, disabled |
| `lib/shared/widgets/app_text_field.dart` | Input `TextFormField`, validasi, password toggle |
| `lib/shared/widgets/app_chip.dart` | Chip pilihan |
| `lib/shared/widgets/app_card.dart` | Kartu surface dengan border/onTap |
| `lib/shared/widgets/app_empty_state.dart` | Empty state dengan aksi opsional |
| `lib/shared/widgets/app_error_state.dart` | Error state dengan retry |
| `lib/shared/widgets/app_loading_state.dart` | Loading state |
| `lib/shared/widgets/app_top_bar.dart` | App bar reusable |
| `lib/shared/widgets/app_bottom_navigation_bar.dart` | Bottom navigation empat tab |
| `lib/features/shell/controllers/shell_controller.dart` | State indeks tab GetX |
| `lib/features/shell/bindings/shell_binding.dart` | Registrasi `ShellController` |
| `test/core/theme/app_theme_test.dart` | Test theme dan token |
| `test/shared/widgets/app_button_test.dart` | Test seluruh varian/state tombol |
| `test/shared/widgets/app_text_field_test.dart` | Test validasi dan password toggle |
| `test/shared/widgets/app_selection_test.dart` | Test chip dan card |
| `test/shared/widgets/app_states_test.dart` | Test empty/error/loading |
| `test/shared/widgets/app_navigation_test.dart` | Test top bar dan bottom navigation |
| `test/features/shell/shell_controller_test.dart` | Test controller tab |

### 9.3 File diubah

| File | Perubahan |
|---|---|
| `lib/app.dart` | Memakai `AppTheme.dark`; tema placeholder dihapus |
| `lib/core/routing/app_pages.dart` | Menambahkan `ShellBinding` pada route shell |
| `lib/features/shell/presentation/screens/app_shell_screen.dart` | App shell visual empat tab dengan `IndexedStack` |
| `test/app_shell_test.dart` | Test empat tab, perpindahan tab, auth guard, dan layout portrait |
| `docs/progress.md` | Bagian Sprint 2 ini |

**File dihapus:** tidak ada. Test Sprint 1 tidak dihapus.

### 9.4 Design token diterapkan

| Token | Nilai |
|---|---|
| Background | `#0B1016` |
| Surface | `#171D25` |
| Alternative surface | `#1C232C` |
| Border | `#28303B` |
| Primary | `#FF6B00` |
| Text primary | `#F5F7FA` |
| Text secondary | `#B8BEC8` |
| Danger | `#F05B5B` |
| Spacing | 4, 8, 12, 16, 20, 24, 32 |
| Radius | 12, 16, 24, pill |
| Tipografi | Roboto bawaan Flutter |

`ColorScheme.dark` didefinisikan eksplisit. Warna, spacing, radius, dan text style dipusatkan pada `lib/core/theme`.

### 9.5 Komponen yang dibuat

- **AppButton:** primary, outline, danger, loading, disabled, ikon, lebar penuh.
- **AppTextField:** `TextFormField`, label, hint, prefix icon, validasi, error eksternal, password toggle.
- **AppChip:** selected/unselected, ikon, callback, target sentuh minimal 48 dp.
- **AppCard:** surface, border, padding, onTap, semantics.
- **AppEmptyState / AppErrorState / AppLoadingState:** state UI reusable.
- **AppTopBar:** judul, back, actions, `PreferredSizeWidget`.
- **AppBottomNavigationBar:** empat tab Material, selected orange, target sentuh minimal 48 dp.
- **App shell:** empat tab placeholder dengan `IndexedStack`; state tab dipertahankan; auth guard tetap aktif.

### 9.6 Hasil pengujian

| Perintah | Hasil |
|---|---|
| `dart format lib test` | **Bersih** (0 file berubah) |
| `flutter analyze` | **No issues found** |
| `flutter test` | **92 test lulus**, 0 gagal |
| `flutter build web` | **Berhasil** (`build/web`), warning font Cupertino non-fatal |

Cakupan 29 test baru: theme (3), button (6), text field (4), chip/card (4), state (3), navigasi (3), shell controller (3), dan app shell (3 test baru dari 2 test lama). Auth guard lama tetap lulus dan skenario tanpa token tetap diarahkan ke halaman masuk.

Layout portrait diuji pada **320×568** dan **360×800** untuk seluruh tab tanpa overflow.

### 9.7 Known issues dan batasan

1. **Build APK masih gagal** karena `jlink` JDK 21 pada `path_provider_android`; detail ada di 8.5. Sprint 2 tidak menjalankan build APK. Artefak `app-debug.apk` yang ada masih memuat kode pra-Sprint 2 dan **bukan** hasil verifikasi Sprint 2.
2. **Warning font Cupertino pada build web** muncul kembali, tetapi build berhasil. `cupertino_icons` tidak ditambahkan karena perubahan dependency di luar scope.
3. **Belum ada golden test atau screenshot test.** Visual diverifikasi melalui widget test, build web, dan kesesuaian token dengan mockup.
4. **Token sesi belum merupakan bukti autentikasi server.** Sprint 2 hanya mempertahankan guard lokal dari Sprint 1; validasi token ke Laravel tetap Sprint 6.

### 9.8 Konfirmasi batas scope

- Tidak ada dependency baru dan `pubspec.yaml` tidak diubah.
- Tidak ada perubahan Flutter, Gradle, AGP, Kotlin, Java, atau Android SDK.
- Tidak ada perubahan Laravel, database, Docker, GraphQL, atau FastAPI.
- Tidak ada API atau autentikasi nyata.
- Tidak ada layar fitur final Sprint 3–5.
- Tidak ada perubahan keputusan D6, D7, D8, atau D9.
- Tidak ada commit Git.
- Sprint 3 belum dimulai.

---

## 10. Hasil Sprint 3 — Home and Muscle Features

**Status:** S3-1–S3-7 selesai; menunggu review. Fitur memakai REST API Laravel yang sudah ada; belum ada autentikasi nyata, GraphQL, atau FastAPI.

### 10.1 Status subtugas

| ID | Subtask | Status | Keterangan |
|---|---|---|---|
| S3-1 | Layer data katalog | **Selesai** | DTO, remote provider, repository cache/in-flight |
| S3-2 | Beranda dan statistik | **Selesai** | Sapaan `Halo!`, 3 kartu statistik, CTA, akses cepat |
| S3-3 | Peta Tubuh | **Selesai** | Siluet `CustomPainter` depan/belakang + otot dari API |
| S3-4 | Daftar Gerakan | **Selesai** | Filter Gym/Home, kartu gerakan, state kosong/error |
| S3-5 | Integrasi shell dan routing | **Selesai** | Tab Beranda/Latihan nyata; route `/latihan/gerakan/:slug` |
| S3-6 | Test dan regresi | **Selesai** | 66 test baru; total 158 test lulus |
| S3-7 | Verifikasi dan dokumentasi | **Selesai** | Format, analyze, test, build web, dokumen ini |

### 10.2 Endpoint yang dipakai

| Endpoint | Kegunaan |
|---|---|
| `GET /api/muscles` | Daftar otot Peta Tubuh dan jumlah otot |
| `GET /api/muscles/{slug}` | Detail otot + `workouts` (sudah difilter `is_published`) |
| `GET /api/schedules` | Jumlah template jadwal untuk statistik |

Statistik Beranda dihitung di Flutter: `1 /muscles + N /muscles/{slug} + 1 /schedules`, dengan N = jumlah otot aktual (bukan asumsi enam). Tidak ada endpoint statistik khusus dan tidak ada filter `is_published` tambahan di klien.

### 10.3 File dibuat

| File | Isi |
|---|---|
| `lib/core/utils/json_reader.dart` | Pembacaan JSON ketat untuk DTO |
| `lib/data/models/movement_type.dart` | Enum `gym`/`home`/`unknown` |
| `lib/data/models/muscle.dart` | DTO otot |
| `lib/data/models/movement_summary.dart` | DTO gerakan + `imageUrl` absolut saja |
| `lib/data/models/muscle_detail.dart` | DTO detail otot + `workouts` |
| `lib/data/models/schedule_summary.dart` | DTO template jadwal |
| `lib/data/models/catalog_stats.dart` | Statistik katalog |
| `lib/data/providers/json_decoding.dart` | Pembungkus parsing menjadi `invalidResponse` |
| `lib/data/providers/muscle_remote_provider.dart` | Remote otot |
| `lib/data/providers/schedule_remote_provider.dart` | Remote jadwal |
| `lib/data/repositories/muscle_repository.dart` | Cache memori + dedupe request detail/daftar |
| `lib/data/repositories/catalog_repository.dart` | Perhitungan statistik N+2 dengan cache |
| `lib/features/home/controllers/home_controller.dart` | State Beranda |
| `lib/features/home/bindings/home_binding.dart` | Binding Beranda |
| `lib/features/home/presentation/screens/home_screen.dart` | Layar Beranda |
| `lib/features/home/presentation/widgets/home_stat_card.dart` | Kartu statistik |
| `lib/features/home/presentation/widgets/home_hero_card.dart` | Kartu CTA latihan |
| `lib/features/muscles/controllers/muscle_map_controller.dart` | State Peta Tubuh |
| `lib/features/muscles/controllers/movement_list_controller.dart` | State Daftar Gerakan + filter |
| `lib/features/muscles/bindings/muscle_map_binding.dart` | Binding Peta Tubuh |
| `lib/features/muscles/bindings/movement_list_binding.dart` | Binding daftar gerakan dari parameter `slug` |
| `lib/features/muscles/presentation/screens/muscle_map_screen.dart` | Layar Peta Tubuh |
| `lib/features/muscles/presentation/screens/movement_list_screen.dart` | Layar Daftar Gerakan |
| `lib/features/muscles/presentation/widgets/body_map_figure.dart` | Siluet `CustomPainter` + pemetaan slug |
| `lib/features/muscles/presentation/widgets/movement_card.dart` | Kartu gerakan tanpa aksi palsu |
| `lib/features/muscles/presentation/widgets/movement_type_filter.dart` | Filter Gym/Home |
| `lib/shared/widgets/app_network_image.dart` | Gambar dengan placeholder aman |
| `test/support/fake_http_client_adapter.dart` | Adapter HTTP palsu |
| `test/support/fake_muscle_remote_provider.dart` | Fake provider otot |
| `test/support/fake_schedule_remote_provider.dart` | Fake provider jadwal |
| `test/support/catalog_test_data.dart` | Fixture 4 otot / 7 gerakan / 2 jadwal |
| `test/data/models/muscle_test.dart` | Test DTO otot |
| `test/data/models/movement_summary_test.dart` | Test DTO gerakan + aturan URL gambar |
| `test/data/models/schedule_summary_test.dart` | Test DTO jadwal |
| `test/data/providers/muscle_remote_provider_test.dart` | Test path, envelope, parsing rusak, 404 |
| `test/data/providers/schedule_remote_provider_test.dart` | Test path dan parsing jadwal |
| `test/data/repositories/muscle_repository_test.dart` | Test cache, dedupe, refresh, kegagalan |
| `test/data/repositories/catalog_repository_test.dart` | Test statistik N+2, cache, error |
| `test/features/home/home_controller_test.dart` | Test state Beranda |
| `test/features/home/home_screen_test.dart` | Test sapaan, statistik, akses cepat, error |
| `test/features/muscles/muscle_map_controller_test.dart` | Test pemilihan otot |
| `test/features/muscles/muscle_map_screen_test.dart` | Test siluet dan chip otot |
| `test/features/muscles/movement_list_controller_test.dart` | Test filter dan state gerakan |
| `test/features/muscles/movement_list_screen_test.dart` | Test daftar, filter, empty, error, kartu tanpa aksi |
| `test/features/sprint3_portrait_test.dart` | Test portrait 320×568 dan 360×800 |
| `test/shared/widgets/app_network_image_test.dart` | Test placeholder dan `Image.network` |

### 10.4 File diubah

| File | Perubahan |
|---|---|
| `lib/main.dart` | Registrasi `MuscleRepository` dan `CatalogRepository` |
| `lib/core/routing/app_routes.dart` | Route `movementList` |
| `lib/core/routing/app_pages.dart` | `GetPage` daftar gerakan + `AuthMiddleware` |
| `lib/core/routing/auth_middleware.dart` | Pencocokan pola `:slug` untuk route terproteksi |
| `lib/features/shell/bindings/shell_binding.dart` | Komposisi `HomeBinding` dan `MuscleMapBinding` |
| `lib/features/shell/presentation/screens/app_shell_screen.dart` | Tab Beranda/Latihan memakai layar nyata; Jadwal/Profil tetap placeholder |
| `test/app_shell_test.dart` | Regresi shell memakai data katalog nyata; tetap 5 skenario |
| `test/core/routing/auth_guard_test.dart` | 2 test baru untuk pola route `:slug` |
| `docs/progress.md` | Bagian Sprint 3 ini |

**Tidak ada file dihapus.** Test Sprint 1/2 tetap ada dan lulus. `pubspec.yaml` tidak diubah (hash tetap `a05a6651…`).

### 10.5 Perilaku kunci

- Sapaan Beranda persis `Halo!`; belum memakai nama pengguna karena auth/profil Sprint 6.
- Jumlah otot dinamis mengikuti respons API; slug tak dikenal tetap tampil dan dapat dipilih, hanya tidak di-highlight pada siluet.
- `BodyMapFigure` memakai `CustomPainter`; tidak ada aset atau dependency baru.
- `Image.network` hanya untuk URL absolut http/https; path relatif/null menampilkan placeholder ikon tanpa normalisasi URL di klien.
- Kartu gerakan tidak membuka detail dan tidak menampilkan chevron; tidak ada interaksi palsu.
- Filter default `Gym`; tipe di luar `gym`/`home` dipetakan ke `unknown` dan tidak muncul di kedua filter.
- Tab memakai `IndexedStack`; state tab dan `AuthMiddleware` dipertahankan. Beranda memakai header internal tanpa `AppTopBar`.
- Route `/latihan/gerakan/:slug` terproteksi, dan daftar gerakan juga dijaga di level shell.

### 10.6 Hasil pengujian

| Perintah | Hasil |
|---|---|
| `dart format lib test` | **Bersih** (0 file berubah) |
| `flutter analyze` | **No issues found** |
| `flutter test` | **158 test lulus**, 0 gagal |
| `flutter build web` | **Berhasil** (`build/web`), warning font Cupertino non-fatal |

Cakupan 66 test baru: model (12), provider (6), repository (13), controller (13), widget/layar fitur (14), portrait (6), dan auth guard (2). Total 92 test Sprint 1/2 tetap lulus setelah `test/app_shell_test.dart` diperbarui.

Layout portrait diuji pada **320×568** dan **360×800** untuk Beranda, Peta Tubuh, Daftar Gerakan, dan seluruh tab shell tanpa overflow.

### 10.7 Known issues dan batasan

1. **Thumbnail gerakan memakai placeholder.** `GET /api/muscles/{slug}` mengembalikan `image` relatif (mis. `workouts/pexels-10329147.jpg`) atau null, sehingga tidak bisa dipakai `Image.network`. Aplikasi menampilkan placeholder tanpa menyusun URL di klien; perbaikan kontrak (URL absolut) dicatat untuk Sprint 6.
2. **Build APK masih gagal** karena `jlink` JDK 21 pada `path_provider_android`; APK bukan gate Sprint 3 dan tidak ada artefak baru.
3. **Warning font Cupertino** tetap muncul pada build web dan tetap non-fatal; `cupertino_icons` tidak ditambahkan.
4. **Belum ada autentikasi nyata.** Statistik dan katalog memakai token sesi lokal yang ada; validasi token ke Laravel tetap Sprint 6.
5. **Belum ada golden/screenshot test.** Visual diverifikasi lewat widget test, build web, dan kesesuaian dengan mockup.

### 10.8 Konfirmasi batas scope

- Hanya S3-1–S3-7; tidak ada pekerjaan Sprint 4/5.
- Tidak ada dependency baru dan `pubspec.yaml` tidak diubah.
- Tidak ada perubahan Laravel, database, `.env`, GraphQL, FastAPI, Flutter SDK, Gradle, AGP, Kotlin, atau Java.
- Tidak ada autentikasi nyata, detail gerakan, FAQ, feedback, atau jadwal nyata.
- Tidak ada commit Git.
- Sprint 4 belum dimulai.

---

## 11. Hasil Sprint 4 — Workout Features

**Status:** S4-1–S4-8 selesai; menunggu review. Detail gerakan memakai `GET /api/workouts/{slug}` yang sudah ada; tidak ada perubahan backend.

### 11.1 Status subtugas

| ID | Subtask | Status | Keterangan |
|---|---|---|---|
| S4-1 | DTO, provider, repository detail | **Selesai** | `WorkoutDetail`, `WorkoutRemoteProvider`, `WorkoutRepository` cache/in-flight |
| S4-2 | Controller detail dan filter | **Selesai** | Detail + sibling, filter Gym/Home, fallback seluruh otot |
| S4-3 | Renderer HTML aman | **Selesai** | `AppRichContent` dengan denylist tag dan sanitasi script/style |
| S4-4 | Media dan player YouTube | **Selesai** | Player Android/iOS, poster-only di web, disposal controller |
| S4-5 | Layar detail dan navigasi | **Selesai** | Section kondisional, bar sebelumnya/berikutnya, route replacement |
| S4-6 | Routing dan guard | **Selesai** | `/latihan/gerakan/:slug/detail`, query `tipe`, proteksi auth |
| S4-7 | Test dan regresi | **Selesai** | 73 test baru; total 231 test lulus |
| S4-8 | Verifikasi dan dokumentasi | **Selesai** | Format, analyze, test, build web, dokumen ini |

### 11.2 Keputusan yang diterapkan

| Kode | Keputusan |
|---|---|
| D9-rev | `flutter_html: 3.0.0-beta.2`; HTML dirender sebagai teks kaya, bukan halaman web |
| D-S4-1 | `youtube_player_flutter: 9.1.2`; 9.1.3 tidak kompatibel dengan Flutter 3.24.3 |
| D-S4-2 | Filter Gym/Home diteruskan ke detail; tanpa konteks memakai seluruh gerakan otot |
| D-S4-3 | Sebelumnya/berikutnya mengganti route aktif; URL selalu berisi slug yang tampil |
| D-S4-4 | `equipments` diparse tetapi tidak dirender |
| D-S4-5 | Tanpa video hanya poster; tidak ada tombol play palsu |
| D-S4-6 | Menu tiga titik tidak dibuat |

### 11.3 Dependency

| Package | Versi | Peran |
|---|---|---|
| `flutter_html` | `3.0.0-beta.2` | Render HTML `guide` dan `common_mistakes` |
| `youtube_player_flutter` | `9.1.2` | Player inline Android/iOS |
| `html` (transitif) | `0.15.4` | Parser internal `flutter_html` |
| `flutter_inappwebview` (transitif) | `6.1.5` | WebView player |

Flutter 3.24.3, Dart 3.5.3, dan `collection 1.18.0` tidak berubah.

### 11.4 File dibuat

| File | Isi |
|---|---|
| `lib/data/models/workout_detail.dart` | DTO detail + validasi `video_id` + `imageUrl` |
| `lib/data/providers/workout_remote_provider.dart` | GET `/workouts/{slug}` |
| `lib/data/repositories/workout_repository.dart` | Cache memori, dedupe request, akses cache sinkron |
| `lib/features/workouts/controllers/movement_detail_controller.dart` | State detail, sibling, filter, fallback |
| `lib/features/workouts/bindings/movement_detail_binding.dart` | Controller bertag slug |
| `lib/features/workouts/presentation/screens/movement_detail_screen.dart` | Layar detail |
| `lib/features/workouts/presentation/widgets/movement_media_section.dart` | Player/poster kondisional |
| `lib/features/workouts/presentation/widgets/youtube_video_player.dart` | Player dengan disposal |
| `lib/features/workouts/presentation/widgets/movement_navigation_bar.dart` | Bar sebelumnya/berikutnya |
| `lib/shared/widgets/app_rich_content.dart` | Renderer HTML aman |
| `test/data/models/workout_detail_test.dart` | 14 test model |
| `test/data/providers/workout_remote_provider_test.dart` | 4 test provider |
| `test/data/repositories/workout_repository_test.dart` | 7 test repository |
| `test/features/workouts/movement_detail_controller_test.dart` | 12 test controller |
| `test/features/workouts/movement_detail_screen_test.dart` | 12 test layar |
| `test/features/workouts/movement_detail_navigation_test.dart` | 7 test navigasi |
| `test/shared/widgets/app_rich_content_test.dart` | 13 test keamanan/render HTML |
| `test/features/sprint4_portrait_test.dart` | 2 test portrait |
| `test/support/fake_workout_remote_provider.dart` | Fake provider |
| `test/support/workout_test_data.dart` | Fixture dan harness detail |

### 11.5 File diubah

| File | Perubahan |
|---|---|
| `pubspec.yaml`, `pubspec.lock` | Dua dependency yang disetujui |
| `lib/main.dart` | Registrasi `WorkoutRemoteProvider` dan `WorkoutRepository` |
| `lib/core/routing/app_routes.dart` | Route detail + `movementDetailPath` |
| `lib/core/routing/app_pages.dart` | `GetPage` detail + binding + middleware |
| `lib/core/routing/auth_middleware.dart` | Proteksi detail; path query dinormalisasi sebelum pencocokan |
| `lib/features/muscles/presentation/widgets/movement_card.dart` | `onTap` opsional |
| `lib/features/muscles/presentation/screens/movement_list_screen.dart` | Navigasi ke detail + filter aktif |
| `lib/shared/widgets/app_button.dart` | Label fleksibel agar tidak overflow pada 320 px |
| `test/features/muscles/movement_list_screen_test.dart` | Kartu kini tappable |
| `test/core/routing/auth_guard_test.dart` | Proteksi detail + query + encoding slug |
| `docs/api-contract.md`, `docs/architecture.md`, `docs/development-roadmap.md`, `docs/progress.md` | Status Sprint 4 |

### 11.6 Perilaku kunci

- Route detail `/latihan/gerakan/:slug/detail`; filter dikirim sebagai query `tipe=gym|home`.
- Sebelumnya/berikutnya memakai `Get.offNamed`, sehingga URL selalu sama dengan slug aktif dan back kembali ke daftar.
- Controller diberi tag slug dan slug ditangkap sekali di `initState`, sehingga route baru tidak memakai controller lama.
- Sibling berasal dari `GET /api/muscles/{slug}`; kegagalan sibling tidak menggagalkan detail utama.
- Jika filter tidak cocok dengan slug aktif, navigasi fallback ke seluruh gerakan otot.
- HTML: blok `<script>`/`<style>` dihapus sebelum parsing; `img`, `iframe`, `video`, `audio`, `object`, `embed`, `svg`, `math`, `link`, dan `meta` dilarang; tautan tidak aktif.
- Tag tak dikenal diabaikan fail-safe oleh `flutter_html`; teks di dalamnya tidak tampil sampai tag didukung.
- Player hanya dibuat untuk `videoId` valid; `dispose` dan perubahan `videoId` menutup controller lama. Web hanya menampilkan poster.
- `equipments` disimpan di DTO tetapi tidak dirender; menu tiga titik tidak ada.

### 11.7 Hasil pengujian

| Perintah | Hasil |
|---|---|
| `dart format lib test` | **Bersih** (0 file berubah pada verifikasi akhir) |
| `flutter analyze` | **No issues found** |
| `flutter test` | **231 test lulus**, 0 gagal |
| `flutter build web` | **Berhasil** (`build/web`), warning font Cupertino non-fatal |

Cakupan 73 test baru: model (14), provider (4), repository (7), controller (12), layar (12), navigasi (7), HTML (13), dan portrait (2). Seluruh 158 test Sprint 1–3 tetap lulus. Portrait detail diuji pada 320×568 dan 360×800.

### 11.8 Known issues dan batasan

1. **Build APK masih terblokir** `jlink` JDK 21 pada `path_provider_android`; APK bukan gate Sprint 4, sehingga disposal/runtime player di perangkat belum diverifikasi manual.
2. **Web tidak mendukung `youtube_player_flutter`**; web menampilkan poster tanpa tombol play. Web bukan target produk.
3. **Tag HTML tak dikenal dibuang** oleh `flutter_html` (fail-safe). Jika CMS menambah tag baru, teks di dalamnya tidak tampil sampai tag didukung.
4. **Inline style dari CMS** dapat menurunkan kontras pada tema gelap; toolbar Filament saat ini belum menghasilkan warna inline.
5. **`image` detail relatif** tetap menjadi placeholder; hanya URL absolut http/https yang dirender. Perbaikan kontrak tetap dijadwalkan Sprint 6.
6. **Belum ada golden/screenshot test**; visual diverifikasi lewat widget test, build web, dan mockup.

### 11.9 Konfirmasi batas scope

- Hanya Sprint 4 (S4-1–S4-8); tidak ada pekerjaan Sprint 5.
- Hanya dua dependency yang disetujui ditambahkan.
- Tidak ada perubahan Laravel, database, migration, `.env`, GraphQL, FastAPI, Flutter SDK, Gradle, AGP, Kotlin, atau Java.
- Tidak ada commit Git.
- Sprint 5 belum dimulai.

---

## 12. Langkah Berikutnya

1. Pemilik proyek me-review hasil Sprint 4 (detail gerakan, HTML, video, navigasi filter) sebelum melanjutkan.
2. Jangan memulai Sprint 5 sebelum Sprint 4 disetujui selesai.
3. Pemilik proyek memutuskan pendekatan toolchain Android untuk kegagalan `jlink` JDK 21; perubahan tersebut membutuhkan approval terpisah.
4. Uji manual pemutaran video dan disposal player setelah APK dapat dibangun.
5. Jadwalkan perbaikan kontrak `image` relatif pada `GET /api/muscles/{slug}` dan `/api/workouts/{slug}` sebagai bagian Sprint 6.
6. Jangan memulai Sprint 7/8 sebelum D6/D7 diputuskan.
7. Jangan mengimplementasikan version check sebelum D8 diputuskan.

---

## 13. Change Log

| Tanggal | Perubahan |
|---|---|
| 9 Desember 2026 | Sprint 0: audit Flutter, dokumentasi, mockup, Laravel, REST API, GraphQL, FastAPI; membuat 5 dokumen; mencatat keputusan D1–D5 dan item terbuka D6–D9 |
| 10 Desember 2026 | Revisi Sprint 0: rename file instruksi menjadi `AGENTS.md`; koreksi rekap endpoint 18; penegasan D8; Sprint 1 dipecah menjadi F1–F8 wajib, scaffold opsional, dan pekerjaan ditunda |
| 10 Desember 2026 | Sprint 1 F1–F8: fondasi GetX/Dio/secure storage/envelope adapter/error mapper/route guard/app shell; 48 test lulus; analyzer bersih; build web berhasil; build Android terblokir Gradle wrapper dan kepemilikan cache |
| 12 Desember 2026 | Remediasi Sprint 1: Gradle wrapper 9.7.1 → 8.5; redaksi query parameter `SafeLogInterceptor` + 15 test baru; total 63 test lulus; ownership `android/.gradle` diperbaiki; build APK gagal pada `jlink` JDK 21 (`ModuleTarget is malformed`) dan belum menghasilkan APK |
| 12 Desember 2026 | Sprint 2: design token dan tema global, 9 komponen reusable, app shell empat tab dengan `IndexedStack` dan GetX, 29 test baru; total 92 test lulus; analyzer bersih; build web berhasil |
| 13 Desember 2026 | Sprint 3: layer data katalog (DTO/provider/repository cache), Beranda dengan statistik dinamis, Peta Tubuh `CustomPainter`, Daftar Gerakan Gym/Home, integrasi shell/routing; 66 test baru, total 158 test lulus; analyzer bersih; build web berhasil; thumbnail relatif dicatat sebagai known issue |
| 13 Desember 2026 | Sprint 4: DTO/provider/repository detail, renderer HTML aman (`flutter_html 3.0.0-beta.2`), player YouTube `9.1.2` dengan disposal, navigasi sebelumnya/berikutnya berbasis filter, route detail bertag slug; 73 test baru, total 231 test lulus; analyzer bersih; build web berhasil; label tombol dibuat fleksibel untuk layar 320 px |
