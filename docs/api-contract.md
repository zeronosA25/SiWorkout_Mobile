# API Contract SiWorkout

**Status:** Sprint 0 — draft kontrak (revisi 10 Desember 2026)

**Tanggal audit:** 9 Desember 2026

**Sumber:** BRD Mobile bagian 8 dan 9, PRD Web v1.2 bagian 7.17, implementasi Laravel saat ini

**Keputusan terkait:** D2 (adapter envelope), D3 (checklist level detail), D5 (base URL configurable)

> **Penting:** Dokumen ini mencatat kondisi API saat ini dan target kontrak. Target belum diimplementasikan. Perubahan Laravel baru dilakukan pada Sprint 6 setelah approval.

---

## 1. Konvensi Umum

### 1.1 Base URL

| Environment | Base URL | Status |
|---|---|---|
| Development saat ini | `/api` | Tersedia |
| Target | `/api/v1` | Sprint 6 |
| Android emulator | `http://10.0.2.2:8000/api` | Contoh konfigurasi |
| Web/dev domain | `https://simpleworkout.test/api` | Mengikuti APP_URL Laravel |

Base URL **wajib configurable** melalui `--dart-define=API_BASE_URL=...`. Tidak boleh hardcode di banyak tempat.

### 1.2 Autentikasi

- Target: Laravel Sanctum, header `Authorization: Bearer <token>`.
- Kondisi saat ini: belum ada Sanctum dan belum ada endpoint token.
- Token disimpan di `flutter_secure_storage`.
- `401` berarti sesi tidak valid: hapus token, arahkan ke login, **jangan hapus antrean checklist**.
- Endpoint admin tidak termasuk kontrak mobile; admin memakai Filament web.

### 1.3 Envelope Respons (D2)

**Format Laravel saat ini:**

```json
{
  "success": true,
  "data": {}
}
```

**Format target BRD:**

```json
{
  "data": {},
  "meta": {
    "page": 1,
    "per_page": 20,
    "total": 120
  },
  "message": "OK"
}
```

**Aturan adapter Flutter:**

1. Jika ada `data`, gunakan `data`.
2. Jika ada `success` dan `data`, gunakan `data`; `success=false` dipetakan menjadi error.
3. `meta` opsional; jika tidak ada, gunakan `null`.
4. `message` dipakai untuk pesan sukses/error bila tersedia.
5. Layer repository hanya menerima hasil yang sudah dinormalisasi.

Penyelarasan envelope Laravel dilakukan pada Sprint 6.

### 1.4 Format Error

Belum ada format error final di BRD. Untuk sementara Flutter harus menangani:

| Sumber | Bentuk | Contoh |
|---|---|---|
| Laravel validasi | `{ "message": "...", "errors": { "field": ["..."] } }` | HTTP 422 |
| API lama | `{ "success": false, "message": "..." }` | HTTP 404 |
| Rate limit | `{ "message": "Too Many Attempts." }` | HTTP 429 |
| Server | HTML/JSON 500 | HTTP 500 |

Target Sprint 6: satu envelope error yang konsisten, tanpa menghilangkan detail validasi. Format final dicatat saat implementasi.

### 1.5 Status Code

| Kode | Makna |
|---|---|
| 200 | Sukses |
| 201 | Dibuat |
| 204 | Sukses tanpa body (jika dipakai) |
| 400 | Request tidak valid |
| 401 | Token tidak ada/tidak valid |
| 403 | Tidak berhak |
| 404 | Data tidak ditemukan |
| 422 | Validasi gagal |
| 429 | Rate limit |
| 500 | Kesalahan server |

### 1.6 Pagination

BRD menyebut `meta.page`, `meta.per_page`, `meta.total` untuk endpoint berpaginasi. Saat ini belum ada endpoint yang secara eksplisit memakai pagination. Jika ditambahkan, parameter yang disarankan: `page`, `per_page` (default 20, maksimum 100).

### 1.7 Waktu

- Gunakan ISO 8601, misalnya `2026-12-09T10:15:00+07:00`.
- Server Laravel memakai `Asia/Jakarta`.
- `client_updated_at` dikirim klien untuk sinkronisasi checklist.
- Konsistensi UTC vs offset WIB ditetapkan pada Sprint 6 dan dicatat di sini.

### 1.8 Rate Limit

| Endpoint | Batas | Status |
|---|---|---|
| `POST /feedback` | 3 kali/jam/IP | Target BRD; saat ini `throttle:saran` sudah ada untuk `/api/saran` |

Respons 429 harus ditampilkan sebagai pesan yang jelas, bukan error generik.

### 1.9 Tipe Konten

- `guide` dan `common_mistakes` saat ini berupa HTML dari CMS.
- `image` berupa URL absolut hasil `asset('storage/...')`.
- **D9 (final, Sprint 4):** Flutter merender HTML sebagai teks kaya dengan `flutter_html 3.0.0-beta.2`. Blok `<script>`/`<style>` dihapus sebelum parsing; `img`, `iframe`, media, `object`, `embed`, `svg`, `math`, `link`, dan `meta` tidak dirender; tautan tidak aktif. Tag tak dikenal diabaikan secara fail-safe. API tidak perlu mengubah format HTML.
- FAQ API saat ini mengembalikan `jawaban` yang sudah di-`strip_tags`; perilaku ini perlu diselaraskan dengan kebutuhan tampilan.

---

## 2. Endpoint Saat Ini (Laravel `/api`)

| Method | Endpoint | Auth | Ringkasan respons |
|---|---|---|---|
| GET | `/api/muscles` | Tidak | `{success, data:[{id,name,slug,description}]}` |
| GET | `/api/muscles/{slug}` | Tidak | `{success, data:{..., workouts:[...]}}` |
| GET | `/api/workouts/{slug}` | Tidak | `{success, data:{guide, common_mistakes, video_url, video_id, ...}}` |
| GET | `/api/schedules` | Tidak | `{success, data:[{id,nama_template,slug,deskripsi,jumlah_hari_per_minggu}]}` |
| GET | `/api/schedules/{slug}` | Tidak | `{success, data:{..., hari:[{..., gerakan:[...]}]}}` |
| GET | `/api/faq` | Tidak | `{success, data:[{id,pertanyaan,jawaban,created_at}]}` |
| POST | `/api/saran` | Tidak | `{success, message}` 201 |

**Keterbatasan yang teridentifikasi:**
- Tidak ada versi `/api/v1`.
- Tidak ada token; `auth()->id()` pada `POST /api/saran` selalu null.
- Tidak ada endpoint register/login/profile/logout.
- Tidak ada subscribe, checklist, settings, device token.
- `GET /api/muscles/{slug}` menggabungkan otot + gerakan; target memisahkan movements dan mendukung filter tipe.
- Tidak ada pencarian FAQ.
- Tidak ada envelope `{data, meta, message}`.

---

## 3. Target Endpoint `/api/v1` (18 Endpoint)

Kolom **Status** merujuk implementasi Laravel Sprint 0.

### 3.1 Auth dan Profil (6 endpoint)

#### POST `/api/v1/auth/register`
- Auth: publik
- Request:
```json
{
  "name": "Budi Santoso",
  "email": "budi@example.com",
  "password": "********",
  "password_confirmation": "********"
}
```
- Response target: `201` dengan data pengguna dan token.
- Status: **belum ada**.

#### POST `/api/v1/auth/login`
- Auth: publik
- Request: `email`, `password`
- Response target: token Sanctum + data pengguna.
- Status: **belum ada**.

#### POST `/api/v1/auth/forgot-password`
- Auth: publik
- Request: `email`
- Response target: pesan netral bahwa instruksi dikirim jika email terdaftar.
- Status: **belum ada**.

#### POST `/api/v1/auth/logout`
- Auth: token
- Aksi: mencabut token aktif.
- Status: **belum ada**.

#### GET `/api/v1/profile`
- Auth: token
- Response target: `id`, `name`, `email`, `avatar_url`, `created_at`.
- Status: **belum ada**.

#### DELETE `/api/v1/profile`
- Auth: token
- Aksi: hapus akun pengguna sesuai BRD.
- Status: **belum ada**.

### 3.2 Katalog Otot dan Gerakan (3 endpoint)

#### GET `/api/v1/muscles`
- Auth: publik; token opsional untuk mobile
- Response target:
```json
{
  "data": [
    {
      "id": 1,
      "name": "Dada",
      "slug": "dada",
      "description": "Otot pectoralis...",
      "icon_path": null
    }
  ],
  "meta": null,
  "message": "OK"
}
```
- Status: **ada di `/api/muscles`**, bentuk respons lama.

#### GET `/api/v1/muscles/{slug}/movements`
- Auth: publik; token opsional untuk mobile
- Query: `type=gym|home` (opsional)
- Response target: daftar `id`, `title`, `slug`, `type`, `description`, `image`.
- Catatan: schema saat ini hanya mendukung `gym` dan `home`; nilai `both` pada BRD belum ada di database.
- Status: **belum ada sebagai endpoint terpisah**; data saat ini menempel di `GET /api/muscles/{slug}`.

#### GET `/api/v1/movements/{slug}`
- Auth: publik; token opsional untuk mobile
- Response target:
  - `id`, `title`, `slug`, `type`, `description`
  - `guide`, `common_mistakes`
  - `video_url`, `video_id`
  - `image`
  - `muscle_group`: `{id,name,slug}`
  - `equipments`: `[{id,name}]`
- Status: **ada di `/api/workouts/{slug}`**, path berbeda dan konten HTML.

### 3.3 Template Jadwal dan Checklist (5 endpoint)

#### GET `/api/v1/schedule-templates`
- Auth: publik; token opsional untuk mobile
- Response target: `id`, `nama_template`, `slug`, `deskripsi`, `jumlah_hari_per_minggu`.
- Status: **ada di `/api/schedules`**.

#### GET `/api/v1/schedule-templates/{slug}`
- Auth: publik; token opsional untuk mobile
- Response target:
```json
{
  "data": {
    "id": 1,
    "nama_template": "Full Body 3x Seminggu",
    "slug": "full-body-3x-seminggu",
    "deskripsi": "...",
    "jumlah_hari_per_minggu": 3,
    "hari": [
      {
        "id": 1,
        "nama_hari": "Hari 1 — Push",
        "urutan_hari": 1,
        "gerakan": [
          {
            "id": 1,
            "urutan": 1,
            "title": "Barbell Bench Press",
            "slug": "barbell-bench-press"
          }
        ]
      }
    ]
  },
  "meta": null,
  "message": "OK"
}
```
- Status: **ada di `/api/schedules/{slug}`**, belum ada envelope final.

#### POST `/api/v1/schedule-templates/{slug}/subscribe`
- Auth: token
- Aksi target:
  - Membuat/mengaktifkan `langganan_jadwal` unik `(user_id, template_jadwal_id)`.
  - Membuat baris checklist untuk seluruh hari/detail gerakan template.
- Response target: status langganan dan jumlah checklist yang dibuat.
- Status: **belum ada**; route web `POST /jadwal/{slug}/subscribe` membuat baris checklist level hari.

#### GET `/api/v1/checklists`
- Auth: token
- Response target: checklist pengguna beserta `synced_at`.
- Item minimal:
  - `id`
  - `hari_jadwal_id`
  - `detail_jadwal_id`
  - `is_checked`
  - `checked_at`
  - `client_updated_at`
  - `synced_at`
- Status: **belum ada**; backend saat ini hanya menyimpan level hari dan tidak memiliki `detail_jadwal_id`, `client_updated_at`, atau `synced_at`.

#### POST `/api/v1/checklists/sync`
- Auth: token
- Request target:
```json
{
  "items": [
    {
      "hari_jadwal_id": 1,
      "detail_jadwal_id": 10,
      "is_checked": true,
      "client_updated_at": "2026-12-09T10:15:00+07:00"
    }
  ]
}
```
- Aturan:
  - Kunci unik: `(user_id, hari_jadwal_id, detail_jadwal_id)`.
  - Konflik diselesaikan *last-write-wins* berdasarkan `client_updated_at`.
  - Server mengisi `synced_at`.
  - Server mengembalikan state kanonik agar klien dapat memperbarui cache.
- Status: **belum ada**.

### 3.4 FAQ, Feedback, Settings (3 endpoint)

#### GET `/api/v1/faqs?search=`
- Auth: publik
- Query: `search` opsional
- Response target: FAQ `is_published=true`, urut terbaru; `id`, `pertanyaan`, `jawaban`, `created_at`.
- Status: **ada di `/api/faq`**, belum ada search dan belum envelope final.

#### POST `/api/v1/feedback`
- Auth: token
- Request:
```json
{
  "kategori": "Teknis",
  "pesan": "Pesan minimal 10 karakter."
}
```
- Kategori valid: `Teknis`, `Kritik Video/Deskripsi`, `Saran Gerakan Baru`.
- Batas: 3 kali/jam/IP.
- Response target: `201` + pesan konfirmasi.
- Status: **ada di `/api/saran`**, tetapi tanpa token dan memakai path lama.

#### GET `/api/v1/settings/public`
- Auth: publik
- Response target:
  - `nama_website`, `logo`, `favicon`
  - `hero_title`, `hero_subtitle`, `hero_background_url`
  - `nomor_whatsapp_admin`, `email_admin`
  - `alamat_fisik`, `jam_operasional`, `deskripsi_singkat_website`
  - `stats`: `total_workouts`, `total_muscles`, `total_schedules`
- Status: **belum ada endpoint**; data tersedia di tabel `pengaturan_website` dan statistik dihitung `HomeController`.
- Catatan D8: mekanisme *minimum app version* **belum diputuskan**. Tidak ada endpoint, field respons, atau konfigurasi final yang ditetapkan di dokumen ini. Jangan menambah field atau endpoint versi minimum sampai D8 disetujui. Implementasi *version check* juga tidak termasuk Sprint 1.

### 3.5 Device Token (1 endpoint, Reserved v1.1)

#### POST `/api/v1/device-tokens`
- Auth: token
- Request target: `fcm_token`, `platform`.
- Status: **belum ada**; disiapkan untuk push notification v1.1 dan belum dipakai v1.2.

---

## 4. Ringkasan Kesesuaian

| Kelompok | Target | Tersedia sekarang | Gap |
|---|---|---|---|
| Auth dan profil | 6 | 0 | Semua belum ada |
| Katalog | 3 | 3 parsial | Path, filter, bentuk respons |
| Jadwal dan checklist | 5 | 2 parsial | Subscribe, GET checklist, sync belum ada |
| FAQ, feedback, dan settings | 3 | 2 parsial | Search, token feedback, dan settings belum ada |
| Device token | 1 | 0 | Reserved v1.1 |
| **Total** | **18** | **7 endpoint lama** | **Belum `/api/v1`, belum Sanctum** |

**Rincian 7 endpoint lama terhadap kelompok target:** katalog 3 endpoint (`/api/muscles`, `/api/muscles/{slug}`, `/api/workouts/{slug}`), jadwal 2 endpoint (`/api/schedules`, `/api/schedules/{slug}`), FAQ/feedback 2 endpoint (`/api/faq`, `/api/saran`). Tidak ada endpoint auth/profil, checklist, settings, atau device token.

---

## 5. Model Data Kontrak

### 5.1 User

| Field | Tipe | Catatan |
|---|---|---|
| `id` | integer | |
| `name` | string | |
| `email` | string | unik |
| `avatar_url` | string/null | |
| `created_at` | ISO 8601 | |

Password tidak pernah dikembalikan.

### 5.2 Muscle

| Field | Tipe |
|---|---|
| `id` | integer |
| `name` | string |
| `slug` | string |
| `description` | string/null |
| `icon_path` | string/null |

### 5.3 Workout / Movement

| Field | Tipe | Catatan |
|---|---|---|
| `id` | integer | |
| `title` | string | |
| `slug` | string | |
| `type` | `gym` atau `home` | `both` belum didukung schema |
| `description` | string/null | |
| `guide` | string/null | HTML; dirender sebagai teks kaya (D9 final) |
| `common_mistakes` | string/null | HTML; dirender sebagai teks kaya (D9 final) |
| `video_url` | string/null | |
| `video_id` | string/null | diturunkan dari URL YouTube; klien hanya menerima 11 karakter `[A-Za-z0-9_-]` |
| `image` | string/null | URL absolut |
| `muscle_group` | object | `{id,name,slug}` |
| `equipments` | array | `[{id,name}]`; diparse, belum dirender |

### 5.4 Schedule

| Field | Tipe |
|---|---|
| `id` | integer |
| `nama_template` | string |
| `slug` | string |
| `deskripsi` | string/null |
| `jumlah_hari_per_minggu` | integer |
| `hari` | array |

Item `hari`: `id`, `nama_hari`, `urutan_hari`, `gerakan`.
Item `gerakan`: `id`, `urutan`, `title`, `slug`.

### 5.5 Checklist

| Field | Tipe | Catatan |
|---|---|---|
| `id` | integer | |
| `hari_jadwal_id` | integer | |
| `detail_jadwal_id` | integer | **baru**, D3 |
| `is_checked` | boolean | |
| `checked_at` | ISO 8601/null | |
| `client_updated_at` | ISO 8601 | **baru**, D3 |
| `synced_at` | ISO 8601/null | **baru**, D3 |

### 5.6 FAQ

`id`, `pertanyaan`, `jawaban`, `created_at`.

### 5.7 Feedback

`id`, `kategori`, `pesan`, `status`, `created_at` (respons yang dikembalikan ke mobile cukup status dan pesan konfirmasi; detail moderasi hanya untuk admin).

---

## 6. Alur Sinkronisasi Checklist

```text
Klien offline:
1. Pengguna mencentang detail gerakan.
2. UI langsung berubah (optimistic).
3. Item disimpan ke outbox dengan client_updated_at.
4. Saat koneksi tersedia, kirim batch ke /checklists/sync.
5. Server membandingkan client_updated_at dengan data tersimpan.
6. Item dengan timestamp terbaru menang (last-write-wins).
7. Server mengisi synced_at dan mengembalikan state kanonik.
8. Klien menghapus item yang sudah tersinkron dan memperbarui cache.
```

**Kasus khusus:**
- `401`: login ulang; outbox dipertahankan.
- `422`: item tidak valid; jangan hapus outbox; tampilkan error.
- `429`: retry dengan backoff.
- `5xx`/timeout: retry dengan backoff; outbox tetap.
- Konflik antarperangkat: timestamp terbaru menang; server tetap sumber kebenaran.

---

## 7. GraphQL (Belum Final)

- Wajib terintegrasi di Laravel.
- Endpoint, schema, autentikasi, dan konsumen **belum diputuskan** (D6).
- GraphQL tidak boleh menduplikasi business logic Laravel.
- Mobile tetap memakai REST sesuai BRD; GraphQL tidak menjadi dependency Sprint 1–6.
- Kontrak GraphQL akan ditambahkan ke dokumen ini setelah D6 disetujui.

---

## 8. FastAPI (Belum Final)

- Service Python independen; fungsi bisnis **belum ditentukan** (D7).
- Tidak boleh mengakses database Laravel langsung tanpa approval.
- Pola integrasi yang perlu diputuskan:
  - arah komunikasi (Laravel → FastAPI atau sebaliknya),
  - autentikasi service,
  - format request/response,
  - timeout, retry, idempotency,
  - deployment dan observability.
- Tidak ada endpoint FastAPI yang menjadi bagian kontrak mobile sampai use case disetujui.

---

## 9. Catatan Kompatibilitas dan Perubahan Kontrak

1. Endpoint lama `/api` dipertahankan selama transisi.
2. `/api/v1` ditambahkan tanpa menghapus `/api` pada Sprint 6.
3. Flutter hanya perlu mengubah base URL.
4. Setiap perubahan field, path, atau status code wajib diperbarui di dokumen ini sebelum implementasi.
5. Kontrak ini belum final untuk bagian yang bertanda “target”, “belum ada”, atau “D6/D7”. D9 sudah final sejak Sprint 4.
