import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/api/api_client.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../auth/auth_controller.dart';

/// Admin screen for listing, searching, adding, editing, and deleting products.
class AdminProductsScreen extends ConsumerStatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  ConsumerState<AdminProductsScreen> createState() =>
      _AdminProductsScreenState();
}

class _AdminProductsScreenState extends ConsumerState<AdminProductsScreen> {
  String _query = '';

  void _invalidateCatalog() {
    ref.invalidate(adminProductsProvider);
    ref.invalidate(productCatalogProvider);
    ref.invalidate(productsByCategoryProvider);
  }

  Future<void> _confirmDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Delete "${product.name}" from the store?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.remove),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(productRepositoryProvider).deleteProduct(product.id);
      _invalidateCatalog();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${product.name} deleted')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).asData?.value;
    if (!(user?.isAdmin ?? false)) {
      return Scaffold(
        appBar: AppBar(
          leading: const BackButton(),
          title: const Text('Manage Products'),
        ),
        body: const Center(
          child: Text(
            'Admin access required.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    final productsAsync = ref.watch(adminProductsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text(
          'Manage Products',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  Gap.pagePadding, 8, Gap.pagePadding, 12),
              child: TextField(
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: AppColors.chipBg,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Radii.input),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: productsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        e is ApiException ? e.message : 'Failed to load',
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => ref.invalidate(adminProductsProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
                data: (list) {
                  final filtered = _query.isEmpty
                      ? list
                      : list
                          .where(
                              (p) => p.name.toLowerCase().contains(_query))
                          .toList();
                  if (filtered.isEmpty) {
                    return const Center(
                      child: Text(
                        'No products found',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async =>
                        ref.invalidate(adminProductsProvider),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                          Gap.pagePadding, 4, Gap.pagePadding, 16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _productRow(filtered[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Gap.pagePadding),
          child: PrimaryButton(
            label: 'Add New Product',
            icon: Icons.add,
            onPressed: () => context.push('/admin/product-form'),
          ),
        ),
      ),
    );
  }

  Widget _productRow(Product p) {
    final sizeLabel = p.sizes.isNotEmpty ? p.sizes.first : '';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: ProductImage(imageUrl: p.imageUrl),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  children: [
                    Text(
                      '₹${p.price}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (p.mrp > p.price) ...[
                      Text(
                        '₹${p.mrp}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.priceStrike,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                    if (sizeLabel.isNotEmpty) ...[
                      Text(
                        '• $sizeLabel',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: p.available
                        ? AppColors.discountBg
                        : AppColors.chipBg,
                    borderRadius: BorderRadius.circular(Radii.badge),
                  ),
                  child: Text(
                    p.available ? 'Available' : 'Hidden',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: p.available
                          ? AppColors.discountText
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () => context.push('/admin/product-form', extra: p),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline, color: AppColors.remove),
            onPressed: () => _confirmDelete(p),
          ),
        ],
      ),
    );
  }
}
