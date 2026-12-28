# Wilayah Provinsi API Lab (Flutter)

Aplikasi Flutter mengambil daftar provinsi Indonesia dari API Indonesia. Hanya memakai method **GET**.

## Endpoint

- `GET https://use.apiindonesia.id/api/v1/wilayah/provinsi`
- Header autentikasi: `x-api-key: <API_KEY>`
- API mendukung `page` dan `per_page` (maksimum 100). Aplikasi meminta `page=1&per_page=100`, cukup untuk daftar 38 provinsi menurut dokumentasi.
- Respons sukses menyimpan daftar pada `data`; setiap item dapat memuat `id`, `code`, `name`, `alt_name`, `lat`, `lng`, dan `is_active`.

## Menyiapkan API key

1. Buat atau login akun di [dashboard.apiindonesia.id](https://dashboard.apiindonesia.id), kemudian buat API key baru pada bagian **API Keys**.
2. Jalankan aplikasi menggunakan key baru:

   `flutter run -d chrome --dart-define=API_INDONESIA_API_KEY=API_KEY_BARU`

3. Untuk tes lokal tanpa request ke server: `flutter test`.
4. Jika mendapat `401`, periksa key; jika mendapat `402`, periksa kredit di dashboard.

**Penting:** API key yang sebelumnya dibagikan di percakapan sudah terekspos. Revoke key tersebut sekarang, buat key pengganti, dan gunakan hanya secara lokal. Jangan simpan key di source code atau commit. `--dart-define` tidak menyembunyikan key dari aplikasi client; untuk production, gunakan backend sebagai proxy API.

## Memakai aplikasi

Aplikasi otomatis mengambil daftar provinsi, menampilkan nama, nama alternatif, dan kode wilayah. Tekan item untuk melihat JSON lengkap; tombol refresh mengulang GET; ikon terminal menampilkan log request. Sumber: [dokumentasi API wilayah](https://docs.apiindonesia.id/products/wilayah-kodepos.md).
