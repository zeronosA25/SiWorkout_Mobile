# Progress SiWorkout Mobile

**Terakhir diperbarui:** 12 Desember 2026

**Sprint aktif:** Sprint 2 — Design System and UI Components (menunggu review)

**Status:** Sprint 1 selesai secara scope Flutter; build APK masih tercatat sebagai known issue `jlink`. **Sprint 2 S2-1–S2-7 selesai**: design token, komponen reusable, app shell empat tab, 92 test lulus, analyzer bersih, dan build web berhasil. **Sprint 3 belum dimulai.**

---

## 1. Status Sprint

| Sprint | Status | Catatan |
|---|---|---|
| Sprint 0 — Project Audit and Planning | **Selesai; disetujui** | Audit read-only + 5 dokumen + revisi konsistensi |
| Sprint 1 — Flutter Foundation | **Selesai; dilanjutkan ke Sprint 2** | 63 test lulus, analyzer bersih, Gradle wrapper 8.5, ownership cache benar; build APK gagal di `jlink` JDK 21 (known issue) |
| Sprint 2 — Design System and UI Components | **S2-1–S2-7 selesai; menunggu review** | 92 test lulus, analyzer bersih, build web berhasil; belum ada layar fitur/API |
| Sprint 3–9 | Belum dimulai | Mengikuti roadmap |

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
| D9 | Representasi HTML `guide`/`common_mistakes` | **Ditunda** | Perlu diputuskan sebelum Sprint 4 |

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
| `youtube_player_flutter` | 9.1.3 | 10.x+ butuh Dart 3.10+ |
| `flutter_html` | 3.0.0 | Hanya jika D9 memilih HTML |
| `graphql_flutter` | 5.3.0 | Hanya setelah D6 |

**Catatan:** `get`, `dio`, dan `flutter_secure_storage` diinstal pada Sprint 1 dan resolusi dependency berhasil tanpa konflik. Package scaffold opsional (O1–O5) belum diinstal.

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

## 10. Langkah Berikutnya

1. Pemilik proyek me-review hasil Sprint 2 dan komponen design system.
2. Jangan memulai Sprint 3 sebelum Sprint 2 disetujui selesai.
3. Pemilik proyek memutuskan pendekatan toolchain Android untuk kegagalan `jlink` JDK 21; perubahan tersebut membutuhkan approval terpisah.
4. Jangan memulai Sprint 7/8 sebelum D6/D7 diputuskan.
5. Jangan mengimplementasikan version check sebelum D8 diputuskan.

---

## 11. Change Log

| Tanggal | Perubahan |
|---|---|
| 9 Desember 2026 | Sprint 0: audit Flutter, dokumentasi, mockup, Laravel, REST API, GraphQL, FastAPI; membuat 5 dokumen; mencatat keputusan D1–D5 dan item terbuka D6–D9 |
| 10 Desember 2026 | Revisi Sprint 0: rename file instruksi menjadi `AGENTS.md`; koreksi rekap endpoint 18; penegasan D8; Sprint 1 dipecah menjadi F1–F8 wajib, scaffold opsional, dan pekerjaan ditunda |
| 10 Desember 2026 | Sprint 1 F1–F8: fondasi GetX/Dio/secure storage/envelope adapter/error mapper/route guard/app shell; 48 test lulus; analyzer bersih; build web berhasil; build Android terblokir Gradle wrapper dan kepemilikan cache |
| 12 Desember 2026 | Remediasi Sprint 1: Gradle wrapper 9.7.1 → 8.5; redaksi query parameter `SafeLogInterceptor` + 15 test baru; total 63 test lulus; ownership `android/.gradle` diperbaiki; build APK gagal pada `jlink` JDK 21 (`ModuleTarget is malformed`) dan belum menghasilkan APK |
| 12 Desember 2026 | Sprint 2: design token dan tema global, 9 komponen reusable, app shell empat tab dengan `IndexedStack` dan GetX, 29 test baru; total 92 test lulus; analyzer bersih; build web berhasil |
