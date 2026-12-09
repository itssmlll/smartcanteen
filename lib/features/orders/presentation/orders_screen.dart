import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/cyber_colors.dart';
import '../../../core/utils/idr_formatter.dart';
import '../../canteen/models/canteen_models.dart';
import '../../canteen/state/canteen_store.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(canteenStoreProvider);
    final activeOrders = state.orders.where((o) => o.status.isActive).toList();
    final historyOrders = state.orders
        .where((o) => !o.status.isActive)
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('PESANAN SAYA'),
          bottom: const TabBar(
            indicatorColor: CyberColors.cyberRed,
            tabs: [
              Tab(text: 'AKTIF'),
              Tab(text: 'RIWAYAT'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OrderList(
              orders: activeOrders,
              emptyText: 'Tidak ada pesanan aktif.',
            ),
            _OrderList(
              orders: historyOrders,
              emptyText: 'Belum ada riwayat pesanan selesai atau dibatalkan.',
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderList extends ConsumerWidget {
  const _OrderList({required this.orders, required this.emptyText});

  final List<CanteenOrder> orders;
  final String emptyText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (orders.isEmpty) {
      return Center(child: Text(emptyText));
    }

    final notifier = ref.read(canteenStoreProvider.notifier);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
      itemCount: orders.length,
      itemBuilder: (context, idx) {
        final ord = orders[idx];
        final progress = ord.status.stepIndex < 0
            ? 0.0
            : ((ord.status.stepIndex + 1) / 5.0).clamp(0.0, 1.0);

        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ord.orderNumber,
                      style: const TextStyle(
                        color: CyberColors.electricCyan,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: CyberColors.cyberRed.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        ord.status.labelId.toUpperCase(),
                        style: const TextStyle(
                          color: CyberColors.cyberRed,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${ord.canteenName} • Kode Ambil: ${ord.pickupCode}',
                  style: const TextStyle(
                    color: CyberColors.primaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Jadwal: ${ord.pickupSlotLabel} • Est. ${ord.estimatedMinutes} mnt\n'
                  '${ord.paymentMethodLabel} • ${ord.paymentStatusLabel}',
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: progress,
                  color: CyberColors.electricCyan,
                  backgroundColor: CyberColors.elevatedSurface,
                ),
                const SizedBox(height: 10),
                ...ord.items.map(
                  (it) => Text(
                    '${it.quantity}x ${it.productName} (${it.summaryText}) — ${IdrFormatter.format(it.lineTotalIdr)}',
                    style: const TextStyle(
                      color: CyberColors.primaryText,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Total: ${IdrFormatter.format(ord.totalIdr)}',
                  style: const TextStyle(
                    color: CyberColors.neonOrange,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (ord.status.isActive)
                      OutlinedButton(
                        onPressed: () => notifier.advanceOrderStatus(ord.id),
                        child: const Text('Simulasi Tahap Berikutnya'),
                      ),
                    if (ord.status == CanteenOrderStatus.pending)
                      TextButton(
                        onPressed: () => notifier.cancelOrder(ord.id),
                        child: const Text(
                          'Batalkan',
                          style: TextStyle(color: CyberColors.cyberRed),
                        ),
                      ),
                    OutlinedButton(
                      onPressed: () => _showReceiptModal(context, ord),
                      child: const Text('Struk Digital'),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        notifier.reorderFromHistory(ord);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Item disalin ke keranjang.'),
                          ),
                        );
                      },
                      child: const Text('Pesan Lagi'),
                    ),
                    if (ord.status == CanteenOrderStatus.completed &&
                        ord.ratingStars == null)
                      OutlinedButton(
                        onPressed: () =>
                            _showRatingModal(context, notifier, ord),
                        child: const Text('Beri Rating'),
                      ),
                    if (ord.ratingStars != null)
                      Chip(label: Text('Rating: ${ord.ratingStars}/5 ★')),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showReceiptModal(BuildContext context, CanteenOrder ord) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: CyberColors.secondaryBlack,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'STRUK DIGITAL • ${ord.orderNumber}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text('Kode Pickup: ${ord.pickupCode} • ${ord.canteenName}'),
            Text('Lokasi: ${ord.pickupLocation}'),
            Text(
              'Status Bayar: ${ord.paymentStatusLabel}'
              '${ord.isDemoTransaction ? ' [TRANSAKSI DEMO]' : ''}',
            ),
            const Divider(color: CyberColors.borderGlow),
            ...ord.items.map(
              (i) => Text(
                '${i.quantity}x ${i.productName}: ${IdrFormatter.format(i.lineTotalIdr)}',
              ),
            ),
            const SizedBox(height: 8),
            Text('Subtotal: ${IdrFormatter.format(ord.subtotalIdr)}'),
            Text('Diskon: -${IdrFormatter.format(ord.discountIdr)}'),
            Text('Biaya Layanan: ${IdrFormatter.format(ord.serviceFeeIdr)}'),
            Text(
              'Total: ${IdrFormatter.format(ord.totalIdr)}',
              style: const TextStyle(
                color: CyberColors.neonOrange,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRatingModal(
    BuildContext context,
    CanteenStore notifier,
    CanteenOrder ord,
  ) {
    int stars = 5;
    final commentCtrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: CyberColors.secondaryBlack,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Beri Rating • ${ord.canteenName}',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Row(
                children: List.generate(5, (i) {
                  final val = i + 1;
                  return IconButton(
                    onPressed: () => setModalState(() => stars = val),
                    icon: Icon(
                      val <= stars ? Icons.star : Icons.star_border,
                      color: CyberColors.neonOrange,
                    ),
                  );
                }),
              ),
              TextField(
                controller: commentCtrl,
                decoration: const InputDecoration(labelText: 'Ulasan Singkat'),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    notifier.submitOrderRating(ord.id, stars, commentCtrl.text);
                    Navigator.pop(ctx);
                  },
                  child: const Text('KIRIM RATING'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
