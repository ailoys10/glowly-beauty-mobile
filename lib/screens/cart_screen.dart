import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/cart_model.dart';
import '../config/app_theme.dart';
import '../utils/snackbar_helper.dart';
import 'main_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final Set<int> _selected = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cart = context.read<CartProvider>();
      setState(() => _selected.addAll(cart.items.map((i) => i.id)));
    });
  }

  // --- Logic Methods ---

  Future<void> _checkout(CartProvider cart) async {
    final selectedItems = cart.items.where((i) => _selected.contains(i.id)).toList();

    if (selectedItems.isEmpty) {
      SnackBarHelper.showInfo(context, 'Pilih produk untuk di-checkout');
      return;
    }

    HapticFeedback.mediumImpact();

    final confirmed = await _showConfirmationDialog(selectedItems);
    if (confirmed != true) return;

    if (mounted) _showLoadingDialog();

    try {
      final cartItemIds = selectedItems.map((item) => item.id).toList();
      await cart.checkout(cartItemIds);

      if (mounted) {
        Navigator.pop(context);
        setState(() => _selected.clear());
        SnackBarHelper.showSuccess(context, '${selectedItems.length} item berhasil dipesan! 🎉');
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        SnackBarHelper.showError(context, 'Checkout gagal: $e');
      }
    }
  }

  Future<bool?> _showConfirmationDialog(List<CartItem> items) {
    return showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.shopping_bag_rounded, color: AppTheme.primary, size: 30),
            ),
            const SizedBox(height: 16),
            const Text('Konfirmasi Pesanan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Pesan ${items.length} item?', style: const TextStyle(color: AppTheme.textSecond)),
            const SizedBox(height: 8),
            Text(_fmt(_total(items)), style: const TextStyle(color: AppTheme.primary, fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal'))),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(onPressed: () => Navigator.pop(context, true), style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary), child: const Text('Pesan'))),
            ]),
          ]),
        ),
      ),
    );
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Dialog(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Memproses pesanan...', style: TextStyle(fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }

  // --- Helpers ---

  double _total(List<CartItem> items) => items.where((i) => _selected.contains(i.id)).fold(0.0, (s, i) => s + i.totalPrice);

  String _fmt(double v) {
    final f = v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
    return 'Rp $f';
  }

  // --- UI Components ---

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.bg,
    appBar: AppBar(
      backgroundColor: AppTheme.surface,
      title: const Text('Keranjang Belanja', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
      actions: [
        Consumer<CartProvider>(
          builder: (_, cart, __) => cart.isEmpty
              ? const SizedBox()
              : TextButton(
            onPressed: () { cart.clearCart(); _selected.clear(); },
            child: const Text('Kosongkan', style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    ),
    body: Consumer<CartProvider>(builder: (context, cart, _) {
      if (cart.isEmpty) return _emptyCart();
      return Column(children: [
        _buildSelectionBar(cart),
        const Divider(height: 1),
        Expanded(child: _buildCartList(cart)),
        _buildCheckoutBar(cart),
      ]);
    }),
  );

  Widget _buildSelectionBar(CartProvider cart) => Container(
    color: AppTheme.surface,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    child: Row(children: [
      _Checkbox(
        value: _selected.length == cart.items.length,
        onTap: () => setState(() {
          _selected.length == cart.items.length
              ? _selected.clear()
              : _selected.addAll(cart.items.map((i) => i.id));
        }),
      ),
      const SizedBox(width: 12),
      Text('Pilih Semua (${cart.items.length})', style: const TextStyle(fontWeight: FontWeight.w600)),
      const Spacer(),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: AppTheme.primaryLight, borderRadius: BorderRadius.circular(10)),
        child: Text('${_selected.length} dipilih', style: const TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    ]),
  );

  Widget _buildCartList(CartProvider cart) => ListView.separated(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
    itemCount: cart.items.length,
    separatorBuilder: (_, __) => const SizedBox(height: 10),
    itemBuilder: (_, i) {
      final item = cart.items[i];
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: Duration(milliseconds: 200 + i * 50),
        curve: Curves.easeOut,
        builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child)),
        child: _CartItem(
          item: item,
          selected: _selected.contains(item.id),
          onToggle: () => setState(() => _selected.contains(item.id) ? _selected.remove(item.id) : _selected.add(item.id)),
          cart: cart,
        ),
      );
    },
  );

  Widget _buildCheckoutBar(CartProvider cart) {
    final total = _total(cart.items);
    final hasSel = _selected.isNotEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
      decoration: BoxDecoration(color: AppTheme.surface, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 20, offset: const Offset(0, -6))]),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Total Pembayaran', style: TextStyle(color: AppTheme.textSecond, fontSize: 12)),
          Text(hasSel ? _fmt(total) : 'Rp 0', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.primary)),
        ]),
        const SizedBox(width: 16),
        Expanded(
          child: GestureDetector(
            onTap: hasSel ? () => _checkout(cart) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 52,
              decoration: BoxDecoration(
                gradient: hasSel ? const LinearGradient(colors: [AppTheme.accent, AppTheme.primary, AppTheme.primaryDark]) : null,
                color: hasSel ? null : AppTheme.surfaceAlt,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(child: Text(hasSel ? 'Checkout (${_selected.length})' : 'Pilih Produk', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _emptyCart() => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 100, height: 100, decoration: const BoxDecoration(color: AppTheme.primaryLight, shape: BoxShape.circle), child: const Icon(Icons.shopping_cart_outlined, size: 48, color: AppTheme.primary)),
      const SizedBox(height: 20),
      const Text('Keranjang Kosong', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: () {
          context.read<CartProvider>().clearCart();
          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const MainScreen()), (route) => false);
        },
        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12)),
        child: const Text('Mulai Belanja', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    ]),
  );
}

// --- Sub-widgets ---
class _CartItem extends StatelessWidget {
  final CartItem item;
  final bool selected;
  final VoidCallback onToggle;
  final CartProvider cart;

  const _CartItem({
    required this.item,
    required this.selected,
    required this.onToggle,
    required this.cart,
  });

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: selected ? AppTheme.primary.withOpacity(0.4) : AppTheme.border, width: selected ? 1.5 : 1),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        _Checkbox(value: selected, onTap: onToggle),
        const SizedBox(width: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 68, height: 68,
            child: item.product.imageUrl.isNotEmpty
                ? Image.network(item.product.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: AppTheme.primaryLight, child: const Icon(Icons.diamond_rounded, color: AppTheme.primary, size: 28)))
                : Container(color: AppTheme.primaryLight, child: const Icon(Icons.diamond_rounded, color: AppTheme.primary, size: 28)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, height: 1.3)),
              Text(item.product.category, style: const TextStyle(color: AppTheme.textSecond, fontSize: 11)),
              const SizedBox(height: 8),
              Text(item.formattedTotalPrice, style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w800, fontSize: 14)),
            ])),
        Column(children: [
          GestureDetector(
            onTap: () => cart.removeItemById(item.id),
            child: Container(width: 24, height: 24, decoration: BoxDecoration(color: AppTheme.error.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.close_rounded, size: 14, color: AppTheme.error)),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(color: AppTheme.primaryLight, borderRadius: BorderRadius.circular(10)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              InkWell(onTap: () => cart.decreaseQuantity(item.product.id), child: const Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6), child: Icon(Icons.remove, size: 13, color: AppTheme.primary))),
              Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primary, fontSize: 13)),
              InkWell(onTap: () => cart.increaseQuantity(item.product.id), child: const Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6), child: Icon(Icons.add, size: 13, color: AppTheme.primary))),
            ]),
          ),
        ]),
      ]),
    ),
  );
}

class _Checkbox extends StatelessWidget {
  final bool value;
  final VoidCallback onTap;
  const _Checkbox({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: value ? AppTheme.primary : Colors.transparent,
        border: Border.all(color: value ? AppTheme.primary : Colors.grey[350]!, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: value ? const Icon(Icons.check_rounded, color: Colors.white, size: 14) : null,
    ),
  );
}