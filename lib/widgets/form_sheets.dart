import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/category.dart';
import '../models/food.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../utils/image_picker_helper.dart';
import 'bidi_text_field.dart';
import 'food_image.dart';

Future<void> showAddCategorySheet(BuildContext context, VoidCallback onSaved) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Theme(
      data: Theme.of(context),
      child: _AddCategorySheet(onSaved: onSaved),
    ),
  );
}

Future<void> showAddFoodSheet(
  BuildContext context,
  List<Category> categories,
  VoidCallback onSaved,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Theme(
      data: Theme.of(context),
      child: _AddFoodSheet(categories: categories, onSaved: onSaved),
    ),
  );
}

Future<void> showEditFoodSheet(
  BuildContext context,
  Food food,
  List<Category> categories,
  VoidCallback onSaved,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Theme(
      data: Theme.of(context),
      child: _EditFoodSheet(food: food, categories: categories, onSaved: onSaved),
    ),
  );
}

class _SheetContainer extends StatelessWidget {
  final String title;
  final Widget child;

  const _SheetContainer({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: SafeArea(
        top: false,
        child: Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.92),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                        style: IconButton.styleFrom(backgroundColor: Colors.grey.shade100),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ImagePickerBox extends StatelessWidget {
  final String? imagePath;
  final bool picking;
  final VoidCallback onPick;

  const _ImagePickerBox({
    required this.imagePath,
    required this.picking,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('وێنە', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
        const SizedBox(height: 8),
        InkWell(
          onTap: picking ? null : onPick,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 128,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 2, style: BorderStyle.solid),
            ),
            clipBehavior: Clip.antiAlias,
            child: picking
                ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                : imagePath != null
                    ? FoodImage(imagePath: imagePath!, height: 128, fit: BoxFit.cover)
                    : const Center(
                        child: Text('وێنە هەڵبژێرە', style: TextStyle(color: AppColors.textMuted)),
                      ),
          ),
        ),
      ],
    );
  }
}

class _AddCategorySheet extends StatefulWidget {
  final VoidCallback onSaved;

  const _AddCategorySheet({required this.onSaved});

  @override
  State<_AddCategorySheet> createState() => _AddCategorySheetState();
}

class _AddCategorySheetState extends State<_AddCategorySheet> {
  final _nameController = TextEditingController();
  XFile? _pickedImage;
  bool _loading = false;
  bool _pickingImage = false;

  Future<void> _pickImage() async {
    if (_pickingImage) return;
    setState(() => _pickingImage = true);
    try {
      final file = await ImagePickerHelper.instance.pickFromGallery();
      if (file == null || !mounted) return;
      setState(() => _pickedImage = file);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('هەڵە لە هەڵبژاردنی وێنە: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  Future<void> _submit() async {
    if (_nameController.text.trim().isEmpty) return;
    setState(() => _loading = true);

    try {
      await DataService.instance.addCategory(
        name: _nameController.text,
        imageFile: _pickedImage,
      );
      if (mounted) {
        Navigator.pop(context);
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('هەڵەیەک ڕوویدا: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetContainer(
      title: 'زیادکردنی بەش',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('ناوی بەش / Category Name',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
          const SizedBox(height: 8),
          BidiTextField(
            controller: _nameController,
            hintText: 'وەک: پیتزا / Pizza',
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 16),
          _ImagePickerBox(
            imagePath: _pickedImage?.path,
            picking: _pickingImage,
            onPick: _pickImage,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: Text(_loading ? 'چاوەڕوان بە...' : 'زیادکردن'),
          ),
        ],
      ),
    );
  }
}

class _AddFoodSheet extends StatefulWidget {
  final List<Category> categories;
  final VoidCallback onSaved;

  const _AddFoodSheet({required this.categories, required this.onSaved});

  @override
  State<_AddFoodSheet> createState() => _AddFoodSheetState();
}

class _AddFoodSheetState extends State<_AddFoodSheet> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  XFile? _pickedImage;
  String? _categoryId;
  bool _loading = false;
  bool _pickingImage = false;

  List<Category> get _selectable =>
      widget.categories.where((c) => c.id != 'cat-all').toList();

  @override
  void initState() {
    super.initState();
    if (_selectable.isNotEmpty) _categoryId = _selectable.first.id;
  }

  Future<void> _pickImage() async {
    if (_pickingImage) return;
    setState(() => _pickingImage = true);
    try {
      final file = await ImagePickerHelper.instance.pickFromGallery();
      if (file == null || !mounted) return;
      setState(() => _pickedImage = file);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('هەڵە لە هەڵبژاردنی وێنە: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  Future<void> _submit() async {
    final price = int.tryParse(_priceController.text.trim());
    if (_nameController.text.trim().isEmpty || _categoryId == null || price == null || price <= 0) {
      return;
    }

    setState(() => _loading = true);
    try {
      await DataService.instance.addFood(
        name: _nameController.text,
        description: _descController.text,
        price: price,
        categoryId: _categoryId!,
        imageFile: _pickedImage,
      );
      if (mounted) {
        Navigator.pop(context);
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('هەڵەیەک ڕوویدا: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetContainer(
      title: 'زیادکردنی خواردن',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label('ناوی خواردن / Food Name'),
          BidiTextField(
            controller: _nameController,
            hintText: 'وەک: شاورمەی گۆشت / Meat Shawarma',
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          _label('وەسف / Description'),
          BidiTextField(
            controller: _descController,
            hintText: 'وەسفی کورت... / Short description...',
            maxLines: 3,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          _label('نرخ (دینار) / Price (IQD)'),
          LtrTextField(
            controller: _priceController,
            hintText: '8000',
          ),
          const SizedBox(height: 16),
          _label('بەش / Category'),
          DropdownButtonFormField<String>(
            value: _categoryId,
            items: _selectable
                .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                .toList(),
            onChanged: (v) => setState(() => _categoryId = v),
            decoration: const InputDecoration(),
          ),
          const SizedBox(height: 16),
          _ImagePickerBox(
            imagePath: _pickedImage?.path,
            picking: _pickingImage,
            onPick: _pickImage,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: Text(_loading ? 'چاوەڕوان بە...' : 'زیادکردن'),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
    );
  }
}

class _EditFoodSheet extends StatefulWidget {
  final Food food;
  final List<Category> categories;
  final VoidCallback onSaved;

  const _EditFoodSheet({
    required this.food,
    required this.categories,
    required this.onSaved,
  });

  @override
  State<_EditFoodSheet> createState() => _EditFoodSheetState();
}

class _EditFoodSheetState extends State<_EditFoodSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _priceController;
  String? _displayImagePath;
  XFile? _pickedImage;
  late String _categoryId;
  bool _loading = false;
  bool _pickingImage = false;

  List<Category> get _selectable =>
      widget.categories.where((c) => c.id != 'cat-all').toList();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.food.name);
    _descController = TextEditingController(text: widget.food.description);
    _priceController = TextEditingController(text: widget.food.price.toString());
    _displayImagePath = widget.food.image;
    _categoryId = widget.food.categoryId;
  }

  Future<void> _pickImage() async {
    if (_pickingImage) return;
    setState(() => _pickingImage = true);
    try {
      final file = await ImagePickerHelper.instance.pickFromGallery();
      if (file == null || !mounted) return;
      setState(() {
        _pickedImage = file;
        _displayImagePath = file.path;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('هەڵە لە هەڵبژاردنی وێنە: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  Future<void> _submit() async {
    final price = int.tryParse(_priceController.text.trim());
    if (_nameController.text.trim().isEmpty || price == null || price <= 0) return;

    setState(() => _loading = true);
    try {
      await DataService.instance.updateFood(
        id: widget.food.id,
        name: _nameController.text,
        description: _descController.text,
        price: price,
        categoryId: _categoryId,
        imageFile: _pickedImage,
      );

      if (mounted) {
        Navigator.pop(context);
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('هەڵەیەک ڕوویدا: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetContainer(
      title: 'دەستکاری خواردن',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label('ناوی خواردن / Food Name'),
          BidiTextField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          _label('وەسف / Description'),
          BidiTextField(
            controller: _descController,
            maxLines: 3,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          _label('نرخ (دینار) / Price (IQD)'),
          LtrTextField(
            controller: _priceController,
          ),
          const SizedBox(height: 16),
          _label('بەش / Category'),
          DropdownButtonFormField<String>(
            value: _selectable.any((c) => c.id == _categoryId)
                ? _categoryId
                : (_selectable.isNotEmpty ? _selectable.first.id : null),
            items: _selectable
                .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _categoryId = v);
            },
            decoration: const InputDecoration(),
          ),
          const SizedBox(height: 16),
          _ImagePickerBox(
            imagePath: _displayImagePath,
            picking: _pickingImage,
            onPick: _pickImage,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: Text(_loading ? 'چاوەڕوان بە...' : 'پاشەکەوتکردن'),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
    );
  }
}
