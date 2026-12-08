NOM-NOM — PATCH RESEP KOMUNITAS

Patch ini melanjutkan project Nom-Nom yang sudah memakai Supabase dan integrasi Home + Detail resep admin.
Patch tidak mengganti project, tidak mengubah konfigurasi Git, dan tidak menyentuh file lain.

FILE YANG DIGANTI:
- lib/service/my_recipe_service.dart
- lib/service/recipe_service.dart
- lib/features/my_creations_page.dart
- lib/features/home/home_page.dart
- lib/features/home/recipe_detail_page.dart

FILE SQL:
- nom_nom_community_recipes_migration.sql

CARA MEMASANG:
1. Pastikan terminal berada di folder project Nom-Nom yang sekarang.
2. Cek perubahan lokal dulu:
   git status
   Jangan lanjut jika ada file penting yang belum di-backup.
3. Buka Supabase Dashboard > SQL Editor.
4. Jalankan seluruh isi nom_nom_community_recipes_migration.sql satu kali.
   SQL ini menyiapkan tabel alat resep dan policy akses resep komunitas. Tidak menghapus 20 resep admin.
5. Ekstrak isi ZIP ke folder root project Nom-Nom, lalu izinkan hanya lima file Dart di atas untuk ditimpa.
   Jangan mengganti pubspec.yaml, main.dart, folder android/ios, atau folder project lainnya.
6. Jalankan:
   flutter pub get
   flutter analyze
   flutter run

TES FITUR:
- Login ke akun pengguna.
- Buka Profil > Resep Saya > Tambah Resep.
- Isi nama, minimal satu bahan, minimal satu langkah; alat dan foto opsional.
- Simpan. Resep masuk ke tabel recipes dengan source='community'. Foto (jika ada) masuk ke bucket recipe-images.
- Buka Beranda dan tarik daftar resep ke bawah untuk memuat ulang.
- Pastikan resep baru tampil dengan label Komunitas.
- Buka detail dan pastikan bahan, alat, serta langkah tampil.
- Hapus resep dari Profil > Resep Saya, lalu pastikan resep hilang dari Beranda.

CATATAN:
- Resep lokal lama yang tersimpan di SharedPreferences tetap dipertahankan dan tetap muncul di halaman Resep Saya.
- Resep baru saat pengguna login disimpan ke Supabase agar dapat dilihat pengguna lain yang login.
- Jangan commit/push dulu sebelum seluruh tes di atas berhasil.
