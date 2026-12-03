import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nom_nom/features/center_notice.dart';
import 'package:nom_nom/features/my_creations_page.dart';
import 'package:nom_nom/service/auth_service.dart';
import 'package:nom_nom/theme/app_colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';
import 'meal_plan_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  Color _swatchColor(AppThemeOption option) {
    switch (option) {
      case AppThemeOption.matcha:
        return const Color(0xFF4F8A5B);
      case AppThemeOption.taro:
        return const Color(0xFF8558B5);
      case AppThemeOption.strawberry:
        return const Color(0xFFDE4B6B);
      case AppThemeOption.coklat:
        return const Color(0xFF7A4928);
      case AppThemeOption.defaultTheme:
        return const Color(0xFFD85A30);
    }
  }

  Color _swatchBg(AppThemeOption option) {
    switch (option) {
      case AppThemeOption.matcha:
        return const Color(0xFFF3F8F1);
      case AppThemeOption.taro:
        return const Color(0xFFF6F2FB);
      case AppThemeOption.strawberry:
        return const Color(0xFFFFF3F5);
      case AppThemeOption.coklat:
        return const Color(0xFFF8F2EC);
      case AppThemeOption.defaultTheme:
        return const Color(0xFFFBEEDA);
    }
  }

  void _showThemePickerDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return ValueListenableBuilder<AppThemeOption>(
          valueListenable: AppThemeController.currentTheme,
          builder: (context, activeTheme, _) {
            return AlertDialog(
              backgroundColor: AppColors.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                'Pilih Tema Aplikasi',
                style: TextStyle(
                  color: AppColors.brown,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: AppThemeOption.values.map((option) {
                  final isSelected = option == activeTheme;
                  final accent = _swatchColor(option);
                  final bg = _swatchBg(option);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: isSelected
                          ? accent.withValues(alpha: 0.12)
                          : bg.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                      child: ListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected
                                ? accent
                                : Colors.black.withValues(alpha: 0.08),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        leading: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: accent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                        ),
                        title: Text(
                          option.label,
                          style: TextStyle(
                            color: AppColors.brown,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(
                          Icons.check_circle_rounded,
                          color: accent,
                        )
                            : null,
                        onTap: () async {
                          await AppThemeController.setTheme(option);
                          if (!dialogContext.mounted) return;
                          Navigator.pop(dialogContext);
                          if (!mounted) return;
                          setState(() {});
                          showCenterNotice(
                            context,
                            message: 'Tema ${option.label} diterapkan',
                            icon: Icons.palette_rounded,
                          );
                        },
                      ),
                    ),
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(
                    'Tutup',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedFile != null && mounted) {
        setState(() {
          _profileImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo_library, color: AppColors.coral),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt, color: AppColors.coral),
                title: const Text('Ambil dari Kamera'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.camera);
                },
              ),
              if (_profileImage != null)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  title: const Text(
                    'Hapus Foto Profil',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() {
                      _profileImage = null;
                    });
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showAccountSettingsDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Pengaturan Akun',
            style: TextStyle(
              color: AppColors.brown,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.brown,
                  ),
                ),
                title: Text(
                  'Ubah Nama Lengkap',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.brown,
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Colors.grey,
                ),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _showEditNameDialog();
                },
              ),
              const Divider(height: 8),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.brown,
                  ),
                ),
                title: Text(
                  'Ganti Password',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.brown,
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Colors.grey,
                ),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _showChangePasswordDialog();
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  void _showEditNameDialog() {
    final nameController = TextEditingController(
      text: AuthService.instance.currentUserName ?? '',
    );
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: !isSaving,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (innerContext, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                'Ubah Nama Lengkap',
                style: TextStyle(
                  color: AppColors.brown,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: TextField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  border: OutlineInputBorder(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                  isSaving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.coral,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                    final newName = nameController.text.trim();
                    if (newName.isEmpty) {
                      showCenterNotice(
                        context,
                        message: 'Nama tidak boleh kosong',
                        icon: Icons.error_outline_rounded,
                      );
                      return;
                    }

                    setDialogState(() => isSaving = true);

                    try {
                      await AuthService.instance.updateProfileName(
                        newName,
                      );
                      if (!mounted) return;
                      Navigator.pop(dialogContext);
                      setState(() {});
                      showCenterNotice(
                        context,
                        message: 'Nama berhasil diperbarui',
                        icon: Icons.check_circle_rounded,
                      );
                    } on AuthException catch (e) {
                      if (!mounted) return;
                      setDialogState(() => isSaving = false);
                      showCenterNotice(
                        context,
                        message: e.message,
                        icon: Icons.error_outline_rounded,
                      );
                    } catch (_) {
                      if (!mounted) return;
                      setDialogState(() => isSaving = false);
                      showCenterNotice(
                        context,
                        message: 'Gagal memperbarui nama',
                        icon: Icons.error_outline_rounded,
                      );
                    }
                  },
                  child: Text(isSaving ? 'Menyimpan...' : 'Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showChangePasswordDialog() {
    final currentPassController = TextEditingController();
    final newPassController = TextEditingController();
    final confirmPassController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: !isSaving,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (innerContext, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                'Ganti Password',
                style: TextStyle(
                  color: AppColors.brown,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: currentPassController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password Lama',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: newPassController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password Baru',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: confirmPassController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Konfirmasi Password Baru',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                  isSaving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.coral,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                    final currentPass = currentPassController.text;
                    final newPass = newPassController.text;
                    final confirmPass = confirmPassController.text;

                    if (currentPass.isEmpty ||
                        newPass.isEmpty ||
                        confirmPass.isEmpty) {
                      showCenterNotice(
                        context,
                        message: 'Semua kolom password wajib diisi',
                        icon: Icons.error_outline_rounded,
                      );
                      return;
                    }

                    if (newPass.length < 6) {
                      showCenterNotice(
                        context,
                        message: 'Password baru minimal 6 karakter',
                        icon: Icons.error_outline_rounded,
                      );
                      return;
                    }

                    if (newPass != confirmPass) {
                      showCenterNotice(
                        context,
                        message: 'Konfirmasi password tidak cocok',
                        icon: Icons.error_outline_rounded,
                      );
                      return;
                    }

                    setDialogState(() => isSaving = true);

                    try {
                      await AuthService.instance.changePassword(
                        currentPassword: currentPass,
                        newPassword: newPass,
                      );
                      if (!mounted) return;
                      Navigator.pop(dialogContext);
                      showCenterNotice(
                        context,
                        message: 'Password berhasil diperbarui',
                        icon: Icons.check_circle_rounded,
                      );
                    } on AuthException catch (e) {
                      if (!mounted) return;
                      setDialogState(() => isSaving = false);
                      showCenterNotice(
                        context,
                        message: e.message,
                        icon: Icons.error_outline_rounded,
                      );
                    } catch (_) {
                      if (!mounted) return;
                      setDialogState(() => isSaving = false);
                      showCenterNotice(
                        context,
                        message: 'Gagal mengubah password',
                        icon: Icons.error_outline_rounded,
                      );
                    }
                  },
                  child: Text(isSaving ? 'Menyimpan...' : 'Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AuthService.instance.isLoggedIn,
      builder: (context, _, __) {
        final supabaseUser = AuthService.instance.currentUser;
        final metaName = supabaseUser?.userMetadata?['full_name'] as String?;

        final rawName = (AuthService.instance.currentUserName != null &&
            AuthService.instance.currentUserName!.trim().isNotEmpty)
            ? AuthService.instance.currentUserName!.trim()
            : (metaName != null && metaName.trim().isNotEmpty)
            ? metaName.trim()
            : (supabaseUser?.email != null &&
            supabaseUser!.email!.isNotEmpty)
            ? supabaseUser.email!.split('@').first
            : 'Pengguna';

        final userName = rawName.isNotEmpty
            ? rawName[0].toUpperCase() + rawName.substring(1)
            : 'Pengguna';

        final userEmail = (AuthService.instance.currentUserEmail != null &&
            AuthService.instance.currentUserEmail!.trim().isNotEmpty)
            ? AuthService.instance.currentUserEmail!.trim()
            : (supabaseUser?.email ?? '-');

        final initialLetter =
        userName.isNotEmpty ? userName[0].toUpperCase() : 'U';

        final activeThemeLabel = AppThemeController.currentTheme.value.label;

        return Scaffold(
          backgroundColor: AppColors.bgPage,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),

                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.coral,
                          backgroundImage: _profileImage != null
                              ? FileImage(_profileImage!) as ImageProvider
                              : null,
                          child: _profileImage == null
                              ? Text(
                            initialLetter,
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _showImageSourceActionSheet,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.brown,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    userName,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brown,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userEmail,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 32),

                  _buildMenuItem(
                    Icons.calendar_month_rounded,
                    'Rencana Masak (Meal Plan)',
                    AppColors.teal,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MealPlanPage(),
                        ),
                      );
                    },
                  ),
                  _buildMenuItem(
                    Icons.menu_book_rounded,
                    'Kreasi Resep',
                    AppColors.coral,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MyCreationsPage(),
                        ),
                      );
                    },
                  ),
                  _buildMenuItem(
                    Icons.palette_outlined,
                    'Tema Aplikasi',
                    AppColors.purple,
                    subtitle: activeThemeLabel,
                    onTap: _showThemePickerDialog,
                  ),
                  _buildMenuItem(
                    Icons.settings_outlined,
                    'Pengaturan Akun',
                    AppColors.brown,
                    onTap: _showAccountSettingsDialog,
                  ),
                  _buildMenuItem(
                    Icons.logout_rounded,
                    'Keluar',
                    AppColors.coral,
                    isLogout: true,
                    onTap: () async {
                      await AuthService.instance.logout();
                      if (!context.mounted) return;
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const LoginPage(),
                        ),
                            (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuItem(
      IconData icon,
      String title,
      Color iconColor, {
        String? subtitle,
        bool isLogout = false,
        VoidCallback? onTap,
      }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.cream,
        ),
      ),
      child: Material(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          leading: Icon(
            icon,
            color: iconColor,
            size: 22,
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isLogout ? iconColor : AppColors.brown,
            ),
          ),
          subtitle: subtitle != null
              ? Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          )
              : null,
          trailing: const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }
}