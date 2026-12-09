import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/cyber_colors.dart';
import '../../../core/utils/idr_formatter.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../canteen/state/canteen_store.dart';

class AdminOverviewScreen extends ConsumerWidget {
  const AdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(canteenStoreProvider);
    final pendingApps = state.vendorApplications
        .where((a) => a.status == 'pending')
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('ADMIN KAMPUS // OVERVIEW')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: ListTile(
              title: const Text('Total Volume Transaksi (Demo)'),
              subtitle: Text(
                '${state.canteens.length} Kantin • $pendingApps Pengajuan Vendor Menunggu',
              ),
              trailing: Text(
                IdrFormatter.format(state.grossRevenueIdr),
                style: const TextStyle(
                  color: CyberColors.electricCyan,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => ref.read(sessionProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
            label: const Text('KELUAR DARI SESI ADMIN'),
          ),
        ],
      ),
    );
  }
}

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MANAJEMEN PENGGUNA & ROLE')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: const [
          Card(
            child: ListTile(
              title: Text('Raka Pratama'),
              subtitle: Text('mahasiswa@kampus.ac.id • Role: customer'),
              trailing: Chip(label: Text('AKTIF')),
            ),
          ),
          Card(
            child: ListTile(
              title: Text('Bima Santoso'),
              subtitle: Text('vendor@kampus.ac.id • Role: vendor'),
              trailing: Chip(label: Text('TERVERIFIKASI')),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminVendorsScreen extends ConsumerWidget {
  const AdminVendorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(canteenStoreProvider);
    final notifier = ref.read(canteenStoreProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('PERSETUJUAN VENDOR')),
      body: ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: state.vendorApplications.length,
        itemBuilder: (_, i) {
          final app = state.vendorApplications[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text('${app.canteenName} (${app.vendorName})'),
              subtitle: Text('${app.campusName} • Status: ${app.status}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () =>
                        notifier.setVendorApplicationStatus(app.id, 'approved'),
                    icon: const Icon(
                      Icons.check_circle,
                      color: CyberColors.electricCyan,
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        notifier.setVendorApplicationStatus(app.id, 'rejected'),
                    icon: const Icon(Icons.cancel, color: CyberColors.cyberRed),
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

class AdminCanteensScreen extends ConsumerStatefulWidget {
  const AdminCanteensScreen({super.key});

  @override
  ConsumerState<AdminCanteensScreen> createState() =>
      _AdminCanteensScreenState();
}

class _AdminCanteensScreenState extends ConsumerState<AdminCanteensScreen> {
  final _catCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();

  @override
  void dispose() {
    _catCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(canteenStoreProvider);
    final notifier = ref.read(canteenStoreProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('KANTIN, KATEGORI & VOUCHER')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ...state.canteens.map(
            (c) => Card(
              child: SwitchListTile(
                title: Text(c.name),
                subtitle: Text('${c.campusName} • ${c.location}'),
                value: c.isOpen,
                activeThumbColor: CyberColors.electricCyan,
                onChanged: (_) => notifier.toggleCanteenOpen(c.id),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _catCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tambah Kategori Baru',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () {
                  notifier.addCategory(_catCtrl.text);
                  _catCtrl.clear();
                },
                child: const Text('TAMBAH'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _codeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Kode Voucher Baru (Rp 4.000)',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  notifier.addVoucher(
                    code: _codeCtrl.text,
                    title: 'Potongan Rp 4.000 (min. Rp 15.000)',
                    isPercentage: false,
                    discountValue: 4000,
                    minPurchaseIdr: 15000,
                    maxDiscountIdr: 4000,
                  );
                  _codeCtrl.clear();
                },
                child: const Text('BUAT'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AdminTransactionsScreen extends ConsumerWidget {
  const AdminTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(canteenStoreProvider).orders;

    return Scaffold(
      appBar: AppBar(title: const Text('LOG TRANSAKSI KAMPUS')),
      body: ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: orders.length,
        itemBuilder: (_, i) {
          final o = orders[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text('${o.orderNumber} • ${o.canteenName}'),
              subtitle: Text(
                '${o.paymentMethodLabel} • ${o.paymentStatusLabel} • ${o.status.labelId}',
              ),
              trailing: Text(
                IdrFormatter.format(o.totalIdr),
                style: const TextStyle(color: CyberColors.neonOrange),
              ),
            ),
          );
        },
      ),
    );
  }
}

class AdminReportsScreen extends ConsumerWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(canteenStoreProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('LAPORAN ANALITIK KAMPUS')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: ListTile(
              title: const Text('Total Pesanan Tercatat'),
              subtitle: Text('${state.vouchers.length} voucher promo aktif'),
              trailing: Text(
                '${state.orders.length}',
                style: const TextStyle(
                  color: CyberColors.electricCyan,
                  fontSize: 18,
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
