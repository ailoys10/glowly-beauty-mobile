// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../config/app_theme.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/glowly_logo.dart';
import '../utils/snackbar_helper.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        duration: const Duration(milliseconds: 900), vsync: this);
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _slide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.login(_emailCtrl.text.trim(), _passCtrl.text);

    if (!mounted) return;
    if (success) {
      final cart = context.read<CartProvider>();
      await cart.fetchCartFromServer();

      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ));
    } else {
      SnackBarHelper.showError(context, auth.errorMessage ?? 'Login gagal.');
      auth.clearError();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          // Background gradient
          Container(
              decoration:
                  const BoxDecoration(gradient: AppTheme.headerGradient)),
          // Dekorasi
          Positioned(
              top: -60,
              right: -60,
              child: _deco(200, Colors.white.withOpacity(0.07))),
          Positioned(
              top: 80,
              left: -30,
              child: _deco(120, Colors.white.withOpacity(0.05))),
          SafeArea(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height -
                        MediaQuery.of(context).padding.top),
                child: Column(children: [
                  // ─ Logo ────────────────────────────────
                  FadeTransition(
                    opacity: _fade,
                    child: const Padding(
                      padding: EdgeInsets.fromLTRB(24, 52, 24, 40),
                      child: GlowlyLogo(size: 76),
                    ),
                  ),
                  // ─ Card ────────────────────────────────
                  SlideTransition(
                    position: _slide,
                    child: FadeTransition(
                      opacity: _fade,
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 40,
                                offset: const Offset(0, 16)),
                            BoxShadow(
                                color: AppTheme.primary.withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 8)),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text('Selamat Datang ',
                                    style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.textPrimary)),
                                const SizedBox(height: 4),
                                const Text('Masuk untuk melanjutkan belanja',
                                    style: TextStyle(
                                        color: AppTheme.textSecond,
                                        fontSize: 14)),
                                const SizedBox(height: 28),
                                CustomTextField(
                                  controller: _emailCtrl,
                                  label: 'Email',
                                  hint: 'nama@email.com',
                                  prefixIcon: Icons.email_outlined,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (v) {
                                    if (v == null || v.isEmpty)
                                      return 'Email wajib diisi';
                                    if (!v.contains('@'))
                                      return 'Email tidak valid';
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  controller: _passCtrl,
                                  label: 'Password',
                                  hint: 'Minimal 6 karakter',
                                  prefixIcon: Icons.lock_outline_rounded,
                                  obscureText: true,
                                  validator: (v) {
                                    if (v == null || v.isEmpty)
                                      return 'Password wajib diisi';
                                    if (v.length < 6)
                                      return 'Password minimal 6 karakter';
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 24),
                                Consumer<AuthProvider>(
                                  builder: (_, auth, __) => auth.isLoading
                                      ? Container(
                                          height: 52,
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                                colors: [
                                                  AppTheme.accent,
                                                  AppTheme.primary,
                                                  AppTheme.primaryDark
                                                ]),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: const Center(
                                              child: SizedBox(
                                                  width: 22,
                                                  height: 22,
                                                  child:
                                                      CircularProgressIndicator(
                                                          color: Colors.white,
                                                          strokeWidth: 2.5,
                                                          strokeCap: StrokeCap
                                                              .round))),
                                        )
                                      : _GradientButton(
                                          onTap: _login, label: 'Masuk'),
                                ),
                                const SizedBox(height: 20),
                              ]),
                        ),
                      ),
                    ),
                  ),
                  FadeTransition(
                    opacity: _fade,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Text('© 2026 Glowly Beauty',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 12)),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      );

  Widget _demoAccount(IconData icon, String role, String email, String pass) =>
      Row(children: [
        Icon(icon, size: 12, color: AppTheme.primary),
        const SizedBox(width: 6),
        Text('$role: ',
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary)),
        Text('$email / $pass',
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecond)),
      ]);

  Widget _deco(double size, Color color) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color));
}

class _GradientButton extends StatelessWidget {
  final VoidCallback onTap;
  final String label;
  const _GradientButton({required this.onTap, required this.label});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [
              AppTheme.accent,
              AppTheme.primary,
              AppTheme.primaryDark
            ]),
            borderRadius: BorderRadius.circular(14),
            boxShadow: AppTheme.buttonShadow,
          ),
          child: Center(
              child: Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3))),
        ),
      );
}
