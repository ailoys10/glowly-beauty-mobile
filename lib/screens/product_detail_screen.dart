// lib/screens/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../config/app_theme.dart';
import '../utils/snackbar_helper.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        duration: const Duration(milliseconds: 500), vsync: this);
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _slide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final cart = context.watch<CartProvider>();
    final inCart = cart.isInCart(widget.product.id);
    final qty = cart.getQuantity(widget.product.id);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.45,
              child: Hero(
                tag: widget.product.id.toString(),
                child: widget.product.imageUrl.isNotEmpty
                    ? Image.network(widget.product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                            color: AppTheme.primaryLight,
                            child: const Center(
                                child: Icon(Icons.diamond_rounded,
                                    size: 80, color: AppTheme.primary))))
                    : Container(
                        color: AppTheme.primaryLight,
                        child: const Center(
                            child: Icon(Icons.diamond_rounded,
                                size: 80, color: AppTheme.primary))),
              )),
        ),
        // Gradient overlay gambar → card putih
        Positioned(
          top: MediaQuery.of(context).size.height * 0.35,
          left: 0,
          right: 0,
          child: Container(
            height: 80,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.white],
              ),
            ),
          ),
        ),
        // ─ Konten scroll ───────────────────────────────
        Positioned.fill(
          child: SingleChildScrollView(
            child: Column(children: [
              // Spacer untuk gambar
              SizedBox(height: MediaQuery.of(context).size.height * 0.38),
              // ─ Card info ─────────────────────────────
              FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                          top: Radius.circular(32)), // Dibuat lebih melengkung
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 20,
                          offset: Offset(0, -5),
                        ),
                      ],
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category + Stok
                          Row(children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(widget.product.category,
                                  style: const TextStyle(
                                      color: AppTheme.primaryDark,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: widget.product.isAvailable
                                    ? AppTheme.success.withOpacity(0.1)
                                    : AppTheme.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      widget.product.isAvailable
                                          ? Icons.check_circle_rounded
                                          : Icons.cancel_rounded,
                                      size: 12,
                                      color: widget.product.isAvailable
                                          ? AppTheme.success
                                          : AppTheme.error,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      widget.product.isAvailable
                                          ? 'Stok: ${widget.product.stock}'
                                          : 'Habis',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: widget.product.isAvailable
                                            ? AppTheme.success
                                            : AppTheme.error,
                                      ),
                                    ),
                                  ]),
                            ),
                          ]),
                          const SizedBox(height: 14),

                          // Nama produk
                          Text(widget.product.name,
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textPrimary,
                                  height: 1.3,
                                  letterSpacing: -0.3)),
                          const SizedBox(height: 10),

                          // Rating
                          if (widget.product.rating != null &&
                              widget.product.rating! > 0)
                            Row(children: [
                              ...List.generate(
                                  5,
                                  (i) => Icon(
                                        i < widget.product.rating!.floor()
                                            ? Icons.star_rounded
                                            : i < widget.product.rating!
                                                ? Icons.star_half_rounded
                                                : Icons.star_outline_rounded,
                                        size: 18,
                                        color: const Color(0xFFFBBF24),
                                      )),
                              const SizedBox(width: 8),
                              Text(widget.product.rating!.toStringAsFixed(1),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: AppTheme.textPrimary)),
                              const SizedBox(width: 6),
                              const Text('/ 5.0',
                                  style: TextStyle(
                                      color: AppTheme.textSecond,
                                      fontSize: 13)),
                            ]),
                          const SizedBox(height: 16),

                          // Harga
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 14),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [
                                AppTheme.primaryLight,
                                AppTheme.primaryLight.withOpacity(0.08)
                              ]),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              widget.product.formattedPrice,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.primary,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),

                          // Divider
                          Container(height: 1, color: AppTheme.border),
                          const SizedBox(height: 20),

                          // Deskripsi
                          const Text('Tentang Produk',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary)),
                          const SizedBox(height: 10),
                          Text(
                            widget.product.description.isNotEmpty
                                ? widget.product.description
                                : 'Tidak ada deskripsi.',
                            style: const TextStyle(
                                color: AppTheme.textSecond,
                                height: 1.7,
                                fontSize: 14),
                          ),
                          const SizedBox(height: 28),

                          // ─ Aksi USER ──────────────────────
                          if (!isAdmin) ...[
                            if (inCart) ...[
                              Row(children: [
                                const Text('Jumlah:',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                        color: AppTheme.textPrimary)),
                                const Spacer(),
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: AppTheme.primary, width: 1.5),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _qtyBtn(Icons.remove, () {
                                          HapticFeedback.lightImpact();
                                          cart.decreaseQuantity(
                                              widget.product.id);
                                        }),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16),
                                          child: Text('$qty',
                                              style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppTheme.primary)),
                                        ),
                                        _qtyBtn(Icons.add, () {
                                          HapticFeedback.lightImpact();
                                          cart.increaseQuantity(
                                              widget.product.id);
                                        }),
                                      ]),
                                ),
                              ]),
                              const SizedBox(height: 16),
                              Row(children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      cart.removeItem(widget.product.id);
                                      SnackBarHelper.showInfo(
                                          context, 'Dihapus dari keranjang');
                                    },
                                    icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 17),
                                    label: const Text('Hapus'),
                                    style: OutlinedButton.styleFrom(
                                        foregroundColor: AppTheme.error,
                                        side: const BorderSide(
                                            color: AppTheme.error),
                                        minimumSize: const Size.fromHeight(50)),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      SnackBarHelper.showSuccess(
                                          context, 'Diperbarui!');
                                      Navigator.pop(context);
                                    },
                                    icon: const Icon(Icons.check_rounded,
                                        size: 17),
                                    label: const Text('Selesai'),
                                    style: ElevatedButton.styleFrom(
                                        minimumSize: const Size.fromHeight(50)),
                                  ),
                                ),
                              ]),
                            ] else ...[
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: widget.product.isAvailable
                                      ? () {
                                          HapticFeedback.lightImpact();
                                          cart.addToCart(widget.product, 1);
                                          SnackBarHelper.showSuccess(context,
                                              '${widget.product.name} ditambahkan! 🛒');
                                        }
                                      : null,
                                  icon: const Icon(
                                      Icons.add_shopping_cart_rounded,
                                      size: 18),
                                  label: Text(widget.product.isAvailable
                                      ? 'Tambah ke Keranjang'
                                      : 'Stok Habis'),
                                  style: ElevatedButton.styleFrom(
                                    elevation: 8,
                                    shadowColor:
                                        AppTheme.primary.withOpacity(0.4),
                                    minimumSize: const Size.fromHeight(56),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    textStyle: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
        // ─ Top buttons (back + edit) ────────────────────
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(children: [
                _topBtn(Icons.arrow_back_rounded, () => Navigator.pop(context)),
                const Spacer(),
                if (isAdmin)
                  _topBtn(
                      Icons.edit_rounded,
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  ProductFormScreen(product: widget.product)))),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _topBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      );

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Icon(icon, color: AppTheme.primary, size: 20),
        ),
      );
}
