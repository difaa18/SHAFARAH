import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_gateway.dart';
import '../widgets/ui.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});
  @override
  State<BudgetScreen> createState() => _BudgetState();
}

class _BudgetState extends State<BudgetScreen> {
  final List<_CostRow> costs = [];
  int budget = 0;
  bool loading = true;
  String? error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { loading = true; error = null; });
    try {
      final results = await Future.wait([
        AuthGateway.instance.api.get('/api/expenses'),
        AuthGateway.instance.api.get('/api/budget'),
      ]);
      final result = results[0];
      final budgetResult = results[1];
      final rows = result is List ? result : (result is Map ? result['data'] as List? ?? [] : []);
      final budgetData = budgetResult is Map ? budgetResult['budget'] : null;
      final loadedBudget = budgetData is Map ? (budgetData['total_amount'] as num?)?.toInt() ?? int.tryParse('${budgetData['total_amount']}') ?? 0 : 0;
      if (!mounted) return;
      setState(() {
        costs
          ..clear()
          ..addAll(rows.map((e) {
            final m = Map<String, dynamic>.from(e as Map);
            final date = DateTime.tryParse('${m['date'] ?? ''}');
            return _CostRow('${m['id']}', '${m['title'] ?? ''}', '${m['category'] ?? 'Lainnya'}', (m['amount'] as num?)?.toInt() ?? int.tryParse('${m['amount']}') ?? 0, date == null ? '-' : '${date.day}/${date.month}/${date.year}');
          }));
        budget = loadedBudget;
        loading = false;
      });
    } catch (e) { if (mounted) setState(() { error = e.toString(); loading = false; }); }
  }

  String money(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      b.write(s[i]);
      final remaining = s.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) b.write('.');
    }
    return 'Rp $b';
  }

  int get spent => costs.fold(0, (sum, item) => sum + item.amount);
  int _categoryTotal(String category) => costs.where((e) => e.category.toLowerCase() == category.toLowerCase()).fold(0, (sum, e) => sum + e.amount);

  @override
  Widget build(BuildContext context) {
    final progress = budget == 0 ? 0.0 : (spent / budget).clamp(0.0, 1.0).toDouble();
    return ListView(padding: const EdgeInsets.fromLTRB(22, 24, 22, 30), children: [
      PageIntro(kicker: 'Kontrol keuangan', title: 'Anggaran Umrah', subtitle: 'Catat pengeluaran dan pantau rencana biaya perjalanan.', trailing: IconButton.filledTonal(onPressed: _editBudget, icon: const Icon(Icons.tune_rounded))),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(23), gradient: const LinearGradient(colors: [Color(0xFF143A31), Color(0xFF326A55)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('TOTAL ANGGARAN', style: TextStyle(color: Colors.white70, fontSize: 9, letterSpacing: 1.6, fontWeight: FontWeight.w800)),
          const SizedBox(height: 7),
          Text(budget > 0 ? money(budget) : 'Belum diatur', style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900)),
          const SizedBox(height: 20),
          Row(children: [
            const Text('Pengeluaran', style: TextStyle(color: Colors.white70, fontSize: 11)),
            const Spacer(),
            Text(budget > 0 ? '${(spent / budget * 100).round()}%' : '—', style: const TextStyle(color: C.sand, fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 9, backgroundColor: Colors.white24, color: C.sand)),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _MoneyMini(label: 'Terpakai', value: money(spent))),
            Expanded(child: _MoneyMini(label: 'Sisa anggaran', value: money(budget - spent))),
          ]),
        ]),
      ),
      const SizedBox(height: 22),
      const Heading('Ringkasan kategori'),
      Row(children: [
        Expanded(child: _CategoryCard(icon: Icons.flight_rounded, label: 'Transportasi', amount: money(_categoryTotal('transportasi')), color: C.blue)),
        const SizedBox(width: 9),
        Expanded(child: _CategoryCard(icon: Icons.hotel_rounded, label: 'Akomodasi', amount: money(_categoryTotal('akomodasi')), color: C.warning)),
        const SizedBox(width: 9),
        Expanded(child: _CategoryCard(icon: Icons.shopping_bag_rounded, label: 'Lainnya', amount: money(spent - _categoryTotal('transportasi') - _categoryTotal('akomodasi')), color: C.sage)),
      ]),
      const SizedBox(height: 22),
      Heading('Riwayat pengeluaran', action: 'Tambah', onAction: _addCost),
      if (loading) const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())),
      if (error != null) Text('Gagal memuat pengeluaran: $error', style: const TextStyle(color: C.coral, fontSize: 11)),
      if (!loading && costs.isEmpty)
        const EmptyHint(icon: Icons.receipt_long_rounded, title: 'Belum ada pengeluaran', description: 'Tambahkan transaksi pertamamu untuk mulai mencatat biaya.'),
      for (final item in costs.reversed) ...[
        AppCard(Row(children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.receipt_long_rounded, color: C.green)),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
            const SizedBox(height: 3),
            Text('${item.category} · ${item.date}', style: const TextStyle(color: C.muted, fontSize: 10)),
          ])),
          Text(money(item.amount), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
          IconButton(onPressed: () => _deleteCost(item.id), icon: const Icon(Icons.delete_outline, color: C.coral, size: 18)),
        ])),
        const SizedBox(height: 9),
      ],
      const SizedBox(height: 5),
      OutlinedButton.icon(onPressed: _addCost, icon: const Icon(Icons.add_rounded), label: const Text('Tambah pengeluaran')),
      const SizedBox(height: 10),
      const Text('Riwayat pengeluaran tersimpan di database. Total anggaran belum memiliki tabel penyimpanan pada skema database saat ini.', style: TextStyle(color: C.muted, fontSize: 10, height: 1.5)),
    ]);
  }

  Future<void> _saveCost(String title, String category, int amount) async {
    try {
      await AuthGateway.instance.api.post('/api/expenses', data: {
        'title': title, 'category': category.toLowerCase(), 'amount': amount,
        'date': DateTime.now().toIso8601String().substring(0, 10),
      });
      await _load();
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
  }

  Future<void> _deleteCost(String id) async {
    try { await AuthGateway.instance.api.delete('/api/expenses/$id'); await _load(); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
  }

  void _editBudget() {
    final controller = TextEditingController(text: budget.toString());
    showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Atur total anggaran'),
      content: TextField(controller: controller, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total anggaran', prefixText: 'Rp ')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(onPressed: () async {
          final value = int.tryParse(controller.text.replaceAll('.', '').replaceAll(',', ''));
          if (value == null || value < 0) return;
          Navigator.pop(ctx);
          try {
            await AuthGateway.instance.api.put('/api/budget', data: {'total_amount': value});
            if (mounted) setState(() => budget = value);
          } catch (e) {
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
          }
        }, child: const Text('Simpan')),
      ],
    ));
  }

  void _addCost() {
    final title = TextEditingController();
    final amount = TextEditingController();
    String category = 'Lainnya';
    showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setDialog) => AlertDialog(
      title: const Text('Pengeluaran baru'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: title, decoration: const InputDecoration(labelText: 'Nama pengeluaran')),
        const SizedBox(height: 12),
        TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nominal', prefixText: 'Rp ')),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(initialValue: category, decoration: const InputDecoration(labelText: 'Kategori'), items: const ['Transportasi', 'Akomodasi', 'Perlengkapan', 'Konsumsi', 'Lainnya'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setDialog(() => category = v ?? 'Lainnya')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(onPressed: () {
          final value = int.tryParse(amount.text.replaceAll('.', '').replaceAll(',', ''));
          if (title.text.trim().isNotEmpty && value != null && value > 0) {
            Navigator.pop(ctx);
            _saveCost(title.text.trim(), category, value);
          }
        }, child: const Text('Simpan')),
      ],
    )));
  }
}

class _CostRow { _CostRow(this.id, this.title, this.category, this.amount, this.date); final String id, title, category, date; final int amount; }

class _MoneyMini extends StatelessWidget {
  const _MoneyMini({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9)),
    const SizedBox(height: 4),
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
  ]);
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.icon, required this.label, required this.amount, required this.color});
  final IconData icon;
  final String label, amount;
  final Color color;
  @override
  Widget build(BuildContext context) => AppCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: color, size: 18),
    const SizedBox(height: 9),
    Text(label, style: const TextStyle(fontSize: 9, color: C.muted)),
    const SizedBox(height: 4),
    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(amount, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900))),
  ]), padding: 11);
}
