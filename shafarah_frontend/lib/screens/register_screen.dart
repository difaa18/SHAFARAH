import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'auth_components.dart';
import 'main_shell.dart';
import '../services/auth_gateway.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterState();
}

class _RegisterState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptedTerms = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate() || _isLoading) return;
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Silakan setujui ketentuan penggunaan terlebih dahulu.')));
      return;
    }
    setState(() => _isLoading = true);
    try {
      await AuthGateway.instance.repository.register(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _phoneController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.check_circle_rounded, color: C.success, size: 42),
          title: const Text('Akun berhasil dibuat!'),
          content: const Text('Akun SHAFARAH berhasil didaftarkan ke server.'),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainShell()), (route) => false);
              },
              child: const Text('Mulai jelajahi'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthBackdrop(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthHeading(
            eyebrow: 'Mulai perjalananmu',
            title: 'Buat akun\nSHAFARAH.',
            subtitle: 'Satu akun untuk membantu mengatur persiapan, perjalanan, dan kebersamaan selama Umrah.',
          ),
          const SizedBox(height: 27),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthLabel('Nama lengkap'),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: authInput(hint: 'Masukkan nama lengkap', icon: Icons.person_outline_rounded),
                  validator: (value) => value == null || value.trim().length < 3 ? 'Nama minimal 3 karakter' : null,
                ),
                const SizedBox(height: 15),
                const AuthLabel('Alamat email'),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: authInput(hint: 'nama@email.com', icon: Icons.mail_outline_rounded),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Email wajib diisi';
                    if (!value.contains('@') || !value.contains('.')) return 'Format email belum valid';
                    return null;
                  },
                ),
                const SizedBox(height: 15),
                const AuthLabel('Nomor telepon'),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: authInput(hint: '08xxxxxxxxxx', icon: Icons.phone_outlined),
                  validator: (value) {
                    if (value == null || value.trim().length < 9) return 'Masukkan nomor telepon yang valid';
                    return null;
                  },
                ),
                const SizedBox(height: 15),
                const AuthLabel('Password'),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: authInput(
                    hint: 'Minimal 8 karakter',
                    icon: Icons.lock_outline_rounded,
                    suffix: IconButton(
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 19),
                    ),
                  ),
                  validator: (value) => value == null || value.length < 8 ? 'Password minimal 8 karakter' : null,
                ),
                const SizedBox(height: 15),
                const AuthLabel('Konfirmasi password'),
                TextFormField(
                  controller: _confirmController,
                  obscureText: _obscureConfirm,
                  decoration: authInput(
                    hint: 'Ulangi password',
                    icon: Icons.verified_user_outlined,
                    suffix: IconButton(
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                      icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 19),
                    ),
                  ),
                  validator: (value) => value != _passwordController.text ? 'Konfirmasi password tidak sama' : null,
                ),
                const SizedBox(height: 13),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _acceptedTerms,
                  activeColor: C.green,
                  dense: true,
                  onChanged: (value) => setState(() => _acceptedTerms = value ?? false),
                  title: const Text('Saya setuju dengan ketentuan penggunaan SHAFARAH.', style: TextStyle(fontSize: 11, height: 1.4)),
                ),
                const SizedBox(height: 12),
                AuthPrimaryButton(label: _isLoading ? 'Mendaftarkan...' : 'Buat akun', icon: Icons.person_add_alt_1_rounded, onPressed: _isLoading ? null : _register),
              ],
            ),
          ),
          const SizedBox(height: 17),
          AuthFooter(
            prefix: 'Sudah punya akun?',
            action: 'Masuk di sini',
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Registrasi terhubung ke server SHAFARAH',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: C.muted),
            ),
          ),
        ],
      ),
    );
  }
}
