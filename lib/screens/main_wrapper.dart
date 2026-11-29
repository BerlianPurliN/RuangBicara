import 'package:flutter/material.dart';
import 'package:ruangbicara/pages/chat/chat.dart';
import 'package:ruangbicara/pages/dashboard/customer.dart';
import 'package:ruangbicara/pages/jurnal/jurnal.dart';
import 'package:ruangbicara/pages/profile/profile.dart';
import '../widgets/bottom_navbar.dart';

class MainWrapper extends StatefulWidget {
  final int initialIndex;

  const MainWrapper({super.key, this.initialIndex = 0});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  late int _currentIndex;

  // Nanti ganti _PlaceholderPage dengan halaman aslinya satu per satu
  final List<Widget> _pages = const [
    CustomerDashboard(),
    ChatPage(),
    JurnalPage(),
    ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabTapped(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      extendBody:
          true, // Membuat konten tetap mengalir di belakang navbar floating
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: RuangBicaraBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}
