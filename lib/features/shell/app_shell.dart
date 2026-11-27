import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/apk_update.dart';
import '../../core/theme/app_colors.dart';
import '../cart/cart_controller.dart';

/// Bottom-nav scaffold wrapping Home / Collection / Cart / Profile.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});
  final Widget child;

  static const _tabs = ['/home', '/collection', '/cart', '/profile'];

  int _indexFor(String location) => switch (location) {
    '/collection' || '/collection-list' || '/category' || '/all-products' => 1,
    '/cart' || '/checkout' => 2,
    '/profile' ||
    '/orders' ||
    '/wishlist' ||
    '/edit-profile' ||
    '/addresses' ||
    '/payment-methods' ||
    '/notifications' ||
    '/help' ||
    '/about' ||
    '/admin/products' ||
    '/admin/product-form' => 3,
    _ => 0,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final cartCount = ref.watch(cartCountProvider);
    final update = ref.watch(apkUpdateProvider).asData?.value;
    final onHome = location.startsWith('/home');

    // Tab switches use `context.go`, which replaces the stack — so the system
    // back button has nothing to pop and would otherwise exit the app from any
    // tab. Intercept it: from a non-Home tab go back to Home; only Home exits.
    return PopScope(
      canPop: onHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/home');
      },
      child: Scaffold(
        body: Column(
          children: [
            Expanded(child: child),
            if (update != null)
              TextButton.icon(
                icon: const Icon(Icons.system_update),
                label: const Text('Download app update'),
                onPressed: () async {
                  if (await launchUrl(
                    update,
                    mode: LaunchMode.externalApplication,
                  ))
                    return;
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not open the update link.'),
                    ),
                  );
                },
              ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _indexFor(location),
          onDestinationSelected: (i) => context.go(_tabs[i]),
          indicatorColor: AppColors.primary.withValues(alpha: 0.12),
          backgroundColor: AppColors.surface,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view, color: AppColors.primary),
              label: 'Collection',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: cartCount > 0,
                label: Text('$cartCount'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              selectedIcon: const Icon(
                Icons.shopping_bag,
                color: AppColors.primary,
              ),
              label: 'Cart',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: AppColors.primary),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

/// Lightweight placeholder for tabs not yet built in the vertical slice.
class PlaceholderTab extends StatelessWidget {
  const PlaceholderTab({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.construction_outlined,
              size: 48,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 12),
            Text(
              '$title — coming next',
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
