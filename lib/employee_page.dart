import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Import package http
import 'dart:convert'; // Import untuk json decoding
import 'app_colors.dart';

// Model untuk menampung data karyawan dari API
class Karyawan {
  final String nip;
  final String namaLengkap;
  final String posisi; // Gabungan dari level dan departemen

  Karyawan(
      {required this.nip, required this.namaLengkap, required this.posisi});

  // Factory constructor untuk membuat instance Karyawan dari JSON
  factory Karyawan.fromJson(Map<String, dynamic> json) {
    String posisi = json['profesi'] ??
        '${json['nama_level'] ?? ''} - ${json['nama_departemen'] ?? ''}';
    return Karyawan(
      nip: json['nip'] ?? '',
      namaLengkap: json['nama_lengkap'] ?? 'Nama Tidak Diketahui',
      posisi: posisi,
    );
  }
}

class EmployeePage extends StatefulWidget {
  const EmployeePage({super.key});

  @override
  State<EmployeePage> createState() => _EmployeePageState();
}

class _EmployeePageState extends State<EmployeePage> {
  final TextEditingController _searchController = TextEditingController();
  List<Karyawan> _allKaryawan = [];
  List<Karyawan> _filteredKaryawan = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchKaryawan();
    _searchController.addListener(_filterKaryawan);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Fungsi untuk mengambil data dari API dan memperbarui state
  Future<void> _fetchKaryawan() async {
    try {
      final response =
          await http.get(Uri.parse('http://192.168.2.101:3000/api/karyawan'));
      if (response.statusCode == 200) {
        List<dynamic> karyawanJson = json.decode(response.body);
        final karyawanList =
            karyawanJson.map((json) => Karyawan.fromJson(json)).toList();
        setState(() {
          _allKaryawan = karyawanList;
          _filteredKaryawan = karyawanList;
          _isLoading = false;
        });
      } else {
        throw Exception(
            'Gagal memuat data: Status code ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  // Fungsi untuk memfilter daftar karyawan berdasarkan input pencarian
  void _filterKaryawan() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredKaryawan = _allKaryawan.where((karyawan) {
        return karyawan.namaLengkap.toLowerCase().contains(query);
      }).toList();
    });
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '??';
    List<String> names = name.split(' ');
    String initials = '';
    if (names.isNotEmpty) {
      initials += names[0][0];
    }
    if (names.length > 1) {
      initials += names[1][0];
    }
    return initials.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Daftar Karyawan',
            style: TextStyle(
                color: AppColors.primaryDark, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Bilah Pencarian
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan nama...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          // Daftar Karyawan
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  // Widget helper untuk membangun body berdasarkan state
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error.isNotEmpty) {
      return Center(child: Text('Error: $_error'));
    }
    if (_filteredKaryawan.isEmpty) {
      return const Center(child: Text('Karyawan tidak ditemukan.'));
    }

    return ListView.builder(
      itemCount: _filteredKaryawan.length,
      itemBuilder: (context, index) {
        final employee = _filteredKaryawan[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          elevation: 2,
          shadowColor: AppColors.primary.withOpacity(0.1),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withOpacity(0.8),
              child: Text(_getInitials(employee.namaLengkap),
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            title: Text(employee.namaLengkap,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(employee.posisi),
            trailing: const Icon(Icons.arrow_forward_ios,
                size: 16, color: AppColors.textMuted),
            onTap: () {
              // Aksi ketika item di-tap
            },
          ),
        );
      },
    );
  }
}
