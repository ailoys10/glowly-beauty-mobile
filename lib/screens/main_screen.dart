// lib/screens/main_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../config/app_theme.dart';
import 'home_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final cart = context.watch<CartProvider>();

    final screens = isAdmin
        ? const [HomeScreen(), ProfileScreen()]
        : const [HomeScreen(), CartScreen(), ProfileScreen()];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, -4))
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: isAdmin
                  ? [
                      _navItem(0, Icons.grid_view_rounded,
                          Icons.grid_view_rounded, 'Produk'),
                      _navItem(1, Icons.person_outline_rounded,
                          Icons.person_rounded, 'Profil'),
                    ]
                  : [
                      _navItem(0, Icons.home_outlined, Icons.home_rounded,
                          'Beranda'),
                      _navItemCart(cart),
                      _navItem(2, Icons.person_outline_rounded,
                          Icons.person_rounded, 'Profil'),
                    ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int idx, IconData icon, IconData activeIcon, String label) {
    final selected = _index == idx;
    return GestureDetector(
      onTap: () => setState(() => _index = idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(selected ? activeIcon : icon,
              color: selected ? AppTheme.primary : AppTheme.textSecond,
              size: 22),
          const SizedBox(height: 3),
          Text(label,
              style: TextStyle(
                  color: selected ? AppTheme.primary : AppTheme.textSecond,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
        ]),
      ),
    );
  }

  Widget _navItemCart(CartProvider cart) {
    final selected = _index == 1;
    return GestureDetector(
      onTap: () => setState(() => _index = 1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Icon(
                selected
                    ? Icons.shopping_cart_rounded
                    : Icons.shopping_cart_outlined,
                color: selected ? AppTheme.primary : AppTheme.textSecond,
                size: 22),
            if (cart.itemCount > 0)
              Positioned(
                right: -8,
                top: -6,
                child: Container(
                  width: 17,
                  height: 17,
                  decoration: const BoxDecoration(
                      color: AppTheme.error, shape: BoxShape.circle),
                  child: Center(
                      child: Text(
                          '${cart.itemCount > 9 ? '9+' : cart.itemCount}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800))),
                ),
              ),
          ]),
          const SizedBox(height: 3),
          Text('Keranjang',
              style: TextStyle(
                  color: selected ? AppTheme.primary : AppTheme.textSecond,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
        ]),
      ),
    );
  }
}
