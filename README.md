# myportofolio_mobile

[![CI](https://github.com/iD3sk/myportofolio-mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/iD3sk/myportofolio-mobile/actions/workflows/main.yaml)

# Tugas 7

>Jelaskan apa yang dimaksud dengan widget tree pada Flutter dan bagaimana hubungan induk-anak (parent-child) bekerja antar-widget!

1. Widget tree adalah hierarki widget yang building flutter screennya. Setiap widget merepresentasikan component-component UI nya, seperti text, button, spacing, atau layout. Lalu hubungan antar parent-child itu berarti parent mengontrol bagaimana cara menyusun child

<br>

>Sebutkan semua widget yang kamu gunakan dalam proyek ini dan jelaskan fungsinya masing-masing!

2. MyHomePage fungsinya menyusun halaman utama, InfoCard menampilkan satu informasi indentitas, ItemCard menampilkan satu menu yang bisa ditekan

<br>

>Apa fungsi dari widget MaterialApp? Jelaskan mengapa widget ini umumnya digunakan sebagai root widget pada aplikasi Flutter!

3. Widget MaterialApp menyediakan pola tampilan awal dan kerap dijadikan sebagai root agar semua halaman dapat memiliki tampilan atau konfigurasi yang konsisten

<br>

>Jelaskan perbedaan antara StatelessWidget dan StatefulWidget! Kapan kita sebaiknya memilih StatelessWidget dan kapan harus menggunakan StatefulWidget?

4. stateless widget sesuai namanya itu static atau tidak berubah setelah dibuat. Widget ini tidak menyimpan state internal atau data apapun. Oleh karena itu, widget ini cocok digunakan ketika elemen tampilan tidak membutuhkan interaksi dengan pengguna. Sedangkan, Stateful widget adalah kebalikannnya. Widget ini sifatnya dinamis atau bisa berubah-ubah seiring waktu. Widget ini bisa menyimpan state internal dan cocok digunakan ketika element tampilan memiliki interaksi dengan pengguna, contohnya seperti ketika pengguna perlu menekan tombol untuk men-submit form.

<br>

>Apa itu BuildContext dan mengapa penting di Flutter? Bagaimana penggunaannya di dalam metode build?

5. BuildContext adalah object yang dibuat flutter ketika suatu method build() dipanggil. Object ini menunjukkan posisi widget di widget tree, sehingga method build() bisa mengakses informasi atau fasilitas tentang widget terkait. 

<br>

>Jelaskan konsep hot reload di Flutter dan apa perbedaannya dengan hot restart! Kapan kita tidak bisa hanya mengandalkan hot reload dan harus melakukan hot restart atau full restart?

6. Hot reload adalah ketika kita ingin memperbarui code dart dan menjalankan ulang proses build() tanpa mereset state yang ada. bedanya dengan hot restart adalah menjalan ulang aplikasi dart dari main(), sehingga state di memory di reset, tetapi aplikasi tetap berjalan. Pada full restart,  proses menghentikan aplikasi, kemudian melakukan rebuild dan meluncurkan ulang aplikasi.

# Tugas 8

>Jelaskan perbedaan antara Navigator.push(), Navigator.pushReplacement(), dan Navigator.pop(). Metode apa yang digunakan untuk membuka formulir dari kartu aksi? Jelaskan juga bagaimana opsi Home di drawer membawa pengguna kembali ke halaman utama.

1. `Navigator.push()` menambahkan halaman baru ke atas tumpukan dan halaman sebelumnya tetap ada. `Navigator.pushReplacement()` mengganti halaman yang sedang aktif dengan halaman baru. `Navigator.pop()` menutup halaman atau dialog di posisi teratas. Kartu **Tambah Pengalaman** memakai `Navigator.push()` untuk membuka `ExperienceForm`, jadi tombol Back bisa kembali ke halaman utama. Opsi **Home** di `LeftDrawer` memakai `Navigator.pushReplacement()` untuk mengganti halaman aktif dengan `MyHomePage`.

<br>

>Bagaimana susunan Scaffold, AppBar, dan Drawer membantu menjaga struktur halaman tetap konsisten? Berikan satu contoh penggunaan warna tema portofolio di lebih dari satu halaman.

2. `Scaffold` menyediakan tempat untuk `AppBar` di atas, `Drawer` di samping, dan konten utama di `body`. Halaman utama dan halaman formulir memakai `LeftDrawer` yang sama, jadi posisi dan isi menu tetap konsisten. Contohnya, `AppBar` di halaman Tambah Pengalaman dan Tambah Achievement sama-sama menggunakan `Colors.indigo`.

<br>

>Mengapa tata letak tersebut dipilih untuk formulir? Jelaskan peran widget pengatur jarak dan widget penggulir ketika ruang layar terbatas.

3. Saya memakai `Column` supaya field tersusun dari atas ke bawah sesuai urutan pengisian. `Padding` memberi jarak di sekitar tiap field supaya kolom tidak saling menempel. `SingleChildScrollView` membuat form bisa digulir sampai tombol Simpan saat layar kecil atau keyboard sedang terbuka.

<br>

>Apa peran GlobalKey<FormState>, validator, dan validate() saat tombol Simpan ditekan? Berikan satu contoh nilai yang ditolak oleh validasi dan jelaskan mengapa memilih jenis input atau papan ketik saja belum cukup.

4. `GlobalKey<FormState>` memberi tombol Simpan akses ke `FormState`. Saat tombol ditekan, `validate()` menjalankan `validator` pada setiap field. Validator mengembalikan pesan error jika nilai tidak valid dan `null` jika valid. Dialog ringkasan hanya muncul kalau semua field lolos. Contohnya, kolom tautan logo di form Pengalaman menolak `contoh.com/logo.png` karena tidak diawali `http://` atau `https://`. `TextInputType.url` menyesuaikan tombol di keyboard, sementara aturan URL diperiksa oleh validator.


## AI Disclosure

Saya tidak menggunakan AI pada tugas ini

### Tugas 9

1. `@JsonSerializable(fieldRename: FieldRename.snake)` menjaga nama field Dart dan DRF tetap cocok. Misalnya, `startedAt` dikirim sebagai `started_at`. Kalau widget menyusun map sendiri dan mengirim `startedAt`, Django akan menganggap tanggal mulai belum diisi. Dengan `@JsonKey(includeToJson: false)`, Flutter bisa membaca UUID `id` dari respons tanpa ikut mengirimkannya ketika membuat pengalaman. Django yang menetapkan UUID tersebut.

2. `initState()` membuat satu `Future` saat halaman daftar dibuka. Kalau GET dipanggil dari `build()`, rebuild bisa mengirim request lagi dan mengembalikan daftar ke tampilan loading. Tombol Retry dan pull-to-refresh sengaja membuat Future baru. `ApiException` menyimpan status HTTP dan isi respons. Dengan begitu, Flutter bisa membedakan daftar kosong yang berhasil dimuat dari request yang gagal, serta membedakan token kedaluwarsa (401) dari akun tanpa izin menambah pengalaman (403).

3. Saat login lewat web Django, browser menyimpan cookie sesi dan mengirimkannya pada request berikutnya. Operasi tulis lewat sesi juga memakai token CSRF. Di Flutter, `AuthState` menyimpan token DRF di memori dan `ApiClient` mengirim `Authorization: Token <key>` saat menyimpan pengalaman. Saat logout, Django menghapus token dan Flutter mengosongkan sesi lokal. Backend tetap memakai `SessionAuthentication` agar pengguna web yang sudah login bisa memakai sesi browser mereka.

4. Job `build` memakai `very_good_workflows` untuk memasang dependency, menjalankan langkah setup untuk menghasilkan model, memeriksa format Dart, menjalankan `flutter analyze`, dan menjalankan test dengan laporan coverage. Batas minimum coverage di proyek ini adalah 0%. Setelah job itu lulus, `build_apk` membuat ulang model di runner Android, membangun APK release, dan mengunggahnya sebagai `app-release-apk`. Berkas `*.g.dart` diabaikan oleh Git dan analyzer karena isinya diturunkan dari anotasi model. Kedua job menjalankan generator di checkout masing-masing. [Workflow yang digunakan](https://github.com/VeryGoodOpenSource/very_good_workflows/blob/v2/.github/workflows/flutter_package.yml)

#### Menjalankan aplikasi

1. Dari direktori backend Django, aktifkan virtual environment dan jalankan perintah berikut. Buat superuser lokal untuk menguji penambahan pengalaman. Siapa pun bisa membaca daftar dan detail. [Repositori backend Django](https://github.com/iD3sk/portofolio)

   ```sh
   python -m pip install -r requirements.txt
   python manage.py migrate
   python manage.py createsuperuser
   python manage.py runserver 127.0.0.1:8000
   ```

2. Gunakan Flutter 3.47.9, sama dengan versi di GitHub Actions. Dari direktori Flutter, pasang dependency dan hasilkan `lib/models/experience.g.dart`.

   ```sh
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```

3. Untuk Android, hubungkan perangkat atau mulai emulator, lalu jalankan perintah berikut. `adb reverse` meneruskan port 8000 perangkat ke Django di komputer. Untuk Chrome, backend lokal perlu mengizinkan origin Flutter melalui CORS.

   ```sh
   adb reverse tcp:8000 tcp:8000
   flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
   ```

4. Buka **Lihat Pengalaman** untuk membaca daftar dan detail tanpa login. Pilih **Tambah Pengalaman**, login sebagai superuser, isi formulir, lalu pilih **Simpan → Lihat daftar**. Entri yang tersimpan juga tersedia di `/api/v1/experiences/` pada backend.

APK dari GitHub Actions memakai alamat lokal yang sama, sehingga dapat diuji dengan `adb reverse`. Untuk membangun APK yang terhubung ke server publik, isi repository variable `API_BASE_URL` dengan URL HTTPS backend lalu jalankan build baru.

#### AI disclosure untuk Assignment 9

Saya menggunakan OpenAI Codex untuk mencocokkan checklist tugas dengan kode Flutter dan serializer Django, lalu meminta bantuan mengerjakan bagian yang kurang. Codex membantu melengkapi halaman detail, navigasi setelah simpan, pengujian, workflow APK, dan draf jawaban reflektif.
