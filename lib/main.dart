// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

// PROVIDERS
import 'providers/cart_provider.dart';

// AUTH
import 'src/auth/login_page.dart';
import 'src/auth/register_page.dart';
import 'src/auth/reset_password_page.dart';
import 'src/auth/auth_service.dart';

// USER PAGES
import 'src/screens/home_page.dart';
import 'src/screens/transaksi_page.dart';
import 'src/screens/rincian_pesanan_page.dart';
import 'src/screens/pembayaran_page.dart';
import 'src/screens/pembayaran_berhasil_page.dart';

// ADMIN PAGES
import 'src/screens/admin/admin_dashboard_page.dart';
import 'src/screens/admin/tambah_produk_page.dart';
import 'src/screens/admin/kelola_produk_page.dart';
import 'src/screens/admin/edit_produk_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const MaxipayApp(),
    ),
  );
}

class MaxipayApp extends StatelessWidget {
  const MaxipayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maxipay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFDF7FF),
        primaryColor: const Color(0xFF6D4AFF),
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFF6D4AFF),
          secondary: const Color(0xFF9B77FF),
        ),
        fontFamily: 'Roboto',
      ),

      /// 👉 AuthGate akan menentukan:
      /// - kalau belum login → ke LoginPage
      /// - kalau login sebagai user → ke HomePage
      /// - kalau login sebagai admin → ke AdminDashboardPage
      home: const AuthGate(),

      routes: {
        // AUTH ROUTES
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        '/reset-password': (_) => const ResetPasswordPage(),

        // USER ROUTES
        '/home': (_) => const HomePage(),
        '/cart': (_) => const TransaksiPage(),
        '/checkout': (_) => const RincianPesananPage(),
        '/payment': (_) => const PembayaranPage(),
        '/success': (_) => const PembayaranBerhasilPage(),

        // ADMIN ROUTES
        '/admin': (_) => const AdminDashboardPage(),
        '/admin/tambah': (_) => const TambahProdukPage(),
        '/admin/kelola': (_) => const KelolaProdukPage(),
        '/admin/edit': (_) => const EditProdukPage(),
      },
    );
  }
}

/// 🔐 Widget kecil untuk auto-login / auto-redirect berdasarkan role
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: AuthService().getCurrentUserRole(),
      builder: (context, snapshot) {
        // Masih loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Tidak ada user login
        if (!snapshot.hasData || snapshot.data == null) {
          return const LoginPage();
        }

        final role = snapshot.data!;
        if (role == 'admin') {
          return const AdminDashboardPage();
        } else {
          return const HomePage();
        }
      },
    );
  }
}
