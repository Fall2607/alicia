import 'dart:async'; // Diperlukan untuk Timer
import 'package:alicia/camera_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart'; // Import package lokasi
import 'app_colors.dart';
import 'login_page.dart'; // Import untuk logout

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Timer? _timer;
  String _currentTime = '';
  String _currentDate = '';

  @override
  void initState() {
    super.initState();
    _updateTime(); // Panggil sekali saat inisialisasi
    // Atur timer untuk memperbarui waktu setiap detik
    _timer =
        Timer.periodic(const Duration(seconds: 1), (timer) => _updateTime());
  }

  @override
  void dispose() {
    _timer?.cancel(); // Batalkan timer untuk mencegah memory leak
    super.dispose();
  }

  void _updateTime() {
    final now = DateTime.now();
    // Daftar nama hari dan bulan dalam Bahasa Indonesia
    const indonesianDays = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu'
    ];
    const indonesianMonths = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];

    final dayName = indonesianDays[now.weekday - 1];
    final monthName = indonesianMonths[now.month - 1];

    // Format tanggal: "Selasa, 13 September 2025"
    _currentDate = '$dayName, ${now.day} $monthName ${now.year}';

    // Format waktu dengan leading zero: "21:54:00"
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    final second = now.second.toString().padLeft(2, '0');

    if (mounted) {
      setState(() {
        _currentTime = '$hour:$minute:$second';
      });
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  final String _userName = "Pengguna Aplikasi";

  // Fungsi baru untuk menangani alur absensi dengan validasi lokasi
  Future<void> _startAttendanceFlow(String attendanceType) async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Fitur absensi kamera tidak tersedia di browser.')),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Dialog(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Text("Memverifikasi lokasi..."),
          ]),
        ),
      ),
    );

    try {
      // --- VALIDASI LOKASI ---
      const double targetLatitude = -6.9220148;
      const double targetLongitude = 107.5533535;
      const double maxDistanceInMeters = 100.0; // Radius 100 meter

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Izin lokasi ditolak.');
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception(
            'Izin lokasi ditolak permanen. Aktifkan di pengaturan.');
      }

      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      double distance = Geolocator.distanceBetween(targetLatitude,
          targetLongitude, position.latitude, position.longitude);

      Navigator.pop(context); // Tutup dialog loading

      if (distance <= maxDistanceInMeters) {
        // LOKASI VALID
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Lokasi terverifikasi (jarak: ${distance.toStringAsFixed(0)} meter).'),
            backgroundColor: AppColors.primary, // Pop up warna primary
          ),
        );

        // Tunggu sejenak agar pengguna bisa membaca notifikasi
        await Future.delayed(const Duration(milliseconds: 1500));

        String locationString =
            "Lat: ${position.latitude.toStringAsFixed(4)}, Lon: ${position.longitude.toStringAsFixed(4)}";
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => CameraPage(
              attendanceType: attendanceType,
              userLocation: locationString,
            ),
          ),
        );
      } else {
        // LOKASI TIDAK VALID
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Absensi Gagal! Anda berada ${distance.toStringAsFixed(0)} meter dari lokasi kantor.'),
            backgroundColor: Colors.red, // Pop up warna merah
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mendapatkan lokasi: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 18),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _userName,
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 4,
                    shadowColor: AppColors.primary.withOpacity(0.2),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Absensi Hari Ini',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _currentDate,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 14),
                          ),
                          Text(
                            _currentTime,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.primaryDark,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      _startAttendanceFlow('Masuk'),
                                  icon: const Icon(Icons.login,
                                      color: AppColors.white),
                                  label: const Text('Masuk',
                                      style: TextStyle(color: AppColors.white)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.secondary,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      _startAttendanceFlow('Keluar'),
                                  icon: const Icon(Icons.logout,
                                      color: AppColors.white),
                                  label: const Text('Keluar',
                                      style: TextStyle(color: AppColors.white)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryDark,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(top: 24),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Menu Lainnya',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _MenuCard(
                              icon: Icons.history,
                              label: 'Riwayat',
                              onTap: () {}),
                          _MenuCard(
                              icon: Icons.calendar_today,
                              label: 'Cuti',
                              onTap: () {}),
                          _MenuCard(
                              icon: Icons.access_time_filled,
                              label: 'Lembur',
                              onTap: () {}),
                          _MenuCard(
                            icon: Icons.logout_outlined,
                            label: 'Logout',
                            onTap: () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const HalamanLogin()),
                                (route) => false,
                              );
                            },
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuCard(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 30, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark),
            ),
          ],
        ),
      ),
    );
  }
}
