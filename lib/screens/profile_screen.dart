import 'package:flutter/material.dart';
import '../core/app.dart';
import '../services/auth_gateway.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'login_screen.dart';
import 'documents_screen.dart';
import 'manasik_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ListView(padding: const EdgeInsets.fromLTRB(22, 24, 22, 30), children: [
      const PageIntro(kicker: 'Akun pribadi', title: 'Profil saya', subtitle: 'Kelola informasi dan preferensi pengalaman SHAFARAH.'),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xFF173F35), Color(0xFF39705B)])),
        child: Row(children: [
          Container(width: 58, height: 58, decoration: BoxDecoration(color: C.sand, borderRadius: BorderRadius.circular(19)), child: const Icon(Icons.person_rounded, color: C.green, size: 34)),
          const SizedBox(width: 14),
          Expanded(child: FutureBuilder<dynamic>(
            future: AuthGateway.instance.api.get('/api/auth/me'),
            builder: (context, snapshot) {
              final data = snapshot.data is Map ? snapshot.data['user'] : null;
              final name = data is Map ? '${data['name'] ?? 'Pengguna'}' : 'Memuat profil...';
              final email = data is Map ? '${data['email'] ?? ''}' : '';
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                const SizedBox(height: 3),
                Text(email, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                const SizedBox(height: 7),
                const StatusBadge('AKUN TERHUBUNG', good: true),
              ]);
            },
          )),
          IconButton(onPressed: () => _message(context, 'Edit profil'), icon: const Icon(Icons.edit_outlined, color: Colors.white)),
        ]),
      ),
      const SizedBox(height: 22),
      const Heading('Preferensi aplikasi'),
      AppCard(SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: dark,
        onChanged: (v) => ShafarahApp.of(context).setDark(v),
        secondary: const Icon(Icons.dark_mode_outlined, color: C.sage),
        title: const Text('Mode gelap', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        subtitle: const Text('Sesuaikan tampilan dengan kenyamananmu', style: TextStyle(fontSize: 10)),
      )),
      const SizedBox(height: 20),
      const Heading('Perjalanan & keamanan'),
      AppCard(Column(children: [
        _ProfileMenu(icon: Icons.folder_copy_outlined, title: 'Dokumen perjalanan', subtitle: 'Paspor dan berkas penting', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentsScreen()))),
        const Divider(height: 20),
        _ProfileMenu(icon: Icons.menu_book_outlined, title: 'Panduan manasik', subtitle: 'Pelajari tahapan ibadah Umrah', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManasikScreen()))),
        const Divider(height: 20),
        _ProfileMenu(icon: Icons.emergency_outlined, title: 'Kontak darurat', subtitle: 'Atur kontak yang dapat dihubungi', onTap: () => _message(context, 'Kontak darurat')),
        const Divider(height: 20),
        _ProfileMenu(icon: Icons.privacy_tip_outlined, title: 'Privasi & izin', subtitle: 'Kontrol berbagi informasi', onTap: () => _message(context, 'Pengaturan privasi')),
      ])),
      const SizedBox(height: 20),
      const Heading('Bantuan'),
      AppCard(Column(children: [
        _ProfileMenu(icon: Icons.help_outline_rounded, title: 'Pusat bantuan', subtitle: 'Pertanyaan umum seputar aplikasi', onTap: () => _message(context, 'Pusat bantuan')),
        const Divider(height: 20),
        _ProfileMenu(icon: Icons.info_outline_rounded, title: 'Tentang SHAFARAH', subtitle: 'Versi demo frontend 1.0', onTap: () => showAboutDialog(context: context, applicationName: 'SHAFARAH', applicationVersion: '1.0.0', applicationLegalese: 'Your Umrah Journey Companion')),
      ])),
      const SizedBox(height: 22),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(foregroundColor: C.coral, side: const BorderSide(color: Color(0xFFE7CFC6)), minimumSize: const Size.fromHeight(48)),
        onPressed: () => showDialog<void>(context: context, builder: (d) => AlertDialog(
          title: const Text('Keluar dari akun?'),
          content: const Text('Kamu akan kembali ke halaman login demo.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d), child: const Text('Batal')),
            FilledButton(onPressed: () {
              Navigator.pop(d);
              AuthGateway.instance.tokenStore.clear().then((_) { if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false); });
            }, child: const Text('Keluar')),
          ],
        )),
        icon: const Icon(Icons.logout_rounded),
        label: const Text('Keluar dari akun'),
      ),
      const SizedBox(height: 14),
      const Center(child: Text('SHAFARAH · Temani setiap langkah ibadah', style: TextStyle(color: C.muted, fontSize: 9, letterSpacing: .5))),
    ]);
  }

  void _message(BuildContext context, String title) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$title masih menggunakan data demo.')));
}

class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [
      Container(width: 38, height: 38, decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: C.sage, size: 19)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: C.muted, fontSize: 10)),
      ])),
      const Icon(Icons.chevron_right_rounded, color: C.muted),
    ])),
  );
}
