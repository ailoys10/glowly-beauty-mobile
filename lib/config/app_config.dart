class AppConfig {
  // --- App Identity ---
  static const String appName = 'Glowly Beauty';
  static const String appTagline = 'Your Beauty, Our Priority';
  // --- Network Configuration ---
  // Pastikan IP sesuai dengan IP laptop/server yang menjalankan backend
  static const String baseUrl = 'http://192.168.1.4:3000';
  // --- API Endpoints ---
  // Auth
  static const String authBase = '/auth';
  static const String loginEndpoint = '$authBase/login';
  static const String registerEndpoint = '$authBase/register';
  // Products
  static const String productsEndpoint = '/products';
  // Cart
  static const String cartEndpoint = '/cart';
}