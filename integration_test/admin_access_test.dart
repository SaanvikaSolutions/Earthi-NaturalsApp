import 'package:earthi_naturals/core/router/app_router.dart';
import 'package:earthi_naturals/data/models/app_user.dart';
import 'package:earthi_naturals/data/repositories/product_repository.dart';
import 'package:earthi_naturals/features/auth/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

class _TestAuthController extends AuthController {
  _TestAuthController(this.role);

  final String? role;

  @override
  Future<AppUser?> build() async {
    if (role == null) return null;
    return AppUser(
      id: 'test',
      name: 'Test',
      email: 'test@example.com',
      role: role!,
    );
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final role in ['admin', 'user', null]) {
    testWidgets('product management access for ${role ?? 'guest'}', (
      tester,
    ) async {
      var catalogRequests = 0;
      appRouter.go('/profile');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(
              () => _TestAuthController(role),
            ),
            adminProductsProvider.overrideWith((ref) async {
              catalogRequests++;
              return [];
            }),
            categoriesProvider.overrideWith((ref) async => []),
          ],
          child: MaterialApp.router(routerConfig: appRouter),
        ),
      );
      await tester.pumpAndSettle();

      if (role == 'admin') {
        await tester.tap(find.text('Manage Products'));
        await tester.pumpAndSettle();
        expect(find.text('Search products...'), findsOneWidget);
        expect(catalogRequests, 1);
        appRouter.go('/admin/product-form');
        await tester.pumpAndSettle();
        expect(find.text('Add Product'), findsWidgets);
      } else {
        expect(find.text('Manage Products'), findsNothing);
        for (final path in ['/admin/products', '/admin/product-form']) {
          appRouter.go(path);
          await tester.pumpAndSettle();
          expect(find.text('Admin access required.'), findsOneWidget);
        }
        expect(catalogRequests, 0);
      }
    });
  }
}
