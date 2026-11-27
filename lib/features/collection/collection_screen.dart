import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/count_badge.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/category.dart';
import '../../data/repositories/product_repository.dart';
import 'collection_list_screen.dart';

/// Collection tab — a curated browse landing: featured collections, category
/// shortcuts, concerns, category & ingredient icon grids, and a CTA into the
/// full catalogue.
class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key});

  static const _collectionCards = <_CardItem>[
    _CardItem('New Arrival', 'assets/images/col_newarrival.png',
        CollectionKind.newArrival),
    _CardItem('Bestseller', 'assets/images/col_bestseller.png',
        CollectionKind.bestseller),
    _CardItem('Top Rated', 'assets/images/col_toprated.png',
        CollectionKind.topRated),
    _CardItem('Discount', 'assets/images/col_discount.png',
        CollectionKind.discount),
  ];

  // Maps a real category name to its large tile image.
  static String _categoryImageLg(String name) {
    final n = name.toLowerCase();
    if (n.contains('skin')) return 'assets/images/cat_skincare_lg.png';
    if (n.contains('hair')) return 'assets/images/cat_haircare_lg.png';
    if (n.contains('baby')) return 'assets/images/cat_babycare_lg.png';
    if (n.contains('body')) return 'assets/images/cat_body.png';
    return 'assets/images/cat_collection.png';
  }

  static const _catIcons = <_IconItem>[
    _IconItem('Serum', 'assets/images/ic_serum.png'),
    _IconItem('Face Cream', 'assets/images/ic_facecream.png'),
    _IconItem('Face Wash', 'assets/images/ic_facewash.png'),
    _IconItem('Lotion', 'assets/images/ic_lotion.png'),
    _IconItem('Face Gel', 'assets/images/ic_facegel.png'),
    _IconItem('Hair Fall', 'assets/images/ic_hairfall.png'),
    _IconItem('Eye Cream', 'assets/images/ic_eyecream.png'),
    _IconItem('Lip Balm', 'assets/images/ic_lipbalm.png'),
    _IconItem('Face Pack', 'assets/images/ic_facepack.png'),
    _IconItem('Shampoo', 'assets/images/ic_shampoo.png'),
  ];

  static const _ingredients = <_IconItem>[
    _IconItem('Aloe Vera', 'assets/images/ic_serum.png'),
    _IconItem('Hibiscus', 'assets/images/ic_facecream.png'),
    _IconItem('Neem', 'assets/images/ic_facewash.png'),
    _IconItem('Rose', 'assets/images/ic_lotion.png'),
    _IconItem('Saffron', 'assets/images/ic_facegel.png'),
  ];

  static const _serif = 'Georgia';

  void _browseAll(BuildContext context,
          {String category = 'All', String query = ''}) =>
      context.push('/all-products',
          extra: {'category': category, 'query': query});

  void _openByKeyword(
      BuildContext context, List<Category> categories, String keyword) {
    final kw = keyword.toLowerCase();
    final match =
        categories.where((c) => c.name.toLowerCase().contains(kw)).firstOrNull;
    if (match != null) {
      context.push('/category', extra: match);
    } else {
      _browseAll(context, category: keyword);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories =
        ref.watch(categoriesProvider).asData?.value ?? const <Category>[];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Fixed header — stays pinned while the rest scrolls.
            _topBar(context),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(height: 4),
                  _heading('Our Collections'),
            const SizedBox(height: 14),
            _collectionRow(context),
            const SizedBox(height: 22),
            ...categories.map((c) => _categoryRow(context, c)),
            const SizedBox(height: 18),
            _heading('Shop by concern'),
            const SizedBox(height: 14),
            _concerns(context, categories),
            const SizedBox(height: 26),
            _heading('Shop by category'),
            const SizedBox(height: 14),
            _categoryIconCard(context),
            const SizedBox(height: 26),
            _heading('Ingredients'),
            const SizedBox(height: 14),
            _ingredientCard(context),
            const SizedBox(height: 26),
                  _ctaBanner(context),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(Gap.pagePadding, 0, 8, 4),
        child: Row(
          children: [
            const BrandLogo(width: 120),
            const Spacer(),
            IconButton(
                onPressed: () => context.push('/all-products'),
                icon: const Icon(Icons.search)),
            IconButton(
                onPressed: () => context.push('/notifications'),
                icon: const Icon(Icons.notifications_none)),
            WishlistIconButton(
                onPressed: () => context.push('/wishlist')),
          ],
        ),
      );

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.pagePadding),
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: _serif,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      );

  // ---- Our Collections: four image cards across the row. ----
  Widget _collectionRow(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.pagePadding),
        child: Row(
          children: [
            for (var i = 0; i < _collectionCards.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => context.push('/collection-list',
                      extra: _collectionCards[i].kind),
                  child: AspectRatio(
                    aspectRatio: 160 / 182,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(_collectionCards[i].asset,
                          fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );

  // ---- Category list rows: photo • label • chevron, divided. ----
  Widget _categoryRow(BuildContext context, Category category) => Column(
    children: [
      InkWell(
        onTap: () => context.push('/category', extra: category),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.pagePadding,
            vertical: 12,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  _categoryImageLg(category.name),
                  width: 86,
                  height: 86,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  category.name,
                  style: const TextStyle(
                    fontFamily: _serif,
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                size: 28,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
      ),
      const Divider(
        height: 1,
        thickness: 1,
        indent: Gap.pagePadding,
        endIndent: Gap.pagePadding,
        color: AppColors.divider,
      ),
    ],
  );

  // ---- Shop by concern: horizontal photo tiles. ----
  Widget _concerns(BuildContext context, List<Category> categories) => SizedBox(
        height: 170,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Gap.pagePadding),
          itemCount: MockData.concerns.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, i) {
            final concern = MockData.concerns[i];
            final keyword =
                concern.toLowerCase().contains('hair') ? 'hair' : 'skin';
            return GestureDetector(
              onTap: () => _openByKeyword(context, categories, keyword),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(MockData.concernIcons[i],
                        width: 120, height: 120, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: 120,
                    child: Text(concern,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            );
          },
        ),
      );

  // ---- Shop by category: green gradient card, 2×5 circular icons. ----
  Widget _categoryIconCard(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.pagePadding),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xFF365E50), Color(0xFFACEEC9)],
            ),
          ),
          child: Column(
            children: [
              _iconRow(context, _catIcons.sublist(0, 5), Colors.white,
                  isIngredient: false),
              const SizedBox(height: 18),
              _iconRow(context, _catIcons.sublist(5, 10), Colors.white,
                  isIngredient: false),
            ],
          ),
        ),
      );

  // ---- Ingredients: olive card, single row of circular icons. ----
  Widget _ingredientCard(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.pagePadding),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: const Color(0xFF6B6030),
          ),
          child: _iconRow(context, _ingredients, Colors.white,
              isIngredient: true),
        ),
      );

  void _onIconTap(BuildContext context, String label, bool isIngredient) {
    if (isIngredient) {
      _browseAll(context, query: label);
      return;
    }
    final l = label.toLowerCase();
    if (l.contains('serum')) {
      _browseAll(context, query: 'Serum');
    } else if (l.contains('hair') || l.contains('shampoo')) {
      _browseAll(context, category: 'Hair');
    } else if (l.contains('lotion')) {
      _browseAll(context, category: 'Body');
    } else {
      _browseAll(context, category: 'Skin');
    }
  }

  Widget _iconRow(
    BuildContext context,
    List<_IconItem> items,
    Color textColor, {
    required bool isIngredient,
  }) =>
      LayoutBuilder(
        builder: (context, constraints) {
          // Keep 5 icons fitting comfortably even on narrow (~320px) screens.
          final iconSize = ((constraints.maxWidth / items.length) - 8)
              .clamp(40.0, 56.0);
          return Row(
            children: [
              for (final it in items)
                Expanded(
                  child: GestureDetector(
                    onTap: () => _onIconTap(context, it.label, isIngredient),
                    child: Column(
                      children: [
                        ClipOval(
                          child: Image.asset(it.asset,
                              width: iconSize,
                              height: iconSize,
                              fit: BoxFit.cover),
                        ),
                        const SizedBox(height: 8),
                        Text(it.label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: textColor)),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      );

  // ---- "Still searching?" CTA. ----
  Widget _ctaBanner(BuildContext context) => Container(
        width: double.infinity,
        color: const Color(0xFFD8E2D7),
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Stack(
          children: [
            Positioned(
              right: 0,
              bottom: 0,
              child: Image.asset('assets/images/cta_leaves.png',
                  width: 120, fit: BoxFit.contain),
            ),
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.pagePadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'Still searching?\nExplore our complete\ncollection',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: _serif,
                        fontSize: 24,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Image.asset('assets/images/cta_illustration.png',
                        width: 150),
                    const SizedBox(height: 18),
                    GestureDetector(
                      onTap: () => _browseAll(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 15),
                        decoration: BoxDecoration(
                          color: AppColors.accentBlack,
                          borderRadius: BorderRadius.circular(Radii.pill),
                        ),
                        child: const Text('Browse All Products',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

class _CardItem {
  final String label;
  final String asset;
  final CollectionKind kind;
  const _CardItem(this.label, this.asset, this.kind);
}

class _IconItem {
  final String label;
  final String asset;
  const _IconItem(this.label, this.asset);
}
