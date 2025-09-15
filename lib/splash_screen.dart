import 'dart:async';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'login_page.dart';

// SplashScreen adalah halaman pertama yang muncul saat aplikasi dibuka.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Fungsi ini akan dijalankan sekali saat widget pertama kali dibuat.
    _navigateToLogin();
  }

  // Method untuk berpindah ke halaman login setelah jeda waktu.
  void _navigateToLogin() {
    Timer(const Duration(seconds: 3), () {
      // pushReplacement digunakan agar pengguna tidak bisa kembali ke splash screen.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HalamanLogin()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold dengan warna latar belakang utama.
    return const Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ikon aplikasi
            Icon(
              Icons.fingerprint,
              color: Colors.white,
              size: 100.0,
            ),
            SizedBox(height: 24),
            // Nama aplikasi
            Text(
              'Aplikasi Absensi',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
