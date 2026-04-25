// lib/screens/product_form_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/product_provider.dart';
import '../models/product_model.dart';
import '../config/app_theme.dart';
import '../widgets/custom_text_field.dart';
import '../utils/snackbar_helper.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});
  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();

  String _category = Product.categories.first;
  File? _pickedFile;
  bool _useFile = false;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        duration: const Duration(milliseconds: 400), vsync: this);
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _animCtrl.forward();
    if (_isEdit) {
      final p = widget.product!;
      _nameCtrl.text = p.name;
      _descCtrl.text = p.description;
      _priceCtrl.text = p.price.toStringAsFixed(0);
      _stockCtrl.text = p.stock.toString();
      _urlCtrl.text = p.imageUrl;
      _category = Product.categories.contains(p.category)
          ? p.category
          : Product.categories.first;
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    for (final c in [_nameCtrl, _descCtrl, _priceCtrl, _stockCtrl, _urlCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await ImagePicker()
          .pickImage(source: source, imageQuality: 85, maxWidth: 1000);
      if (picked != null && mounted) {
        setState(() {
          _pickedFile = File(picked.path);
          _useFile = true;
          _urlCtrl.clear();
        });
      }
    } catch (_) {
      if (mounted) SnackBarHelper.showError(context, 'Gagal memilih gambar.');
    }
  }

  void _showPickSheet() {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2))),
          const Text('Pilih Sumber Foto',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
                child: _sourceBtn(
                    Icons.photo_library_rounded, 'Galeri', AppTheme.primary,
                    () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            })),
            const SizedBox(width: 12),
            Expanded(
                child: _sourceBtn(
                    Icons.camera_alt_rounded, 'Kamera', AppTheme.accent, () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            })),
          ]),
          if (_useFile || _urlCtrl.text.isNotEmpty) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _useFile = false;
                  _pickedFile = null;
                  _urlCtrl.clear();
                });
              },
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppTheme.error, size: 16),
              label: const Text('Hapus Foto',
                  style: TextStyle(color: AppTheme.error)),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _sourceBtn(
          IconData icon, String label, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: color.withOpacity(0.07),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Column(children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(label,
                style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          ]),
        ),
      );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final imageUrl = _useFile ? '' : _urlCtrl.text.trim();
    final product = Product(
      id: widget.product?.id ?? 0,
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price: double.tryParse(_priceCtrl.text) ?? 0,
      stock: int.tryParse(_stockCtrl.text) ?? 0,
      category: _category,
      imageUrl: imageUrl,
    );
    final provider = context.read<ProductProvider>();
    final imageFile = _useFile ? _pickedFile : null;
    final success = _isEdit
        ? await provider.updateProduct(widget.product!.id, product,
            imageFile: imageFile)
        : await provider.addProduct(product, imageFile: imageFile);
    if (!mounted) return;
    if (success) {
      SnackBarHelper.showSuccess(context,
          _isEdit ? 'Produk berhasil diperbarui ✨' : 'Produk ditambahkan! 🎉');
      Navigator.pop(context);
    } else {
      SnackBarHelper.showError(
          context, provider.errorMessage ?? 'Gagal menyimpan produk.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppTheme.bg,
        appBar: AppBar(
          backgroundColor: const Color(0xFF7C3AED),
          foregroundColor: Colors.white,
          title: Text(_isEdit ? 'Edit Produk' : 'Tambah Produk',
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: Colors.white)),
          elevation: 0,
          centerTitle: true,
        ),
        body: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ─ Foto ──────────────────────────────────
                    _photoSection(),
                    const SizedBox(height: 24),

                    // ─ Info ──────────────────────────────────
                    _sectionLabel('Informasi Produk'),
                    const SizedBox(height: 12),
                    CustomTextField(
                        controller: _nameCtrl,
                        label: 'Nama Produk',
                        hint: 'Masukkan nama produk',
                        prefixIcon: Icons.shopping_bag_outlined,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty)
                            return 'Nama wajib diisi';
                          if (v.trim().length < 3) return 'Minimal 3 karakter';
                          return null;
                        }),
                    const SizedBox(height: 12),
                    CustomTextField(
                        controller: _descCtrl,
                        label: 'Deskripsi',
                        hint: 'Deskripsikan produk...',
                        maxLines: 3,
                        prefixIcon: Icons.notes_rounded,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty)
                            return 'Deskripsi wajib diisi';
                          return null;
                        }),
                    const SizedBox(height: 12),
                    // Dropdown kategori
                    DropdownButtonFormField<String>(
                      value: _category,
                      decoration: InputDecoration(
                        labelText: 'Kategori',
                        prefixIcon: const Icon(Icons.category_outlined,
                            color: AppTheme.primary),
                        filled: true,
                        fillColor: AppTheme.surface,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: AppTheme.border)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: AppTheme.border)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                                color: AppTheme.primary, width: 1.5)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 15),
                      ),
                      items: Product.categories
                          .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                    const SizedBox(height: 22),

                    // ─ Harga & Stok ──────────────────────────
                    _sectionLabel('Harga & Stok'),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                          child: CustomTextField(
                              controller: _priceCtrl,
                              label: 'Harga (Rp)',
                              hint: '150000',
                              prefixIcon: Icons.payments_outlined,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return 'Wajib diisi';
                                if ((double.tryParse(v) ?? 0) <= 0)
                                  return 'Tidak valid';
                                return null;
                              })),
                      const SizedBox(width: 12),
                      Expanded(
                          child: CustomTextField(
                              controller: _stockCtrl,
                              label: 'Stok',
                              hint: '100',
                              prefixIcon: Icons.inventory_2_outlined,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return 'Wajib diisi';
                                if ((int.tryParse(v) ?? -1) < 0)
                                  return 'Tidak valid';
                                return null;
                              })),
                    ]),
                    const SizedBox(height: 30),

                    // ─ Tombol submit ─────────────────────────
                    Consumer<ProductProvider>(
                      builder: (_, p, __) => p.isActionLoading
                          ? Container(
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [
                                  Color(0xFF9D50BB),
                                  Color(0xFF7C3AED)
                                ]),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Center(
                                  child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                          strokeCap: StrokeCap.round)),
                                  SizedBox(width: 12),
                                  Text('Menyimpan...',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15)),
                                ],
                              )),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [
                                  Color(0xFF9D50BB),
                                  Color(0xFF7C3AED)
                                ]),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                      color: const Color(0xFF7C3AED)
                                          .withOpacity(0.35),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6))
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: _submit,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15),
                                    child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                              _isEdit
                                                  ? Icons.save_rounded
                                                  : Icons.add_circle_rounded,
                                              color: Colors.white,
                                              size: 18),
                                          const SizedBox(width: 8),
                                          Text(
                                              _isEdit
                                                  ? 'Simpan Perubahan'
                                                  : 'Tambah Produk',
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700)),
                                        ]),
                                  ),
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        side: const BorderSide(color: AppTheme.border),
                        foregroundColor: AppTheme.textSecond,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Batal'),
                    ),
                    const SizedBox(height: 32),
                  ]),
            ),
          ),
        ),
      );

  Widget _photoSection() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionLabel('Foto Produk'),
        const SizedBox(height: 12),
        // Preview area
        GestureDetector(
          onTap: _showPickSheet,
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              color: AppTheme.primaryLight,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: AppTheme.primary.withOpacity(0.3), width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: _photoPreview(),
          ),
        ),
        const SizedBox(height: 10),
        if (!_useFile) ...[
          Row(children: [
            Expanded(
                child: CustomTextField(
              controller: _urlCtrl,
              label: 'URL Gambar (Opsional)',
              hint: 'https://...',
              prefixIcon: Icons.link_rounded,
              suffix: IconButton(
                icon: const Icon(Icons.refresh_rounded,
                    size: 18, color: AppTheme.primary),
                onPressed: () => setState(() {}),
              ),
            )),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => _pickImage(ImageSource.gallery),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.photo_library_rounded,
                    color: Colors.white, size: 22),
              ),
            ),
          ]),
        ] else ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.success.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.success.withOpacity(0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.check_circle_rounded,
                  color: AppTheme.success, size: 16),
              const SizedBox(width: 8),
              const Expanded(
                  child: Text('Foto berhasil dipilih',
                      style: TextStyle(
                          color: AppTheme.success,
                          fontWeight: FontWeight.w600,
                          fontSize: 13))),
              GestureDetector(
                onTap: () => setState(() {
                  _useFile = false;
                  _pickedFile = null;
                }),
                child: const Icon(Icons.close_rounded,
                    color: AppTheme.error, size: 16),
              ),
            ]),
          ),
        ],
      ]);

  Widget _photoPreview() {
    if (_useFile && _pickedFile != null) {
      return Stack(fit: StackFit.expand, children: [
        Image.file(_pickedFile!, fit: BoxFit.cover),
        Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: Colors.black45,
              child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.touch_app_rounded,
                        color: Colors.white, size: 14),
                    SizedBox(width: 6),
                    Text('Ketuk untuk ganti',
                        style: TextStyle(color: Colors.white, fontSize: 12)),
                  ]),
            )),
      ]);
    }
    if (!_useFile && _urlCtrl.text.isNotEmpty) {
      return Stack(fit: StackFit.expand, children: [
        Image.network(_urlCtrl.text,
            fit: BoxFit.cover, errorBuilder: (_, __, ___) => _emptyPhoto()),
        Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: Colors.black45,
              child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.touch_app_rounded,
                        color: Colors.white, size: 14),
                    SizedBox(width: 6),
                    Text('Ketuk untuk ganti',
                        style: TextStyle(color: Colors.white, fontSize: 12)),
                  ]),
            )),
      ]);
    }
    return _emptyPhoto();
  }

  Widget _emptyPhoto() =>
      Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.add_photo_alternate_rounded,
              size: 30, color: AppTheme.primary),
        ),
        const SizedBox(height: 12),
        const Text('Ketuk untuk pilih foto',
            style: TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: 14)),
        const SizedBox(height: 4),
        const Text('Galeri atau Kamera',
            style: TextStyle(color: AppTheme.textSecond, fontSize: 12)),
      ]);

  Widget _sectionLabel(String t) => Row(children: [
        Container(
            width: 3,
            height: 18,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF9D50BB), Color(0xFF7C3AED)]),
              borderRadius: BorderRadius.circular(2),
            )),
        const SizedBox(width: 10),
        Text(t,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary)),
      ]);
}
