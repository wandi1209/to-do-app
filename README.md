# To-Do

Aplikasi manajemen tugas pribadi untuk Android. Setiap tugas hidup di satu dari
empat kolom board — Backlog, To Do, On Progress, Done — sementara **Archive
sengaja dikeluarkan dari board**: mengarsipkan itu keputusan menyimpan, bukan
langkah yang dilewati tiap hari.

Kategori dipakai untuk mengelompokkan tugas, tapi **namanya disalin ke tugasnya**,
bukan dirujuk. Menghapus sebuah kategori karena itu tidak pernah menghapus label
yang sudah menempel di pekerjaan yang pernah diisi ke situ — dan mengganti
namanya menulis ulang semua salinan itu dalam satu batch, karena salah tulis
memang salah di semua tempat.

Tugas yang berulang membuka salinannya sendiri begitu ditandai selesai, dan
pengingat deadline dijadwalkan langsung di perangkat, tanpa server tambahan.

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Firestore%20%2B%20Auth-FFCA28?logo=firebase&logoColor=black)
![Android](https://img.shields.io/badge/Android-7.0%2B-3DDC84?logo=android&logoColor=white)
![bloc](https://img.shields.io/badge/state-flutter__bloc-16181C)

## Instal di Android

Unduh [APK dari GitHub Releases](https://github.com/wandi1209/to-do-app/releases/latest), buka berkasnya, lalu pilih **Instal**. Jika diminta, izinkan pemasangan dari sumber tersebut.

## Tangkapan layar

| Tasks | Due |
|---|---|
| ![Tasks](docs/screenshots/01-tasks.png) | ![Due](docs/screenshots/02-due.png) |
| Board empat kolom dengan jumlah per status, plus tab **Due** yang mengumpulkan yang terlambat, hari ini, dan besok. | Deadline dikelompokkan jadi Overdue / Today / Tomorrow, apa pun kolomnya. |

| Kategori | Progress |
|---|---|
| ![Kategori](docs/screenshots/03-kategori.png) | ![Progress](docs/screenshots/04-progress.png) |
| Tiap kategori melaporkan berapa tugas yang masih terbuka, dan menandai mana yang default. | Streak, jumlah selesai hari ini, dan grafik tujuh hari terakhir. |

| Profil | Pengingat |
|---|---|
| ![Profil](docs/screenshots/05-profil.png) | ![Pengingat](docs/screenshots/06-pengingat.png) |
| Rekap jumlah per status, pintu masuk ke Archive, dan status pengingat. | Berapa hari sebelumnya dan jam berapa, plus jumlah yang benar-benar terjadwal. |

## Fitur

- **Board empat kolom.** Backlog, To Do, On Progress, Done — dengan geser ke
  kanan untuk memajukan satu langkah. Done adalah ujungnya; Archive di luar board.
- **Tab Due.** Jawaban untuk "apa yang harus dikerjakan sekarang", dikelompokkan
  jadi Overdue / Today / Tomorrow tanpa peduli kolomnya.
- **Geser untuk bertindak.** Geser kanan memajukan status, geser kiri menghapus —
  lengkap dengan **Undo** lewat snackbar.
- **Kategori dengan label yang bertahan.** Hapus kategorinya, tugasnya tetap
  membawa namanya. Ganti nama kategorinya, semua tugas ikut berubah.
- **Tugas berulang.** Harian, mingguan, atau bulanan; selesai satu langsung
  membuka kemunculan berikutnya dengan deadline yang dimajukan.
- **Pecah tugas.** Satu tugas jadi beberapa dalam satu tulis atomik.
- **Deadline & pengingat.** Notifikasi lokal di perangkat, waktunya bisa diatur.
- **Progress.** Streak harian, hitungan tujuh hari bergulir, dan grafik per hari.
- **Login Google.** Data tersimpan di akun, selamat walau aplikasi dipasang ulang.

## Teknologi

| Lapisan | Pilihan |
|---|---|
| UI | Flutter 3.47 · Dart 3.13 (Material 3) |
| Manajemen state | `flutter_bloc` + `equatable` |
| Backend | Firebase — Cloud Firestore, Authentication |
| Autentikasi | Google Sign-In (`google_sign_in` 7.x) |
| Notifikasi | `flutter_local_notifications`, `timezone` |
| Interaksi | `flutter_slidable` |

Target Android 7.0 (API 24) ke atas, `targetSdk` 36.

## Arsitektur

```
lib/
├── models/       todo, category, task_status, recurrence, task_dates,
│                 task_sorting, task_split, progress_stats, reminder_settings
├── repositories/ auth, todo, category, settings
├── blocs/        auth, todo, category, settings (cubit)
├── services/     reminder_service
├── screens/      login, home_shell, tasks, categories, progress, profile,
│                 archive
├── widgets/      add_task, todo_list, category_filter, category_picker,
│                 description, reminder_settings, rename_category,
│                 rename_task, repeat_picker, split_task
├── theme.dart    palet monokrom, satu tempat
└── app.dart      provider, gate autentikasi
```

Pemisahannya sengaja: **`models/` tidak tahu apa-apa soal widget maupun
Firestore.** Semua aritmetika tanggal — deadline berikutnya, pengelompokan due,
streak, urutan board — adalah fungsi murni yang bisa diuji tanpa emulator dan
tanpa jaringan. `recurrence.dart` dan `progress_stats.dart` adalah contoh
paling jelasnya.

Hanya lapisan `repositories/` yang menyentuh Firebase. Bloc tidak pernah
memanggil `FirebaseFirestore` langsung, sehingga seluruh alur data bisa dibaca
dari satu tempat.

`app.dart` memegang gate autentikasi: sub-pohon untuk pengguna yang sudah masuk
di-`key` dengan `uid`-nya, jadi berpindah akun membuang bloc lama dan membangun
yang bersih — tidak ada tugas yang bocor antar pengguna.

## Model data Firestore

```
users/{uid}                       reminders{enabled, daysBefore, hour}
users/{uid}/categories/{catId}    name, isDefault, createdAt
users/{uid}/todos/{todoId}        title, status, categoryId, categoryName,
                                  description, deadline, completedAt,
                                  repeat, createdAt
```

Semua di bawah dokumen milik user, sehingga satu aturan kepemilikan sudah cukup
untuk memisahkan akun. Aturannya ada di `firestore.rules`, dan ia memeriksa
lebih dari sekadar pemilik: `status` dan `repeat` dibatasi ke id yang dikenal
aplikasi, panjang judul dan nama kategori dicek, dan kategori default dilindungi
dari penghapusan.

## Keputusan yang dijaga

Beberapa aturan di bawah ini gampang dirusak tanpa sadar, dan masing-masing
punya alasan:

- **`categoryName` disimpan, bukan dirujuk.** Tugas menyalin nama kategorinya
  saat diisi. Konsekuensinya, menghapus kategori tidak menyentuh satu pun
  dokumen tugas — tidak ada catatan yang berpindah ke "Tanpa kategori" dan tidak
  ada laporan lama yang berubah. Ini sengaja, dan `firestore.rules` menolak
  kategori default dihapus justru karena itu satu-satunya tempat tugas selalu
  bisa bersandar.
- **Deadline itu tanggal saja.** Komponen waktunya dibuang di mana pun ia
  penting (`dateOnly`). "Today" berarti hari kalender, bukan 24 jam sejak
  sekarang — kalau tidak, tugas yang jatuh tempo tengah malam akan berubah
  statusnya sendiri saat jam berjalan.
- **Menyelesaikan tugas berulang itu atomik.** Satu `batch` menandai salinan
  lama selesai **dan** membuka yang baru. Dua tulis terpisah akan membuka celah
  di mana rangkaian bisa kehilangan sambungan atau melahirkan duplikat. Salinan
  baru mulai di To Do, bukan Backlog: pekerjaan berulang sudah pernah
  ditriase sekali.
- **Pecah tugas memakai timestamp klien.** Potongannya diberi `createdAt` yang
  dimundurkan per indeks, sehingga urutan menurun mengembalikannya persis
  seperti yang diketik. `serverTimestamp` akan membuat semuanya identik dan
  menyerahkan urutan ke id dokumen yang acak.
- **Pengingat disaring lewat signature, bukan dijadwalkan ulang buta.** Setiap
  perubahan tugas dulu memicu `cancelAll` plus penjadwalan ulang semuanya —
  ledakan panggilan platform di main thread yang menghentikan animasi. Kini
  `reminder_service.dart` menghitung tanda tangan dari field yang benar-benar
  membentuk pengingat dan melewati penjadwalan kalau tidak ada yang berubah.
  Menghapus tugas tanpa deadline tidak mengubah jadwal, jadi seharusnya gratis.
- **Setiap tulis dibungkus `_write`.** Firestore di sini fire-and-forget; tanpa
  pembungkus, tulis yang ditolak akan hilang tanpa jejak — baris optimistis
  lenyap di snapshot berikutnya dan tidak ada yang menjelaskan kenapa. Sekarang
  kegagalan selalu sampai ke pengguna sebagai snackbar.
- **Satu stream untuk semua tugas.** `watchTodos` mengambil seluruh koleksi dan
  UI yang menyaring per status, bukan lima query terpisah. Query-nya jadi
  satu-field, jadi tidak perlu composite index di Firestore.
- **Reminder sengaja tidak presisi.** Penjadwalan memakai
  `inexactAllowWhileIdle`, yang menjauhkan aplikasi dari izin exact-alarm —
  izin yang di Android disediakan untuk alarm dan timer. Pengingat boleh meleset
  beberapa menit.

## Menjalankan

### 1. Dependensi

```bash
flutter pub get
```

### 2. Firebase

```bash
firebase login
flutterfire configure --project <project-id>
```

Pilih **Android** saja. Ini menghasilkan `lib/firebase_options.dart` dan
`android/app/google-services.json`.

Lalu di Firebase Console:

- **Authentication → Sign-in method → Google → Enable.** Isi *project support
  email*; kalau dikosongkan, `oauth_client` tidak dibuat dan login pasti gagal.
- **Firestore Database → Create database** (mode production).

### 3. Server client id Google

`google_sign_in` 7.x tidak mau jatuh ke `R.string.default_web_client_id` di
Android — server client id harus diberikan eksplisit, dan nilainya diambil dari
`google-services.json`. Skrip ini yang menyalinnya ke Dart:

```bash
python3 tool/gen_google_client_id.py
```

Jalankan ulang setiap kali selesai `flutterfire configure` atau menyalakan
provider login baru. Kalau hasilnya kosong, `signInWithGoogle` akan menolak
dengan pesan yang menjelaskan langkah mana yang terlewat.

### 4. Daftarkan SHA-1 Android

```bash
keytool -list -v -keystore ~/.android/debug.keystore \
  -alias androiddebugkey -storepass android -keypass android | grep SHA1
```

Tempel hasilnya ke **Project settings → Your apps → Android → Add fingerprint**,
lalu jalankan `flutterfire configure` sekali lagi.

Tanpa SHA-1 terdaftar, kegagalan konfigurasi dilaporkan sebagai **"canceled"** —
kelihatan seperti pengguna membatalkan login, padahal setup-nya yang kurang.
Kalau login gagal di Android, curigai ini lebih dulu. Keystore rilis perlu
didaftarkan terpisah.

### 5. Security rules

```bash
firebase deploy --only firestore:rules
```

### 6. Jalankan

```bash
flutter run
```

## Pengujian

```bash
flutter test
```

72 test, semuanya lulus. Cakupannya ada di lapisan murni: langkah deadline
berulang (termasuk jepitan akhir bulan dan pergantian tahun), pemformatan
tanggal dan waktu pengingat, urutan board dan pengelompokan due, aturan streak,
penyaringan kategori, dan parsing judul hasil pecahan.

Semuanya berjalan tanpa Firebase: tidak butuh akun, jaringan, atau emulator.

## Catatan desain

Tampilannya sengaja monokrom — hitam, abu, putih, tanpa satu pun warna aksen.
Beberapa hal yang mudah dirusak tanpa sadar:

- **Paletnya tinggal di satu tempat.** `theme.dart` mendefinisikan `AppColors`
  dan menurunkannya ke seluruh tema; tidak ada warna literal di widget.
- **Fokus ditandai bobot, bukan warna.** Tanggal yang terlambat adalah
  satu-satunya hal di baris tugas yang boleh menarik perhatian, dan ia
  melakukannya dengan `FontWeight.w700` — bukan merah. Ini keputusan sadar,
  bukan kelupaan.
- **Ikon peluncur digambar di kode.** `tool/gen_app_icon.py` membangun centang
  putih di atas tinta yang sama dengan layar login, sehingga geometrinya tetap
  terikat ke palet dan tidak perlu disimpan sebagai aset.

### Tangkapan layar di atas

Ganti berkas di `docs/screenshots/` dengan tangkapan layarmu sendiri — nama
berkasnya sudah dirujuk README ini.
