# NomNom 

**Masak jadi lebih mudah.**
 
**Aplikasi Release:**   NNT TINGGAL MASUKKAN KALO DAH RELEASE 
[Unduh APK Android (Release Terbaru)](https://github.com/syifa25/Nom-Nom/releases)

Memasak adalah aktivitas sehari-hari yang sering membutuhkan perencanaan, terutama dalam menentukan menu. Banyak orang punya bahan makanan di rumah tetapi bingung mengolahnya menjadi masakan yang tepat, apalagi dengan alat masak yang terbatas seperti yang dialami anak kos dan dengan pengetahuan resep yang masih minim. Mencari resep secara manual di internet pun memakan waktu karena pengguna harus menyesuaikannya sendiri dengan bahan yang tersedia.

Karena itu, dikembangkan **NomNom**, aplikasi *mobile* yang dirancang untuk membantu ibu rumah tangga, mahasiswa, pekerja, hingga pemula menemukan inspirasi menu harian secara cepat dan praktis. NomNom merekomendasikan resep yang sesuai dengan bahan, alat masak, dan jumlah porsi yang dimiliki, memandu proses memasak lewat bahan bertakaran, langkah demi langkah, dan tips di setiap resep, serta dilengkapi **Chef AI** untuk menjawab pertanyaan seputar memasak kapan saja.

---

## Fitur Utama

| Fitur | Manfaat untuk Anda |
| :--- | :--- |
| **Akun & Sesi** | Daftar dengan nama, email, dan *password*, lalu masuk memakai email dan *password*. Sesi *login* tersimpan sehingga pengguna yang sudah masuk langsung dibawa ke beranda tanpa *login* ulang setiap membuka aplikasi. |
| **Beranda, Pencarian & Kategori** | Menyapa pengguna dengan namanya dan menampilkan 20 menu pilihan lengkap dengan foto, *rating*, waktu memasak, dan kategori. Menu dapat difilter berdasarkan kategori (`Semua`, `Sarapan`, `Makanan utama`, `Camilan`) dan dicari lewat nama masakan pada kolom pencarian dengan tampilan jumlah resep yang cocok. |
| **Detail Resep** | Menampilkan foto, kategori, waktu memasak, *rating*, dan jumlah porsi, daftar bahan beserta takarannya (dikelompokkan, misalnya bumbu halus), langkah pembuatan bernomor, serta tips khusus untuk setiap menu agar pemula mudah mengikutinya. |
| **Buat Resep dengan AI** | Tekan tombol di tengah bilah navigasi untuk memilih bahan yang dimiliki, alat masak yang tersedia, dan jumlah porsi. AI kemudian memberikan rekomendasi resep yang sesuai dengan kondisi dapur Anda. |
| **Chef AI** | Obrolan interaktif dengan asisten AI berbasis OpenAI untuk bertanya apa saja seputar memasak—mulai dari teknik, bahan pengganti, hingga meminta saran menu dari bahan yang dimiliki. |
| **Favorit** | Simpan resep dengan menekan ikon hati pada kartu resep, lalu lihat dan kelola daftarnya di halaman **Favorit**. Menekan ikon hati sekali lagi menghapus resep dari favorit, dan menekan kartu membuka detail resepnya. |
| **Meal Plan (Rencana Masak)** | Dari halaman detail resep, tambahkan resep ke *Meal Plan* dengan memilih hari (hari ini sampai enam hari ke depan) dan waktu makan (*Sarapan*, *Makan Siang*, atau *Makan Malam*). Daftar rencana tampil per hari di halaman **Profil**, bisa dibuka untuk melihat detail resepnya, dan bisa dihapus (resep yang sama tidak bisa ditambahkan dua kali pada hari dan waktu makan yang sama). |
| **Resep Saya** | Buat, tulis, dan kelola resep buatan sendiri melalui formulir di halaman kreasi pribadi sehingga resep andalan atau resep keluarga tersimpan rapi. |
| **Profil & Tema** | Ganti foto profil dari galeri atau kamera, ubah nama, sesuaikan preferensi tampilan, dan keluar dari akun kapan saja. |

---

## 📱 Cara Menggunakan

1. **Daftar atau masuk.** Buat akun dengan nama, email, dan *password* (atau masuk dengan akun yang sudah terdaftar). Setelah itu aplikasi menyimpan sesi *login* Anda.
2. **Jelajahi resep di Beranda.** Cari nama masakan atau pilih kategori (`Semua`, `Sarapan`, `Makanan utama`, `Camilan`), lalu ketuk kartu resep untuk melihat bahan bertakaran, langkah pembuatan, dan tips. Ketuk ikon hati untuk menyimpannya ke **Favorit**.
3. **Buat resep dari bahan yang ada.** Ketuk tombol di tengah bilah navigasi, pilih bahan dan alat masak yang tersedia serta jumlah porsi, lalu lihat rekomendasi resep dari AI.
4. **Tanya Chef AI.** Buka tab **Chat AI** dan ketik pertanyaan Anda seputar memasak, misalnya *"Apa pengganti santan?"* atau minta ide olahan dari bahan yang ada.
5. **Rencanakan menu.** Di halaman detail resep, ketuk **Tambah ke Meal Plan**, pilih hari dan waktu makan, lalu buka daftarnya di **Profil → Rencana Masak**.
6. **Atur profil.** Buka tab **Profil** untuk mengganti foto profil (kamera/galeri), mengubah nama, atau keluar dari akun.

---

## 🔒 Privasi & Keamanan Data

* **Akun dikelola Supabase Auth:** *Password* tidak disimpan sebagai teks biasa, dan komunikasi antara aplikasi dengan server berjalan melalui protokol aman HTTPS.
* **Pertanyaan ke Chef AI diproses oleh OpenAI:** Teks yang Anda kirim pada fitur **Chef AI** dan **Buat Resep dengan AI** dikirim ke layanan OpenAI untuk menghasilkan jawaban/rekomendasi. Hindari memasukkan data pribadi yang sensitif saat berkonsultasi.
* **Katalog resep tersimpan di dalam aplikasi:** Resep bawaan beserta fotonya berada di dalam aplikasi sehingga tetap dapat dibuka tanpa koneksi internet. Fitur *login*, *Chef AI*, dan rekomendasi AI membutuhkan koneksi internet.
* **API key tidak disimpan di repository:** *API key* OpenAI diberikan saat proses *build* atau saat menjalankan aplikasi, bukan di-*hardcode* di repository GitHub.
* **Keluar kapan saja:** Anda dapat mengakhiri sesi akun kapan saja melalui halaman **Profil**.

---

## 🗄️ Data

| Data | Lokasi | Isi |
| :--- | :--- | :--- |
| **Akun pengguna** | Supabase Auth | Email, *password* (di-*hash* oleh Supabase), dan sesi *login* |
| **Katalog resep** | Di dalam aplikasi (`recipe_data.dart`, `assets/Menu/`) | 20 menu: nama, kategori, waktu memasak, *rating*, foto, bahan bertakaran, langkah pembuatan, dan tips |
| **Gambar bahan & alat masak** | Di dalam aplikasi (`assets/ingredients/`, `assets/cooking_tools/`) | Pilihan bahan makanan dan alat masak untuk alur **Buat Resep dengan AI** |
| **Favorit** | Penyimpanan aplikasi / layanan data *(sesuaikan jika memakai tabel khusus)* | Daftar resep yang ditandai favorit oleh pengguna |
| **Meal Plan** | `meal_plan_service.dart` *(dan penyimpanan terkait)* | Jadwal resep berdasarkan hari dan waktu makan |
| **Resep Saya** | `my_recipe_service.dart` *(dan penyimpanan terkait)* | Resep buatan sendiri yang dikelola pengguna |
| **Riwayat chat** | Sesi obrolan / layanan AI *(sesuaikan atau hapus baris ini jika tidak disimpan)* | Percakapan dan saran resep bersama **Chef AI** |

---

**Tim Pengembang:**

| Nama | NIM |
| :--- | :--- |
| Umri Marsyifa | 241401029 |
| Badzlina Atika | 241401113 |
| Bella Richa | 241401137 |