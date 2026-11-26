import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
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

  final List<TextEditingController> _ingredientControllers = [
    TextEditingController(),
  ];

  final List<TextEditingController> _toolControllers = [
    TextEditingController(),
  ];

  final List<TextEditingController> _stepControllers = [
    TextEditingController(),
  ];

  XFile? _selectedImage;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();

    for (final controller in _ingredientControllers) {
      controller.dispose();
    }

    for (final controller in _toolControllers) {
      controller.dispose();
    }

    for (final controller in _stepControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppColors.coral,
              ),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(sheetContext, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt_rounded,
                color: AppColors.coral,
              ),
              title: const Text('Ambil Foto'),
              onTap: () {
                Navigator.pop(sheetContext, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final image = await _picker.pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 1400,
    );

    if (image != null && mounted) {
      setState(() {
        _selectedImage = image;
      });
    }
  }

  void _addField(List<TextEditingController> controllers) {
    setState(() {
      controllers.add(TextEditingController());
    });
  }

  void _removeField(
    List<TextEditingController> controllers,
    int index,
  ) {
    if (controllers.length == 1) {
      controllers[index].clear();
      setState(() {});
      return;
    }

    final controller = controllers.removeAt(index);
    controller.dispose();

    setState(() {});
  }

  Future<String?> _saveImage() async {
    if (_selectedImage == null) return null;

    final directory = await getApplicationDocumentsDirectory();

    final extension = _selectedImage!.path.split('.').last;
    final fileName =
        'recipe_${DateTime.now().microsecondsSinceEpoch}.$extension';

    final savedFile = await File(_selectedImage!.path).copy(
      '${directory.path}/$fileName',
    );

    return savedFile.path;
  }

  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate()) return;

    final ingredients = _ingredientControllers
        .map((controller) => controller.text.trim())
        .where((value) => value.isNotEmpty)
        .toList();

    final tools = _toolControllers
        .map((controller) => controller.text.trim())
        .where((value) => value.isNotEmpty)
        .toList();

    final steps = _stepControllers
        .map((controller) => controller.text.trim())
        .where((value) => value.isNotEmpty)
        .toList();

    if (ingredients.isEmpty || steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi minimal satu bahan dan satu langkah memasak.'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final imagePath = await _saveImage();

      final recipe = MyRecipe(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        imagePath: imagePath,
        ingredients: ingredients,
        tools: tools,
        steps: steps,
        createdAt: DateTime.now(),
      );

      await MyRecipeService.instance.addRecipe(recipe);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resep gagal disimpan. Coba lagi.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        backgroundColor: AppColors.bgPage,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.brown,
          ),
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
            _buildPhotoPicker(),
            const SizedBox(height: 20),
            _buildSectionTitle('Nama Resep'),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDecoration(
                'Contoh: Nasi Goreng Rumahan',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama resep harus diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 22),
            _buildSectionTitle('Bahan-bahan'),
            _buildDynamicFields(
              controllers: _ingredientControllers,
              hint: 'Masukkan bahan, misalnya 2 butir telur',
              onAdd: () => _addField(_ingredientControllers),
              onRemove: (index) {
                _removeField(_ingredientControllers, index);
              },
              multiline: false,
            ),
            const SizedBox(height: 22),
            _buildSectionTitle('Alat yang Digunakan'),
            _buildDynamicFields(
              controllers: _toolControllers,
              hint: 'Masukkan alat, misalnya wajan',
              onAdd: () => _addField(_toolControllers),
              onRemove: (index) {
                _removeField(_toolControllers, index);
              },
              multiline: false,
            ),
            const SizedBox(height: 22),
            _buildSectionTitle('Langkah-langkah'),
            _buildDynamicFields(
              controllers: _stepControllers,
              hint: 'Tuliskan langkah memasak',
              onAdd: () => _addField(_stepControllers),
              onRemove: (index) {
                _removeField(_stepControllers, index);
              },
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
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Foto Resep'),
        const Text(
          'Opsional • Tambahkan foto hasil masakanmu',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: _isSaving ? null : _pickImage,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 170,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFE8D8C8),
              ),
            ),
            child: _selectedImage == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        color: AppColors.coral,
                        size: 35,
                      ),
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
                        Image.file(
                          File(_selectedImage!.path),
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton.filled(
                            onPressed: () {
                              setState(() {
                                _selectedImage = null;
                              });
                            },
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.coral,
                            ),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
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
  }

  Widget _buildDynamicFields({
    required List<TextEditingController> controllers,
    required String hint,
    required VoidCallback onAdd,
    required ValueChanged<int> onRemove,
    required bool multiline,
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
                    padding: const EdgeInsets.only(
                      top: 15,
                      right: 8,
                    ),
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
                    decoration: _inputDecoration(hint),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  onPressed: () => onRemove(index),
                  tooltip: 'Hapus',
                  icon: Icon(
                    Icons.remove_circle_outline_rounded,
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
            onPressed: onAdd,
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              size: 19,
            ),
            label: const Text('Tambah'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.coral,
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 12,
        color: Colors.black38,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE8D8C8),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE8D8C8),
        ),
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
}