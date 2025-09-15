import 'package:flutter/material.dart';
import 'package:alicia/account_page.dart';
import 'package:alicia/dashboard_page.dart';
import 'package:alicia/employee_page.dart';
import 'package:alicia/inbox_page.dart';
import 'package:alicia/request_page.dart';
import 'app_colors.dart';

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _selectedIndex = 0;

  // Daftar semua halaman yang akan ditampilkan
  static const List<Widget> _pages = <Widget>[
    DashboardPage(), // Halaman Home
    EmployeePage(),
    RequestPage(),
    InboxPage(),
    AccountPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_filled),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Employee',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: 'Request',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inbox),
            label: 'Inbox',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        onTap: _onItemTapped,
        showUnselectedLabels: true, // Selalu tampilkan label
        type: BottomNavigationBarType.fixed, // Tipe agar semua item terlihat
      ),
    );
  }
}
