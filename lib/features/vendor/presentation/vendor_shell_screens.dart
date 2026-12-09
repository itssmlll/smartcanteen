import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/cyber_colors.dart';
import '../../../core/utils/idr_formatter.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../canteen/models/canteen_models.dart';
import '../../canteen/state/canteen_store.dart';

class VendorDashboardScreen extends ConsumerWidget {
  const VendorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(canteenStoreProvider);
    final activeOrders = state.orders.where((o) => o.status.isActive).length;
    final lowStockCount = state.products
        .where((p) => p.stockQuantity <= 5)
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('VENDOR TERMINAL // DASHBOARD')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _KpiGrid(
            cards: [
              (
                'Pendapatan Kotor',
                IdrFormatter.format(state.grossRevenueIdr),
                CyberColors.neonOrange,
              ),
              ('Pesanan Aktif', '$activeOrders', CyberColors.electricCyan),
              ('Total Menu', '${state.products.length}', CyberColors.cyberRed),
              ('Stok Menipis', '$lowStockCount', CyberColors.cyberPurple),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'ANTRIAN TERBARU',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          ...state.orders
              .take(3)
              .map(
                (ord) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text('${ord.orderNumber} • ${ord.pickupCode}'),
                    subtitle: Text(
                      '${ord.canteenName} • ${ord.status.labelId}',
                    ),
                    trailing: Text(
                      IdrFormatter.format(ord.totalIdr),
                      style: const TextStyle(color: CyberColors.neonOrange),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class VendorOrdersScreen extends ConsumerWidget {
  const VendorOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(canteenStoreProvider);
    final notifier = ref.read(canteenStoreProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('ANTRIAN PESANAN KANTIN')),
      body: ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: state.orders.length,
        itemBuilder: (context, idx) {
          final ord = state.orders[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${ord.orderNumber} (${ord.pickupCode})',
                        style: const TextStyle(
                          color: CyberColors.electricCyan,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Chip(label: Text(ord.status.labelId)),
                    ],
                  ),
                  Text('Jadwal Ambil: ${ord.pickupSlotLabel}'),
                  if (ord.orderNotes.isNotEmpty)
                    Text(
                      'Catatan: ${ord.orderNotes}',
                      style: const TextStyle(color: CyberColors.neonOrange),
                    ),
                  const SizedBox(height: 6),
                  ...ord.items.map(
                    (i) => Text(
                      '${i.quantity}x ${i.productName} (${i.summaryText})',
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (ord.status.isActive)
                    FilledButton(
                      onPressed: () => notifier.advanceOrderStatus(ord.id),
                      child: const Text('PERBARUI KE TAHAP BERIKUTNYA'),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class VendorMenuScreen extends ConsumerWidget {
  const VendorMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(canteenStoreProvider);
    final notifier = ref.read(canteenStoreProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KATALOG & STOK MENU'),
        actions: [
          IconButton(
            onPressed: () => _openMenuEditor(context, ref, state),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: state.products.length,
        itemBuilder: (context, idx) {
          final p = state.products[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(p.name),
              subtitle: Text(
                '${p.category} • ${IdrFormatter.format(p.priceIdr)} • Stok: ${p.stockQuantity}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () =>
                        notifier.toggleProductStock(p.id, delta: 5),
                    icon: const Icon(Icons.exposure_plus_1),
                  ),
                  Switch(
                    value: p.isAvailable && p.stockQuantity > 0,
                    activeThumbColor: CyberColors.electricCyan,
                    onChanged: (_) => notifier.toggleProductStock(p.id),
                  ),
                ],
              ),
              onTap: () => _openMenuEditor(context, ref, state, existing: p),
            ),
          );
        },
      ),
    );
  }

  void _openMenuEditor(
    BuildContext context,
    WidgetRef ref,
    CanteenState state, {
    MenuProduct? existing,
  }) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final priceCtrl = TextEditingController(
      text: existing != null ? '${existing.priceIdr}' : '25000',
    );
    final stockCtrl = TextEditingController(
      text: existing != null ? '${existing.stockQuantity}' : '15',
    );
    final prepCtrl = TextEditingController(
      text: existing != null ? '${existing.prepMinutes}' : '10',
    );
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    String selectedCat =
        existing?.category ??
        (state.categories.length > 1 ? state.categories[1] : 'Burger');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CyberColors.secondaryBlack,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? 'TAMBAH MENU BARU' : 'UBAH MENU',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Menu'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedCat,
                  dropdownColor: CyberColors.secondaryBlack,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: state.categories
                      .where((c) => c != 'Semua')
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModal(() => selectedCat = v);
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Harga (IDR)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Stok'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: prepCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Estimasi Masak (menit)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final canteen = state.canteens.first;
                      ref
                          .read(canteenStoreProvider.notifier)
                          .upsertVendorMenu(
                            existingId: existing?.id,
                            canteenId: existing?.canteenId ?? canteen.id,
                            canteenName: existing?.canteenName ?? canteen.name,
                            name: nameCtrl.text,
                            category: selectedCat,
                            priceIdr: int.tryParse(priceCtrl.text) ?? 25000,
                            stockQuantity: int.tryParse(stockCtrl.text) ?? 10,
                            prepMinutes: int.tryParse(prepCtrl.text) ?? 10,
                            description: descCtrl.text,
                          );
                      Navigator.pop(ctx);
                    },
                    child: const Text('SIMPAN MENU'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class VendorReportsScreen extends ConsumerWidget {
  const VendorReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(canteenStoreProvider);
    final completed = state.orders
        .where((o) => o.status == CanteenOrderStatus.completed)
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('LAPORAN PENJUALAN HARIAN')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: ListTile(
              title: const Text('Omzet Tercatat (Demo)'),
              subtitle: Text('$completed pesanan selesai'),
              trailing: Text(
                IdrFormatter.format(state.grossRevenueIdr),
                style: const TextStyle(
                  color: CyberColors.neonOrange,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class VendorProfileScreen extends ConsumerWidget {
  const VendorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(canteenStoreProvider);
    final canteen = state.canteens.first;

    return Scaffold(
      appBar: AppBar(title: const Text('PROFIL KANTIN VENDOR')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: SwitchListTile(
              title: Text(canteen.name),
              subtitle: Text('${canteen.location} • ${canteen.hours}'),
              value: canteen.isOpen,
              activeThumbColor: CyberColors.electricCyan,
              onChanged: (_) => ref
                  .read(canteenStoreProvider.notifier)
                  .toggleCanteenOpen(canteen.id),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => ref.read(sessionProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
            label: const Text('KELUAR DARI SESI VENDOR'),
          ),
        ],
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.cards});
  final List<(String, String, Color)> cards;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.55,
      ),
      itemBuilder: (_, i) {
        final (label, val, col) = cards[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  val,
                  style: TextStyle(
                    color: col,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
