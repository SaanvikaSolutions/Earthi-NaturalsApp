import 'package:earthi_naturals/core/router/app_router.dart';
import 'package:earthi_naturals/data/models/app_user.dart';
import 'package:earthi_naturals/data/models/category.dart';
import 'package:earthi_naturals/data/models/product.dart';
import 'package:earthi_naturals/data/repositories/coupon_repository.dart';
import 'package:earthi_naturals/data/repositories/order_repository.dart';
import 'package:earthi_naturals/data/repositories/product_repository.dart';
import 'package:earthi_naturals/data/repositories/wishlist_repository.dart';
import 'package:earthi_naturals/features/auth/auth_controller.dart';
import 'package:earthi_naturals/features/cart/cart_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _product = Product(
  id: 'test-product',
  name: 'Extra Nourishing Ayurvedic Hair and Body Care Kit',
  category: 'hair',
  description: 'A sample product with a long name and a four-digit price.',
  price: 8999,
  mrp: 14999,
  rating: 4.5,
  reviews: 12000,
  sizes: ['250 ml refill pouch', '500 ml'],
);
const _category = Category(
  id: 'hair',
  name: 'Hair Care',
  subcategories: [Subcategory(id: 'shampoo', name: 'Shampoo')],
);

class _AdminSession extends AuthController {
  @override
  Future<AppUser?> build() async => const AppUser(
    id: 'admin',
    name: 'Test Admin',
    email: 'admin@example.test',
    role: 'admin',
  );
}

class _FilledCart extends CartController {
  @override
  List<CartItem> build() => [
    CartItem(product: _product, size: _product.sizes.first, qty: 12),
  ];
}

void main() {
  final routes = <String, Object?>{
    '/onboarding': null,
    '/login': null,
    '/signup': null,
    '/home': null,
    '/collection': null,
    '/collection-list': null,
    '/category': _category,
    '/all-products': null,
    '/product': _product,
    '/cart': null,
    '/checkout': null,
    '/wishlist': null,
    '/orders': null,
    '/profile': null,
    '/edit-profile': null,
    '/addresses': null,
    '/payment-methods': null,
    '/notifications': null,
    '/help': null,
    '/about': null,
    '/admin/products': null,
    '/admin/product-form': _product,
  };

  for (final (width, height, scale) in [
    (320.0, 640.0, 1.0),
    (390.0, 844.0, 1.3),
  ]) {
    for (final route in routes.entries) {
      testWidgets('${route.key} fits at $width dp, text scale $scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, height);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        SharedPreferences.setMockInitialValues({});
        appRouter.go(route.key, extra: route.value);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_AdminSession.new),
              cartProvider.overrideWith(_FilledCart.new),
              categoriesProvider.overrideWith((ref) async => [_category]),
              productCatalogProvider.overrideWith((ref) async => [_product]),
              productsByCategoryProvider.overrideWith(
                (ref, filter) async => [_product],
              ),
              adminProductsProvider.overrideWith((ref) async => [_product]),
              wishlistProvider.overrideWith((ref) async => [_product]),
              ordersProvider.overrideWith((ref) async => []),
              availableCouponsProvider.overrideWith((ref) async => []),
            ],
            child: MaterialApp.router(
              routerConfig: appRouter,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);

        final verticalScroll = find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        );
        for (
          var step = 0;
          step < 4 && verticalScroll.evaluate().isNotEmpty;
          step++
        ) {
          await tester.drag(verticalScroll.first, const Offset(0, -320));
          await tester.pump(const Duration(milliseconds: 400));
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }
}
