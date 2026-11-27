import 'package:earthi_naturals/core/router/app_router.dart';
import 'package:earthi_naturals/data/models/category.dart';
import 'package:earthi_naturals/data/repositories/product_repository.dart';
import 'package:earthi_naturals/features/collection/collection_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('bottom navigation stays visible when opening a collection', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    appRouter.go('/collection');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoriesProvider.overrideWith((ref) async => []),
          productCatalogProvider.overrideWith((ref) async => []),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    await tester.pumpAndSettle();

    final navigation = find.byType(NavigationBar);
    expect(navigation, findsOneWidget);
    final collectionTile = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/images/col_newarrival.png',
    );
    await tester.tap(collectionTile);
    await tester.pumpAndSettle();
    expect(find.byType(CollectionListScreen), findsOneWidget);
    expect(navigation, findsOneWidget);
    expect(tester.widget<NavigationBar>(navigation).selectedIndex, 1);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Our Collections'), findsOneWidget);
    expect(navigation, findsOneWidget);

    await tester.tap(collectionTile);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(tester.widget<NavigationBar>(navigation).selectedIndex, 2);

    appRouter.go('/login');
    await tester.pumpAndSettle();
    expect(navigation, findsNothing);
  });

  testWidgets('subcategory Sort and Filter stay above the bottom navigation', (
    tester,
  ) async {
    const category = Category(
      id: 'skin',
      name: 'Skin Care',
      subcategories: [Subcategory(id: 'serum', name: 'Serums')],
    );
    final requests = <ProductFilter>[];
    appRouter.go('/collection');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoriesProvider.overrideWith((ref) async => [category]),
          productsByCategoryProvider.overrideWith((ref, filter) async {
            requests.add(filter);
            return [];
          }),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skin Care'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Serums'));
    await tester.pumpAndSettle();
    expect(requests.last, (categoryId: 'skin', subcategoryId: 'serum'));

    final navigation = find.byType(NavigationBar);
    final sort = find.text('Sort');
    final filter = find.text('Filter');
    final navigationTop = tester.getTopLeft(navigation).dy;
    expect(tester.getBottomLeft(sort).dy, lessThan(navigationTop));
    expect(tester.getBottomLeft(filter).dy, lessThan(navigationTop));
    expect(tester.widget<NavigationBar>(navigation).selectedIndex, 1);

    await tester.tap(sort);
    await tester.pumpAndSettle();
    expect(find.text('Sort by'), findsOneWidget);
    expect(navigation, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(NavigationDestination, 'Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
  });
}
