import 'package:flutter/material.dart';
import '../core/theme.dart';

class AuthBackdrop extends StatelessWidget {
  const AuthBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      body: Row(
        children: [
          if (isWide) const Expanded(flex: 5, child: _BrandPanel()),
          Expanded(
            flex: isWide ? 4 : 1,
            child: Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 42 : 25,
                        vertical: 28,
                      ),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF102F29), Color(0xFF1D5144), Color(0xFF326B58)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -90, right: -75, child: _Orb(size: 310, opacity: .08)),
          Positioned(bottom: -125, left: -80, child: _Orb(size: 360, opacity: .07)),
          Positioned(top: 110, left: 80, child: _Orb(size: 90, opacity: .06)),
          Padding(
            padding: const EdgeInsets.fromLTRB(58, 54, 58, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 46,
                      width: 46,
                      decoration: BoxDecoration(
                        color: C.sand.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: C.sand.withValues(alpha: .35)),
                      ),
                      child: const Icon(Icons.mosque_rounded, color: C.sand, size: 27),
                    ),
                    const SizedBox(width: 13),
                    const Text(
                      'SHAFARAH',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                const Text(
                  'Perjalanan suci,\nlebih tenang dan\nterencana.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    height: 1.16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.8,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Teman perjalanan Umrah yang membantu setiap langkah terasa lebih terarah — dari persiapan hingga kembali ke rumah.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .78),
                    fontSize: 15,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 38),
                const _FeatureLine(icon: Icons.route_rounded, text: 'Rencana perjalanan dalam satu tempat'),
                const SizedBox(height: 16),
                const _FeatureLine(icon: Icons.groups_2_rounded, text: 'Tetap terhubung dengan keluarga'),
                const SizedBox(height: 16),
                const _FeatureLine(icon: Icons.checklist_rounded, text: 'Persiapan Umrah lebih tertata'),
                const Spacer(),
                Text(
                  'TEMANI SETIAP LANGKAH IBADAH ANDA',
                  style: TextStyle(
                    color: C.sand.withValues(alpha: .9),
                    fontSize: 10,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.opacity});
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: opacity), width: 1.2),
        ),
      );
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: C.sand, size: 20),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.white.withValues(alpha: .9), fontSize: 13),
            ),
          ),
        ],
      );
}

class AuthHeading extends StatelessWidget {
  const AuthHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!wide) ...[
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [C.green, C.sage]),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(Icons.mosque_rounded, color: C.sand, size: 29),
          ),
          const SizedBox(height: 30),
        ],
        Text(
          eyebrow.toUpperCase(),
          style: const TextStyle(
            color: C.sage,
            fontSize: 10,
            letterSpacing: 2,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 29,
                height: 1.18,
                letterSpacing: -.6,
              ),
        ),
        const SizedBox(height: 10),
        Text(
          subtitle,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 13,
            height: 1.55,
          ),
        ),
      ],
    );
  }
}

class AuthLabel extends StatelessWidget {
  const AuthLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      );
}

InputDecoration authInput({
  required String hint,
  required IconData icon,
  Widget? suffix,
}) {
  return InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, size: 19),
    suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
    filled: true,
    fillColor: Colors.white.withValues(alpha: .72),
    hintStyle: const TextStyle(fontSize: 13, color: C.muted),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE1E7E1)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: C.sage, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
    ),
  );
}

class AuthFooter extends StatelessWidget {
  const AuthFooter({super.key, required this.prefix, required this.action, required this.onTap});
  final String prefix;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(prefix, style: const TextStyle(fontSize: 12, color: C.muted)),
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: C.sage,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
            child: Text(action),
          ),
        ],
      );
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({super.key, required this.label, required this.icon, required this.onPressed});
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 53,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
          label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: .2)),
          style: FilledButton.styleFrom(
            backgroundColor: C.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
        ),
      );
}
