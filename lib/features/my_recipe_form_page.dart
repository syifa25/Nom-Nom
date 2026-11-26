
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nom_nom/service/my_recipe_service.dart';
import 'package:nom_nom/theme/app_colors.dart';

class MyRecipeFormPage extends StatefulWidget {
  const MyRecipeFormPage({super.key});

  @override
  State<MyRecipeFormPage> createState() => _MyRecipeFormPageState();
}

class _MyRecipeFormPageState extends State<MyRecipeFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _picker = ImagePicker();

  final _ingredients = [TextEditingController()];
  final _tools = [TextEditingController()];
  final _steps = [TextEditingController()];

  Uint8List? _imageBytes;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    for (final list in [_ingredients, _tools, _steps]) {
      for (final controller in list) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.coral),
              title: const Text('Pilih dari Galeri'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.coral),
              title: const Text('Ambil Foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source == null || !mounted) return;

    try {
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1400,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;

      setState(() => _imageBytes = bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memilih foto. Coba lagi.')),
      );
    }
  }

  void _addField(List<TextEditingController> list) {
    setState(() => list.add(TextEditingController()));
  }

  void _removeField(List<TextEditingController> list, int index) {
    if (list.length == 1) {
      list.first.clear();
    } else {
      list.removeAt(index).dispose();
    }
    setState(() {});
  }

  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate()) return;

    final ingredients = _getValues(_ingredients);
    final tools = _getValues(_tools);
    final steps = _getValues(_steps);

    if (ingredients.isEmpty || steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi minimal satu bahan dan satu langkah memasak.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await MyRecipeService.instance.addRecipe(
        MyRecipe(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: _nameController.text.trim(),
          imagePath: _imageBytes == null ? null : base64Encode(_imageBytes!),
          ingredients: ingredients,
          tools: tools,
          steps: steps,
          createdAt: DateTime.now(),
        ),
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Resep gagal disimpan. Coba lagi.')),
      );
    }
  }

  List<String> _getValues(List<TextEditingController> list) =>
      list.map((e) => e.text.trim()).where((e) => e.isNotEmpty).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        backgroundColor: AppColors.bgPage,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.brown),
          onPressed: _isSaving ? null : () => Navigator.pop(context),
        ),
        title: const Text(
          'Tambah Resep',
          style: TextStyle(
            color: AppColors.brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            _sectionTitle('Foto Resep'),
            const Text(
              'Opsional • Tambahkan foto hasil masakanmu',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 10),
            _photoPicker(),

            const SizedBox(height: 22),
            _sectionTitle('Nama Resep'),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration('Contoh: Nasi Goreng Rumahan'),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Nama resep harus diisi'
                      : null,
            ),

            const SizedBox(height: 22),
            _sectionTitle('Bahan-bahan'),
            _buildFields(
              _ingredients,
              'Masukkan bahan, misalnya 2 butir telur',
            ),

            const SizedBox(height: 22),
            _sectionTitle('Alat yang Digunakan'),
            _buildFields(
              _tools,
              'Masukkan alat, misalnya wajan',
            ),

            const SizedBox(height: 22),
            _sectionTitle('Langkah-langkah'),
            _buildFields(
              _steps,
              'Tuliskan langkah memasak',
              multiline: true,
            ),

            const SizedBox(height: 28),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveRecipe,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.coral,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Simpan Resep',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoPicker() {
    return InkWell(
      onTap: _isSaving ? null : _pickImage,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 170,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8D8C8)),
        ),
        child: _imageBytes == null
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined,
                      color: AppColors.coral, size: 35),
                  SizedBox(height: 8),
                  Text(
                    'Tambah Foto',
                    style: TextStyle(
                      color: AppColors.brown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(_imageBytes!, fit: BoxFit.cover),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton.filled(
                        onPressed: () => setState(() => _imageBytes = null),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.coral,
                        ),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildFields(
    List<TextEditingController> controllers,
    String hint, {
    bool multiline = false,
  }) {
    return Column(
      children: [
        ...List.generate(controllers.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Row(
              crossAxisAlignment: multiline
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                if (multiline)
                  Padding(
                    padding: const EdgeInsets.only(top: 15, right: 8),
                    child: Text(
                      '${index + 1}.',
                      style: const TextStyle(
                        color: AppColors.coral,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                Expanded(
                  child: TextField(
                    controller: controllers[index],
                    textCapitalization: TextCapitalization.sentences,
                    minLines: multiline ? 2 : 1,
                    maxLines: multiline ? 4 : 1,
                    decoration: _decoration(hint),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  onPressed: () => _removeField(controllers, index),
                  icon: Icon(
                    Icons.remove_circle_outline,
                    color: Colors.red.shade300,
                  ),
                ),
              ],
            ),
          );
        }),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _addField(controllers),
            icon: const Icon(Icons.add_circle_outline, size: 19),
            label: const Text('Tambah'),
            style: TextButton.styleFrom(foregroundColor: AppColors.coral),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          title,
          style: const TextStyle(
            color: AppColors.brown,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

  InputDecoration _decoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: Colors.black38),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFE8D8C8)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFE8D8C8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: AppColors.coral,
            width: 1.5,
          ),
        ),
      );
}
