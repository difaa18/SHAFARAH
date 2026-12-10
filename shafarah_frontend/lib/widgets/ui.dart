import 'package:flutter/material.dart';
import '../core/theme.dart';

class AppCard extends StatelessWidget {
  const AppCard(this.child, {super.key, this.padding = 16, this.onTap});
  final Widget child;
  final double padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(padding: EdgeInsets.all(padding), child: child),
        ),
      );
}

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(child: Text(text, style: Theme.of(context).textTheme.titleLarge)),
            if (action != null)
              TextButton(onPressed: onAction, child: Text(action!)),
          ],
        ),
      );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.text, {super.key, this.good = false, this.warning = false});
  final String text;
  final bool good;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final color = good ? C.success : warning ? C.warning : C.green;
    final bg = good ? C.soft : warning ? const Color(0xFFF5EBDD) : const Color(0xFFE8EEE9);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(30)),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800)),
    );
  }
}

class PageIntro extends StatelessWidget {
  const PageIntro({super.key, required this.kicker, required this.title, required this.subtitle, this.trailing});
  final String kicker, title, subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(kicker.toUpperCase(), style: const TextStyle(color: C.sage, fontSize: 9, letterSpacing: 1.8, fontWeight: FontWeight.w900)),
                const SizedBox(height: 7),
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(subtitle, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, height: 1.5)),
              ]),
            ),
            if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          ],
        ),
      );
}

class FeatureTile extends StatelessWidget {
  const FeatureTile({super.key, required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});
  final IconData icon;
  final String title, subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(13)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 10, color: C.muted, height: 1.4)),
          const SizedBox(height: 7),
          const Icon(Icons.arrow_forward_rounded, size: 15, color: C.sage),
        ]),
        onTap: onTap,
        padding: 14,
      );
}

class EmptyHint extends StatelessWidget {
  const EmptyHint({super.key, required this.icon, required this.title, required this.description});
  final IconData icon;
  final String title, description;

  @override
  Widget build(BuildContext context) => AppCard(
        Column(children: [
          Icon(icon, size: 34, color: C.sage),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(description, textAlign: TextAlign.center, style: const TextStyle(color: C.muted, fontSize: 11, height: 1.5)),
        ]),
        padding: 22,
      );
}
