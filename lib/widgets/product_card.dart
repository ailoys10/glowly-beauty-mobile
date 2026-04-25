// lib/widgets/product_card.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../config/app_theme.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool isFeatured;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onEdit,
    this.onDelete,
    this.isFeatured = false,
  });
  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
        duration: const Duration(milliseconds: 120), vsync: this);
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.95)
        .animate(CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    super.dispose();
  }

  void _onTapDown(_) => _scaleCtrl.forward();
  void _onTapUp(_) async {
    await _scaleCtrl.reverse();
    widget.onTap();
  }

  void _onTapCancel() => _scaleCtrl.reverse();

  // ─── Admin bottom sheet ───────────────────────────────
  void _showAdminSheet(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2))),
          // Product info mini
          Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 56,
                height: 56,
                child: widget.product.imageUrl.isNotEmpty
                    ? Image.network(widget.product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                            color: AppTheme.primaryLight,
                            child: const Icon(Icons.diamond_rounded,
                                color: AppTheme.primary, size: 24)))
                    : Container(
                        color: AppTheme.primaryLight,
                        child: const Icon(Icons.diamond_rounded,
                            color: AppTheme.primary, size: 24)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(widget.product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppTheme.textPrimary)),
                  const SizedBox(height: 2),
                  Text(widget.product.formattedPrice,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      )),
                ])),
          ]),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 8),
          // Edit button
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.pop(context);
              widget.onEdit?.call();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(children: [
                Icon(Icons.edit_rounded, color: AppTheme.primary, size: 20),
                SizedBox(width: 14),
                Text('Edit Produk',
                    style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15)),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          // Delete button
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.pop(context);
              widget.onDelete?.call();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppTheme.error.withOpacity(0.06),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(children: [
                Icon(Icons.delete_rounded, color: AppTheme.error, size: 20),
                SizedBox(width: 14),
                Text('Hapus Produk',
                    style: TextStyle(
                        color: AppTheme.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 15)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final cart = context.watch<CartProvider>();
    final inCart = cart.isInCart(widget.product.id);

    return AnimatedBuilder(
      animation: _scaleAnim,
      builder: (_, child) =>
          Transform.scale(scale: _scaleAnim.value, child: child),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.withOpacity(0.15), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black
                    .withOpacity(0.06), // Dibuat lebih tipis dari biasanya
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ─ Image ────────────────────────────────────
            Expanded(
                flex: 11,
                child: Stack(children: [
                  // Foto
                  Positioned.fill(child: _buildImage()),
                  // Gradient overlay bawah
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.35)
                          ],
                          stops: const [0.5, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Badge atas kiri
                  Positioned(top: 10, left: 10, child: _buildBadge()),
                  // Admin menu (kanan atas)
                  if (isAdmin)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: () => _showAdminSheet(context),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.35),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.more_vert_rounded,
                              color: Colors.white, size: 17),
                        ),
                      ),
                    ),
                  // User: cart button (kanan bawah image)
                  if (!isAdmin && widget.product.isAvailable)
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: _buildCartBtn(context, cart, inCart),
                    ),
                  // Habis overlay
                  if (!widget.product.isAvailable)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black.withOpacity(0.5),
                        child: const Center(
                          child: Text('HABIS',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  letterSpacing: 2.5)),
                        ),
                      ),
                    ),
                ])),
            // ─ Info ─────────────────────────────────────
            Expanded(
              flex: 9,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 13, // Sedikit lebih besar
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                            height: 1.3),
                      ),
                      const SizedBox(height: 6), // Spasi ditambah

                      // Rating & Stock Row
                      Row(
                        children: [
                          if (widget.product.rating != null &&
                              widget.product.rating! > 0) ...[
                            const Icon(Icons.star_rounded,
                                size: 12, color: Color(0xFFFBBF24)),
                            const SizedBox(width: 2),
                            Text(widget.product.rating!.toStringAsFixed(1),
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecond,
                                    fontWeight: FontWeight.w500)),
                            const SizedBox(width: 8),
                          ],
                          Text('Stok ${widget.product.stock}',
                              style: const TextStyle(
                                  fontSize: 10, color: AppTheme.textHint)),
                        ],
                      ),
                      const Spacer(),

                      // Harga dibuat lebih menonjol
                      Text(
                        widget.product.formattedPrice,
                        style: const TextStyle(
                            fontSize: 15, // Harga lebih gede
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary,
                            letterSpacing: -0.2),
                      ),
                    ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildImage() {
    const placeholder = ColoredBox(
        color: AppTheme.primaryLight,
        child: Center(
            child: Icon(Icons.diamond_rounded,
                size: 40, color: AppTheme.primary)));
    return Hero(
      tag: widget.product.id.toString(),
      child: widget.product.imageUrl.isNotEmpty
          ? Image.network(
              widget.product.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
              loadingBuilder: (_, child, prog) => prog == null
                  ? child
                  : Container(
                      color: AppTheme.primaryLight,
                      child: const Center(
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.primary,
                              strokeCap: StrokeCap.round))),
            )
          : placeholder,
    );
  }

  Widget _buildBadge() {
    String? label;
    Color bg = AppTheme.primary; // <-- Pastikan ini ada di awal fungsi!
    IconData icon = Icons.star_rounded;

    // 1. Logic untuk menentukan label dan warna
    if (widget.product.rating != null && widget.product.rating! >= 4.8) {
      label = 'Best Seller';
      bg = const Color(0xFFFF715B); // Oranye-pink
      icon = Icons.local_fire_department_rounded;
    } else if (widget.product.id > 20) {
      label = 'New Arrival';
      bg = const Color(0xFF4ACFDD); // Biru cyan
      icon = Icons.auto_awesome_rounded;
    } else if (widget.product.stock < 10 && widget.product.stock > 0) {
      label = 'Terbatas';
      bg = const Color(0xFFF7B731); // Kuning emas
      icon = Icons.timer_rounded;
    }

    // 2. Jika tidak ada label, jangan tampilkan apa-apa
    if (label == null) return const SizedBox.shrink();

    // 3. Return UI Badge
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bg.withOpacity(0.9), bg],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
        boxShadow: [
          BoxShadow(
            color: bg.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: Colors.white),
          const SizedBox(width: 3),
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartBtn(BuildContext ctx, CartProvider cart, bool inCart) {
    final qty = cart.getQuantity(widget.product.id);
    if (inCart) {
      return Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF9D50BB), AppTheme.primary], // Gradasi Ungu
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: AppTheme.primary.withOpacity(0.3),
                blurRadius: 6,
                offset: const Offset(0, 3)),
          ],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _cartBtn(
              Icons.remove, () => cart.decreaseQuantity(widget.product.id)),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text('$qty',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13))),
          _cartBtn(Icons.add, () => cart.increaseQuantity(widget.product.id)),
        ]),
      );
    }
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        cart.addToCart(widget.product, 1);
      },
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppTheme.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: AppTheme.primary.withOpacity(0.45),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
      ),
    );
  }

  Widget _cartBtn(IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Icon(icon, color: Colors.white, size: 14),
        ),
      );
}

// ─── Featured / Best Seller Card (Horizontal) ─────────────
class FeaturedProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  const FeaturedProductCard(
      {super.key,
      required this.product,
      required this.onTap,
      this.onEdit,
      this.onDelete});
  @override
  State<FeaturedProductCard> createState() => _FeaturedCardState();
}

class _FeaturedCardState extends State<FeaturedProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        duration: const Duration(milliseconds: 100), vsync: this);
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

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4))
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          // Full image background
          Positioned.fill(
            child: widget.product.imageUrl.isNotEmpty
                ? Image.network(widget.product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        color: AppTheme.primaryLight,
                        child: const Center(
                            child: Icon(Icons.diamond_rounded,
                                size: 48, color: AppTheme.primary))))
                : Container(
                    color: AppTheme.primaryLight,
                    child: const Center(
                        child: Icon(Icons.diamond_rounded,
                            size: 48, color: AppTheme.primary))),
          ),
          // Gradient overlay
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.05),
                    Colors.black.withOpacity(0.75)
                  ],
                  stops: const [0.3, 1.0],
                ),
              ),
            ),
          ),
          // Best seller badge
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF715B), Color(0xFFFF6B00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.local_fire_department_rounded,
                      size: 10, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'BEST SELLER',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Admin menu
          if (isAdmin)
            Positioned(
              top: 6,
              right: 6,
              child: GestureDetector(
                onTap: () => _showAdminSheet(context),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.more_vert_rounded,
                      color: Colors.white, size: 16),
                ),
              ),
            ),
          // Info bawah
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.3,
                        )),
                    const SizedBox(height: 6),
                    Row(children: [
                      Expanded(
                        child: Text(widget.product.formattedPrice,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12)),
                      ),
                      if (!isAdmin && widget.product.isAvailable)
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            cart.addToCart(widget.product, 1);
                          },
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color:
                                  inCart ? AppTheme.success : AppTheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                                inCart
                                    ? Icons.check_rounded
                                    : Icons.add_rounded,
                                color: Colors.white,
                                size: 16),
                          ),
                        ),
                    ]),
                  ]),
            ),
          ),
        ]),
      ),
    );
  }

  void _showAdminSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2))),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.pop(context);
              widget.onEdit?.call();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(14)),
              child: const Row(children: [
                Icon(Icons.edit_rounded, color: AppTheme.primary, size: 20),
                SizedBox(width: 14),
                Text('Edit Produk',
                    style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15)),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.pop(context);
              widget.onDelete?.call();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                  color: AppTheme.error.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(14)),
              child: const Row(children: [
                Icon(Icons.delete_rounded, color: AppTheme.error, size: 20),
                SizedBox(width: 14),
                Text('Hapus Produk',
                    style: TextStyle(
                        color: AppTheme.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 15)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
