import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'dashboard_screen.dart';
import 'explore_screen.dart';
import 'family_screen.dart';
import 'budget_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainState();
}

class _MainState extends State<MainShell> {
  int index = 0;
  final pages = const [DashboardScreen(), ExploreScreen(), FamilyScreen(), BudgetScreen(), ProfileScreen()];
  final labels = const ['Beranda', 'Jelajah', 'Keluarga', 'Anggaran', 'Profil'];
  final icons = const [Icons.home_rounded, Icons.explore_rounded, Icons.groups_rounded, Icons.account_balance_wallet_rounded, Icons.person_rounded];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;
    return Scaffold(
      body: SafeArea(
        child: Row(children: [
          if (wide)
            Container(
              width: 220,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: Border(right: BorderSide(color: Theme.of(context).dividerColor.withValues(alpha: .5))),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 16, 28),
                  child: Row(children: [
                    Container(width: 40, height: 40, decoration: BoxDecoration(color: C.green, borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.mosque_rounded, color: C.sand)),
                    const SizedBox(width: 10),
                    const Text('SHAFARAH', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.6, color: C.green)),
                  ]),
                ),
                for (var i = 0; i < labels.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                    child: ListTile(
                      selected: index == i,
                      selectedTileColor: C.soft,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                      leading: Icon(icons[i], color: index == i ? C.green : C.muted),
                      title: Text(labels[i], style: TextStyle(fontSize: 13, fontWeight: index == i ? FontWeight.w800 : FontWeight.w500)),
                      onTap: () => setState(() => index = i),
                    ),
                  ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(16)),
                    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.auto_awesome_rounded, color: C.sage),
                      SizedBox(height: 8),
                      Text('Perjalanan lebih tenang', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                      SizedBox(height: 4),
                      Text('Semua persiapan dalam satu teman perjalanan.', style: TextStyle(fontSize: 10, color: C.muted, height: 1.4)),
                    ]),
                  ),
                ),
              ]),
            ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: IndexedStack(index: index, children: pages),
              ),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (v) => setState(() => index = v),
              destinations: List.generate(5, (i) => NavigationDestination(icon: Icon(icons[i]), label: labels[i])),
            ),
    );
  }
}
