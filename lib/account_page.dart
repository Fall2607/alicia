import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'login_page.dart'; // Untuk logout

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Akun Saya',
            style: TextStyle(
                color: AppColors.primaryDark, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Bagian Profil
          const Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    'PA',
                    style: TextStyle(fontSize: 40, color: Colors.white),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Pengguna Aplikasi',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Mobile Developer',
                  style: TextStyle(fontSize: 16, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          const Divider(),
          const SizedBox(height: 10),

          // Menu Akun
          _buildAccountMenu(
            context,
            icon: Icons.person_outline,
            title: 'Edit Profil',
            onTap: () {},
          ),
          _buildAccountMenu(
            context,
            icon: Icons.lock_outline,
            title: 'Ubah Password',
            onTap: () {},
          ),
          _buildAccountMenu(
            context,
            icon: Icons.notifications_outlined,
            title: 'Notifikasi',
            onTap: () {},
          ),
          _buildAccountMenu(
            context,
            icon: Icons.help_outline,
            title: 'Pusat Bantuan',
            onTap: () {},
          ),
          const Divider(),
          _buildAccountMenu(
            context,
            icon: Icons.logout,
            title: 'Logout',
            isLogout: true,
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const HalamanLogin()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  // Widget helper untuk membuat baris menu
  Widget _buildAccountMenu(BuildContext context,
      {required IconData icon,
      required String title,
      required VoidCallback onTap,
      bool isLogout = false}) {
    return ListTile(
      leading: Icon(icon, color: isLogout ? Colors.red : AppColors.primary),
      title: Text(
        title,
        style: TextStyle(
            color: isLogout ? Colors.red : Colors.black,
            fontWeight: FontWeight.w500),
      ),
      trailing:
          !isLogout ? const Icon(Icons.arrow_forward_ios, size: 16) : null,
      onTap: onTap,
    );
  }
}
