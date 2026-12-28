# RESTful API Lab (Flutter)

Aplikasi latihan CRUD sederhana menggunakan Flutter dan resource `posts` pada MockAPI.io.

## Operasi yang tersedia

| Aksi aplikasi | HTTP | Endpoint | Fungsi |
| --- | --- | --- | --- |
| Saat aplikasi dibuka / tarik untuk refresh | `GET` | `/posts?limit=20` | Mengambil daftar post |
| Tombol **Tambah Post** | `POST` | `/posts` | Membuat post; server membuat ID |
| Tombol edit pada post | `PUT` | `/posts/{id}` | Mengubah judul dan isi post |
| Tombol hapus pada post | `DELETE` | `/posts/{id}` | Menghapus post setelah konfirmasi |

Request POST dan PUT dikirim sebagai JSON dengan `Content-Type: application/json`. Riwayat request dan status HTTP dapat dilihat lewat ikon terminal di AppBar.

## Menyiapkan MockAPI.io

1. Masuk ke [mockapi.io](https://mockapi.io/) dan buat akun / login.
2. Buat project baru, lalu buat resource bernama **`posts`** (gunakan huruf kecil). Endpoint resource harus berakhiran `/posts`.
3. Tambahkan field yang dipakai aplikasi:
   - `userId` — Number atau String; aplikasi mengirim nilai `1` secara default.
   - `title` — String.
   - `body` — String.
   - Jangan menambahkan `id` secara manual bila MockAPI sudah membuat field ID bawaan. API dipakai untuk mengembalikan ID tersebut.
4. Di halaman resource, salin base URL project. Bentuk lengkap endpoint harus seperti `https://<project-id>.mockapi.io/posts`.
5. Buka `lib/services/api_service.dart`, lalu ganti nilai `baseUrl` pada sumber `MockApiSource.mockApi` dengan base URL project milikmu (tanpa `/posts` di akhir). Jangan mengubah akhiran endpoint resource menjadi selain `posts` kecuali nama resource itu juga diubah dalam kode.
6. Jalankan aplikasi dan coba tambah, edit, lalu hapus sebuah post. Tekan refresh untuk mengambil ulang data dari server. Perubahan MockAPI disimpan pada resource, jadi data dapat tetap ada setelah aplikasi ditutup.

> Project MockAPI yang sudah tertulis di konfigurasi aplikasi adalah contoh endpoint saat ini. Jika project itu bukan milikmu atau resource `/posts` tidak tersedia, gantilah dengan base URL dari project MockAPI milikmu sesuai langkah 4–5.

## Menjalankan dan menguji

Jalankan `flutter pub get`, kemudian `flutter run`. Untuk pengujian unit/widget, jalankan `flutter test`.
