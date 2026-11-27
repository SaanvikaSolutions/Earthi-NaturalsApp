import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/api/api_client.dart';
import '../../data/models/category.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../auth/auth_controller.dart';

/// Admin form for creating a new product or editing an existing [Product].
class AdminProductFormScreen extends ConsumerStatefulWidget {
  const AdminProductFormScreen({super.key, this.existing});

  final Product? existing;

  @override
  ConsumerState<AdminProductFormScreen> createState() =>
      _AdminProductFormScreenState();
}

class _AdminProductFormScreenState
    extends ConsumerState<AdminProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _imageUrl =
      TextEditingController(text: widget.existing?.imageUrl ?? '');
  late final _price = TextEditingController(
      text: widget.existing != null ? '${widget.existing!.price}' : '');
  late final _mrp = TextEditingController(
      text: widget.existing != null ? '${widget.existing!.mrp}' : '');
  late final _quantity = TextEditingController(text: _initialQty());
  late final _unit = TextEditingController(text: _initialUnit());
  late final _description =
      TextEditingController(text: widget.existing?.description ?? '');
  late final _ingredients =
      TextEditingController(text: widget.existing?.ingredients ?? '');
  late final _howToUse =
      TextEditingController(text: widget.existing?.howToUse ?? '');

  late String? _categoryId =
      widget.existing?.category.isNotEmpty == true
          ? widget.existing!.category
          : null;
  late String? _subcategoryId =
      widget.existing?.subcategory.isNotEmpty == true
          ? widget.existing!.subcategory
          : null;
  late bool _available = widget.existing?.available ?? true;
  bool _saving = false;

  String _initialQty() {
    final first = widget.existing?.sizes.firstOrNull ?? '';
    final m = RegExp(r'^(\d+)').firstMatch(first);
    return m?.group(1) ?? '50';
  }

  String _initialUnit() {
    final first = widget.existing?.sizes.firstOrNull ?? '';
    final m = RegExp(r'^\d+\s*(.+)$').firstMatch(first);
    return m?.group(1)?.trim() ?? 'ml';
  }

  @override
  void dispose() {
    _name.dispose();
    _imageUrl.dispose();
    _price.dispose();
    _mrp.dispose();
    _quantity.dispose();
    _unit.dispose();
    _description.dispose();
    _ingredients.dispose();
    _howToUse.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final price = int.tryParse(_price.text.trim()) ?? 0;
    final mrp = int.tryParse(_mrp.text.trim()) ?? price;
    final qty = int.tryParse(_quantity.text.trim()) ?? 50;

    final payload = <String, dynamic>{
      'name': _name.text.trim(),
      if (_categoryId != null) 'category': _categoryId,
      if (_subcategoryId != null) 'subcategory': _subcategoryId,
      'imageUrl': _imageUrl.text.trim(),
      'price': price,
      'mrp': mrp < price ? price : mrp,
      'quantity': qty,
      'unit': _unit.text.trim().isEmpty ? 'ml' : _unit.text.trim(),
      'description': _description.text.trim(),
      'ingredients': _ingredients.text.trim(),
      'howToUse': _howToUse.text.trim(),
      'available': _available,
    };

    setState(() => _saving = true);
    try {
      final repo = ref.read(productRepositoryProvider);
      if (widget.existing == null) {
        await repo.createProduct(payload);
      } else {
        await repo.updateProduct(widget.existing!.id, payload);
      }
      ref.invalidate(adminProductsProvider);
      ref.invalidate(productCatalogProvider);
      ref.invalidate(productsByCategoryProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.existing == null
              ? 'Product added to store'
              : 'Product updated'),
        ),
      );
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).asData?.value;
    if (!(user?.isAdmin ?? false)) {
      return Scaffold(
        appBar: AppBar(leading: const BackButton()),
        body: const Center(
          child: Text(
            'Admin access required.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    final categories =
        ref.watch(categoriesProvider).asData?.value ?? const <Category>[];
    final selectedCat =
        categories.where((c) => c.id == _categoryId).firstOrNull;
    final subcategories = selectedCat?.subcategories ?? const <Subcategory>[];

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          widget.existing == null ? 'Add Product' : 'Edit Product',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(Gap.pagePadding),
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: ProductImage(imageUrl: _imageUrl.text.trim()),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _imageUrl,
                      onChanged: (_) => setState(() {}),
                      decoration: _inputDecoration('Image URL (https://...)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.md),
              TextFormField(
                controller: _name,
                decoration: _inputDecoration('Product Name *'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: Gap.md),
              if (categories.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  initialValue: selectedCat?.id,
                  decoration: _inputDecoration('Category'),
                  items: [
                    for (final c in categories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (v) => setState(() {
                    _categoryId = v;
                    _subcategoryId = null;
                  }),
                ),
                const SizedBox(height: Gap.md),
              ],
              if (subcategories.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  initialValue: subcategories
                          .any((s) => s.id == _subcategoryId)
                      ? _subcategoryId
                      : null,
                  decoration: _inputDecoration('Subcategory (optional)'),
                  items: [
                    for (final s in subcategories)
                      DropdownMenuItem(value: s.id, child: Text(s.name)),
                  ],
                  onChanged: (v) => setState(() => _subcategoryId = v),
                ),
                const SizedBox(height: Gap.md),
              ],
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.chipBg,
                  borderRadius: BorderRadius.circular(Radii.card),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Size & Pricing',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _price,
                            keyboardType: TextInputType.number,
                            decoration: _inputDecoration('Selling Price (₹) *'),
                            validator: (v) {
                              final n = int.tryParse(v?.trim() ?? '');
                              return n == null || n <= 0 ? 'Enter price' : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _mrp,
                            keyboardType: TextInputType.number,
                            decoration: _inputDecoration('MRP (₹)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _quantity,
                            keyboardType: TextInputType.number,
                            decoration: _inputDecoration('Quantity (e.g. 50)'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _unit,
                            decoration: _inputDecoration('Unit (ml / g)'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.md),
              TextFormField(
                controller: _description,
                maxLines: 3,
                decoration: _inputDecoration('Description'),
              ),
              const SizedBox(height: Gap.md),
              TextFormField(
                controller: _ingredients,
                maxLines: 2,
                decoration: _inputDecoration('Ingredients'),
              ),
              const SizedBox(height: Gap.md),
              TextFormField(
                controller: _howToUse,
                maxLines: 2,
                decoration: _inputDecoration('How to Use'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Available in Store',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                activeThumbColor: AppColors.primary,
                value: _available,
                onChanged: (v) => setState(() => _available = v),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Gap.pagePadding),
          child: PrimaryButton(
            label: _saving
                ? 'Saving…'
                : (widget.existing == null ? 'Save Product' : 'Update Product'),
            onPressed: _saving ? null : _save,
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.input),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.input),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
      );
}
