import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'jadwal_screen.dart';
import 'master_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Jadwal Produksi',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Jadwal Produksi'),
            Tab(text: 'Data Master'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: const [
          JadwalScreen(),
          MasterScreen(),
        ],
      ),
    );
  }
}
