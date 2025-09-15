import 'package:flutter/material.dart';
import 'app_colors.dart';

class RequestPage extends StatelessWidget {
  const RequestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pengajuan',
            style: TextStyle(
                color: AppColors.primaryDark, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _RequestCard(
              icon: Icons.calendar_today,
              label: 'Ajukan Cuti',
              color: AppColors.secondary,
              onTap: () {},
            ),
            _RequestCard(
              icon: Icons.access_time_filled,
              label: 'Ajukan Lembur',
              color: AppColors.primaryDark,
              onTap: () {},
            ),
            _RequestCard(
              icon: Icons.receipt_long,
              label: 'Reimbursement',
              color: AppColors.accent,
              onTap: () {},
            ),
            _RequestCard(
              icon: Icons.edit_document,
              label: 'Izin & Sakit',
              color: AppColors.textMuted,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _RequestCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shadowColor: color.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 16),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
