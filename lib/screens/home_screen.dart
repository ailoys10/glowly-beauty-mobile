import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../models/product_model.dart';
import '../config/app_theme.dart';
import '../widgets/product_card.dart';
import '../widgets/state_widgets.dart';
import '../utils/snackbar_helper.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();

  String _selectedCategory = '';
  bool _searchFocused = false;
  late AnimationController _headerCtrl;
  late Animation<double> _headerAnim;

  // --- Lifecycle ---

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _headerAnim = CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut);

    _searchFocus.addListener(() => setState(() => _searchFocused = _searchFocus.hasFocus));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().fetchProducts();
      _headerCtrl.forward();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _headerCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  // --- Actions ---

  void _goDetail(Product p) => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)));

  void _goEdit(Product p) => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductFormScreen(product: p)));

  Future<void> _confirmDelete(Product p) async {
    HapticFeedback.mediumImpact();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(color: AppTheme.error.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.delete_rounded, color: AppTheme.error, size: 30),
            ),
            const SizedBox(height: 16),
            const Text('Hapus Produk?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Produk "${p.name}" akan dihapus permanen.', textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textSecond, fontSize: 14)),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal'))),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(onPressed: () => Navigator.pop(context, true), style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error), child: const Text('Hapus'))),
            ]),
          ]),
        ),
      ),
    );

    if (ok == true && mounted) {
      final success = await context.read<ProductProvider>().deleteProduct(p.id);
      if (mounted) {
        success
            ? SnackBarHelper.showSuccess(context, 'Produk berhasil dihapus.')
            : SnackBarHelper.showError(context, context.read<ProductProvider>().errorMessage ?? 'Gagal menghapus.');
      }
    }
  }

  // --- UI Components ---

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Consumer<ProductProvider>(builder: (context, provider, _) {
        if (provider.isLoading) {
          return Column(children: [_buildHeader(isAdmin, provider), const Expanded(child: LoadingShimmer())]);
        }

        if (provider.hasError) {
          if (provider.errorMessage?.contains('Sesi habis') == true) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
            });
          }
          return Column(children: [
            _buildHeader(isAdmin, provider),
            Expanded(child: ErrorStateWidget(message: provider.errorMessage ?? 'Terjadi kesalahan.', onRetry: () => provider.fetchProducts())),
          ]);
        }

        return RefreshIndicator(
          color: AppTheme.primary,
          onRefresh: () => provider.fetchProducts(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(isAdmin, provider)),
              SliverToBoxAdapter(child: _buildCategoryChips()),

              if (provider.products.isEmpty)
                SliverFillRemaining(
                  child: EmptyStateWidget(
                    title: provider.searchQuery.isNotEmpty ? 'Produk tidak ditemukan' : 'Belum Ada Produk',
                    subtitle: provider.searchQuery.isNotEmpty ? 'Coba kata kunci lain' : (isAdmin ? 'Ketuk + untuk tambah produk baru' : 'Produk akan segera hadir untukmu!'),
                    onAction: isAdmin && provider.searchQuery.isEmpty ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductFormScreen())) : null,
                    actionLabel: 'Tambah Produk',
                    icon: Icons.shopping_bag_outlined,
                  ),
                )
              else ...[
                if (provider.searchQuery.isEmpty && _selectedCategory.isEmpty)
                  SliverToBoxAdapter(child: _buildBestSellerSection(provider, isAdmin)),

                SliverToBoxAdapter(child: _buildSectionHeader(provider)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, childAspectRatio: 0.70, crossAxisSpacing: 14, mainAxisSpacing: 14,
                    ),
                    delegate: SliverChildBuilderDelegate(
                          (_, i) {
                        final p = provider.products[i];
                        return TweenAnimationBuilder<double>(
                          key: ValueKey(p.id),
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: Duration(milliseconds: 250 + (i % 8) * 50),
                          curve: Curves.easeOut,
                          builder: (_, val, child) => Opacity(opacity: val, child: Transform.translate(offset: Offset(0, 16 * (1 - val)), child: child)),
                          child: ProductCard(
                            product: p,
                            onTap: () => _goDetail(p),
                            onEdit: () => _goEdit(p),
                            onDelete: () => _confirmDelete(p),
                          ),
                        );
                      },
                      childCount: provider.products.length,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }),
      floatingActionButton: context.watch<AuthProvider>().isAdmin ? _buildAdminFAB() : null,
    );
  }

  Widget _buildHeader(bool isAdmin, ProductProvider provider) {
    final user = context.watch<AuthProvider>().user;
    return Container(
      decoration: BoxDecoration(
        gradient: isAdmin
            ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF9D50BB), Color(0xFF7C3AED), Color(0xFF4C1D95)])
            : const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFF6EB4), Color(0xFFE91E8C), Color(0xFF9C1654)]),
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
        boxShadow: [BoxShadow(color: (isAdmin ? Colors.purple : Colors.pink).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 5))],
      ),
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Row(children: [
              Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.diamond_rounded, color: Colors.white, size: 18)),
              const SizedBox(width: 12),
              const Text('Glowly Beauty', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
              const Spacer(),
              if (isAdmin && provider.isActionLoading)
                const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
            ]),
          ),
          const SizedBox(height: 18),
          FadeTransition(
            opacity: _headerAnim,
            child: Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 32),
              child: isAdmin ? _buildAdminBanner(provider) : _buildUserBanner(user),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: _searchFocused
                    ? [BoxShadow(color: AppTheme.primary.withOpacity(0.25), blurRadius: 20, offset: const Offset(0, 6))]
                    : [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: TextField(
                controller: _searchCtrl,
                focusNode: _searchFocus,
                onChanged: (q) => context.read<ProductProvider>().searchProducts(q),
                style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                decoration: InputDecoration(
                  hintText: isAdmin ? 'Cari produk untuk dikelola...' : 'Cari serum, skincare, makeup...',
                  hintStyle: const TextStyle(color: AppTheme.textHint, fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary, size: 20),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(icon: const Icon(Icons.close_rounded, color: AppTheme.textSecond, size: 18), onPressed: () { _searchCtrl.clear(); context.read<ProductProvider>().searchProducts(''); })
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildUserBanner(user) => Row(children: [
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Welcome Back, ${user?.name.split(' ').first ?? 'Cantik'} ✨', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22, letterSpacing: -0.5)),
      const SizedBox(height: 4),
      Text('Elevate your daily glow routine. 💄', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13, fontWeight: FontWeight.w400)),
    ]),
    const Spacer(),
    Container(
      width: 46, height: 46,
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5)),
      child: Center(child: Text(user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'U', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700))),
    ),
  ]);

  Widget _buildAdminBanner(ProductProvider provider) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.2))),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 20)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('ADMIN MODE', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
        Consumer<ProductProvider>(builder: (_, p, __) => Text('${p.allProducts.length} produk aktif', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12))),
      ])),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
        child: const Text('ADMIN', style: TextStyle(color: Color(0xFF7C3AED), fontSize: 11, fontWeight: FontWeight.w800)),
      ),
    ]),
  );

  Widget _buildCategoryChips() {
    final cats = ['', ...Product.categories];
    final icons = {'': Icons.grid_view_rounded, 'Skincare': Icons.face_retouching_natural, 'Makeup': Icons.brush_rounded, 'Hair Care': Icons.dry_cleaning_rounded, 'Body Care': Icons.spa_rounded, 'Fragrance': Icons.air_rounded, 'Tools & Accessories': Icons.construction_rounded};

    return Container(
      height: 52,
      color: AppTheme.surface,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: cats.length,
        itemBuilder: (_, i) {
          final cat = cats[i];
          final isSelected = _selectedCategory == cat;
          return GestureDetector(
            onTap: () { HapticFeedback.selectionClick(); setState(() => _selectedCategory = cat); context.read<ProductProvider>().filterByCategory(cat); },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary : AppTheme.surfaceAlt,
                borderRadius: BorderRadius.circular(20),
                boxShadow: isSelected ? [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))] : [],
              ),
              child: Row(children: [
                Icon(icons[cat] ?? Icons.category_rounded, size: 13, color: isSelected ? Colors.white : AppTheme.textSecond),
                const SizedBox(width: 5),
                Text(cat.isEmpty ? 'Semua' : cat, style: TextStyle(color: isSelected ? Colors.white : AppTheme.textSecond, fontSize: 12, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400)),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBestSellerSection(ProductProvider provider, bool isAdmin) {
    final featured = provider.allProducts.where((p) => p.rating != null && p.rating! >= 4.7).take(6).toList();
    if (featured.isEmpty) return const SizedBox.shrink();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Row(children: [
          Container(width: 4, height: 20, decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppTheme.accent, AppTheme.primaryDark]), borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 10),
          const Text('TOP CHOICE', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const Spacer(),
          Text('${featured.length} produk', style: const TextStyle(color: AppTheme.textSecond, fontSize: 12)),
        ]),
      ),
      SizedBox(
        height: 210,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          itemCount: featured.length,
          itemBuilder: (_, i) => Padding(
            padding: EdgeInsets.only(right: i < featured.length - 1 ? 12 : 0),
            child: TweenAnimationBuilder<double>(
              key: ValueKey('feat_${featured[i].id}'),
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 300 + i * 60),
              builder: (_, val, child) => Opacity(opacity: val, child: Transform.translate(offset: Offset(20 * (1 - val), 0), child: child)),
              child: FeaturedProductCard(
                product: featured[i],
                onTap: () => _goDetail(featured[i]),
                onEdit: () => _goEdit(featured[i]),
                onDelete: () => _confirmDelete(featured[i]),
              ),
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _buildSectionHeader(ProductProvider provider) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
    child: Row(children: [
      Container(width: 4, height: 20, decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 10),
      Text(_selectedCategory.isEmpty ? 'Semua Produk' : _selectedCategory, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(width: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: AppTheme.primaryLight, borderRadius: BorderRadius.circular(8)),
        child: Text('${provider.products.length}', style: const TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.w700)),
      ),
    ]),
  );

  Widget _buildAdminFAB() => Container(
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF9D50BB), Color(0xFF7C3AED)]), borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: const Color(0xFF7C3AED).withOpacity(0.45), blurRadius: 20, offset: const Offset(0, 8))]),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductFormScreen())),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.add_rounded, color: Colors.white, size: 22),
            SizedBox(width: 8),
            Text('Tambah Produk', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
          ]),
        ),
      ),
    ),
  );
}