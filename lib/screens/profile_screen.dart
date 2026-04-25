// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../config/app_theme.dart';
import '../widgets/glowly_logo.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (_) => Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                          color: AppTheme.error.withOpacity(0.08),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.logout_rounded,
                          color: AppTheme.error, size: 28)),
                  const SizedBox(height: 16),
                  const Text('Keluar dari Akun?',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text('Kamu harus login kembali untuk melanjutkan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: AppTheme.textSecond,
                          fontSize: 14,
                          height: 1.4)),
                  const SizedBox(height: 24),
                  Row(children: [
                    Expanded(
                        child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Batal'))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.error),
                      child: const Text('Keluar'),
                    )),
                  ]),
                ]),
              ),
            ));
    if (ok == true && context.mounted) {
      context.read<AuthProvider>().logout();
      context.read<ProductProvider>().resetState();
      context.read<CartProvider>().clearCart();
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isAdmin = auth.isAdmin;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SingleChildScrollView(
          child: Column(children: [
        // ─ Header ────────────────────────────────────────
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: isAdmin
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                        Color(0xFF9D50BB),
                        Color(0xFF7C3AED),
                        Color(0xFF4C1D95)
                      ])
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                        Color(0xFFFF6EB4),
                        Color(0xFFE91E8C),
                        Color(0xFF9C1654)
                      ]),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
              child: Column(children: [
                const GlowlyLogoSmall(),
                const SizedBox(height: 28),
                // Avatar
                Stack(alignment: Alignment.center, children: [
                  Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withOpacity(0.45), width: 2.5),
                    ),
                    child: Center(
                        child: Text(
                      user?.name.isNotEmpty == true
                          ? user!.name[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w800),
                    )),
                  ),
                ]),
                const SizedBox(height: 14),
                Text(user?.name ?? '-',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(user?.email ?? '-',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.8), fontSize: 13)),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.35)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(
                        isAdmin
                            ? Icons.admin_panel_settings_rounded
                            : Icons.verified_user_rounded,
                        color: Colors.white,
                        size: 14),
                    const SizedBox(width: 6),
                    Text(isAdmin ? 'Administrator' : 'Member',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                  ]),
                ),
              ]),
            ),
          ),
        ),

        // ─ Stats row ──────────────────────────────────────
        Transform.translate(
          offset: const Offset(0, -20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppTheme.cardShadow,
              ),
              child: isAdmin
                  ? Consumer<ProductProvider>(
                      builder: (_, pp, __) => Row(children: [
                            _stat(context, '${pp.allProducts.length}', 'Produk',
                                Icons.inventory_2_outlined),
                            _divider(),
                            _stat(context, '${Product.categories.length}',
                                'Kategori', Icons.category_outlined),
                            _divider(),
                            _stat(context, '27', 'Total SKU',
                                Icons.qr_code_rounded),
                          ]))
                  : Consumer<CartProvider>(
                      builder: (_, cart, __) => Row(children: [
                            _stat(context, '${cart.itemCount}', 'Di Keranjang',
                                Icons.shopping_cart_outlined),
                            _divider(),
                            _stat(
                                context,
                                cart.isEmpty ? 'Rp 0' : cart.formattedTotal,
                                'Total',
                                Icons.payments_outlined),
                          ])),
            ),
          ),
        ),

        // ─ Menu list ──────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(children: [
            _menuCard('Informasi Akun', [
              _menuItem(Icons.person_outline_rounded, 'Nama Lengkap',
                  user?.name ?? '-'),
              _menuItem(Icons.email_outlined, 'Email', user?.email ?? '-'),
              _menuItem(Icons.badge_outlined, 'Role',
                  isAdmin ? 'Administrator' : 'Member'),
            ]),
            const SizedBox(height: 14),

            if (isAdmin) ...[
              _menuCard('Manajemen Produk', [
                Consumer<ProductProvider>(
                    builder: (_, pp, __) => _menuItem(
                        Icons.inventory_2_outlined,
                        'Total Produk',
                        '${pp.allProducts.length} produk aktif')),
                _menuItem(Icons.category_outlined, 'Kategori',
                    '${Product.categories.length} kategori tersedia'),
              ]),
              const SizedBox(height: 14),
            ],

            if (!isAdmin) ...[
              Consumer<CartProvider>(
                  builder: (_, cart, __) => _menuCard('Belanja Saya', [
                        _menuItem(
                            Icons.shopping_cart_outlined,
                            'Keranjang',
                            cart.isEmpty
                                ? 'Kosong'
                                : '${cart.itemCount} produk'),
                        _menuItem(Icons.payments_outlined, 'Total Keranjang',
                            cart.isEmpty ? 'Rp 0' : cart.formattedTotal),
                      ])),
              const SizedBox(height: 14),
            ],

            // Logout
            GestureDetector(
              onTap: () => _logout(context),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppTheme.error.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.error.withOpacity(0.2)),
                ),
                child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded,
                          color: AppTheme.error, size: 18),
                      SizedBox(width: 10),
                      Text('Keluar dari Akun',
                          style: TextStyle(
                              color: AppTheme.error,
                              fontWeight: FontWeight.w700,
                              fontSize: 15)),
                    ]),
              ),
            ),
            const SizedBox(height: 20),
            Text('© 2026 Glowly Beauty — v3.0',
                style: TextStyle(color: Colors.grey[400], fontSize: 12)),
            const SizedBox(height: 12),
          ]),
        ),
      ])),
    );
  }

  Widget _stat(BuildContext ctx, String val, String label, IconData icon) =>
      Expanded(
        child: Column(children: [
          Icon(icon, color: AppTheme.primary, size: 22),
          const SizedBox(height: 6),
          Text(val,
              style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppTheme.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(color: AppTheme.textSecond, fontSize: 11)),
        ]),
      );

  Widget _divider() => Container(width: 1, height: 40, color: AppTheme.border);

  Widget _menuCard(String title, List<Widget> children) => Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            child: Row(children: [
              Container(
                  width: 3,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  )),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary)),
            ]),
          ),
          ...children.map((w) => Column(children: [
                const Divider(height: 1, indent: 18),
                w,
              ])),
          const SizedBox(height: 4),
        ]),
      );

  Widget _menuItem(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        child: Row(children: [
          Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppTheme.primary, size: 17)),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style:
                    const TextStyle(color: AppTheme.textSecond, fontSize: 11)),
            const SizedBox(height: 1),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppTheme.textPrimary)),
          ]),
        ]),
      );
}

// Untuk profile screen agar bisa akses Product.categories
class Product {
  static const List<String> categories = [
    'Skincare',
    'Makeup',
    'Hair Care',
    'Body Care',
    'Fragrance',
    'Tools & Accessories',
  ];
}
