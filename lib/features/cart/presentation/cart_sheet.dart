import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/cyber_colors.dart';
import '../../../core/utils/idr_formatter.dart';
import '../../canteen/state/canteen_store.dart';

class CartPlaceholderScreen extends ConsumerStatefulWidget {
  const CartPlaceholderScreen({super.key});

  @override
  ConsumerState<CartPlaceholderScreen> createState() =>
      _CartPlaceholderScreenState();
}

class _CartPlaceholderScreenState extends ConsumerState<CartPlaceholderScreen> {
  final _voucherCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _pickupSlot = '12:15 WIB (Istirahat Siang)';
  String _paymentMethod = 'qris_demo';

  @override
  void dispose() {
    _voucherCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(canteenStoreProvider);
    final notifier = ref.read(canteenStoreProvider.notifier);
    final items = state.activeCartItems;

    return Scaffold(
      appBar: AppBar(title: const Text('KERANJANG & CHECKOUT')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: CyberColors.neonOrange.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: CyberColors.neonOrange.withValues(alpha: 0.5),
              ),
            ),
            child: const Text(
              'MODE SIMULASI / DEMO: Transaksi & pembayaran di bawah ini disimulasikan secara lokal (bukan pembayaran uang sungguhan).',
              style: TextStyle(color: CyberColors.neonOrange, fontSize: 11.5),
            ),
          ),
          const SizedBox(height: 12),

          // Active cart selector per canteen
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: state.canteens.map((c) {
                final count = (state.cartsByCanteen[c.id] ?? []).fold(
                  0,
                  (s, i) => s + i.quantity,
                );
                final selected = state.activeCartCanteenId == c.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: selected,
                    label: Text('${c.name} ($count)'),
                    selectedColor: CyberColors.cyberRed.withValues(alpha: 0.28),
                    onSelected: (_) => notifier.setActiveCartCanteen(c.id),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          if (items.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text('Keranjang untuk kantin ini masih kosong.'),
                ),
              ),
            )
          else ...[
            ...items.map(
              (line) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(line.product.name),
                  subtitle: Text(
                    '${line.portionLabel}'
                    '${line.specialNotes.isNotEmpty ? ' • "${line.specialNotes}"' : ''}\n'
                    'Total: ${IdrFormatter.format(line.lineTotalIdr)}',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => notifier.updateCartQuantity(
                          state.activeCartCanteenId,
                          line.lineId,
                          -1,
                        ),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${line.quantity}'),
                      IconButton(
                        onPressed: () => notifier.updateCartQuantity(
                          state.activeCartCanteenId,
                          line.lineId,
                          1,
                        ),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Voucher application (KAMPUS20 / HEMAT5K)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _voucherCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Kode Voucher (Coba: KAMPUS20 / HEMAT5K)',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    final err = notifier.applyVoucherCode(_voucherCtrl.text);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          err ??
                              (state.appliedVoucherCode == null
                                  ? 'Voucher dihapus.'
                                  : 'Voucher diterapkan.'),
                        ),
                      ),
                    );
                  },
                  child: const Text('PAKAI'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: _pickupSlot,
              dropdownColor: CyberColors.secondaryBlack,
              decoration: const InputDecoration(labelText: 'Waktu Pengambilan'),
              items: const [
                DropdownMenuItem(
                  value: '12:15 WIB (Istirahat Siang)',
                  child: Text('12:15 WIB (Istirahat Siang)'),
                ),
                DropdownMenuItem(
                  value: '15:30 WIB (Sesi Sore)',
                  child: Text('15:30 WIB (Sesi Sore)'),
                ),
                DropdownMenuItem(
                  value: '18:00 WIB (Makan Malam)',
                  child: Text('18:00 WIB (Makan Malam)'),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _pickupSlot = v);
              },
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: _paymentMethod,
              dropdownColor: CyberColors.secondaryBlack,
              decoration: const InputDecoration(labelText: 'Metode Pembayaran'),
              items: const [
                DropdownMenuItem(
                  value: 'qris_demo',
                  child: Text('QRIS Demo (Simulasi Instan)'),
                ),
                DropdownMenuItem(
                  value: 'cash_at_pickup',
                  child: Text('Tunai di Kantin (Saat Pengambilan)'),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _paymentMethod = v);
              },
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Catatan Pesanan (opsional)',
              ),
            ),
            const SizedBox(height: 16),

            // Order summary card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _RowSummary(
                      label: 'Subtotal',
                      value: IdrFormatter.format(state.activeSubtotalIdr),
                    ),
                    _RowSummary(
                      label: 'Diskon Voucher',
                      value:
                          '- ${IdrFormatter.format(state.activeDiscountIdr)}',
                      valueColor: CyberColors.electricCyan,
                    ),
                    _RowSummary(
                      label: 'Biaya Layanan',
                      value: IdrFormatter.format(state.activeServiceFeeIdr),
                    ),
                    const Divider(color: CyberColors.borderGlow),
                    _RowSummary(
                      label: 'Total Pembayaran',
                      value: IdrFormatter.format(state.activeFinalTotalIdr),
                      bold: true,
                      valueColor: CyberColors.neonOrange,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            FilledButton(
              onPressed: () {
                final err = notifier.checkoutActiveCart(
                  pickupSlotLabel: _pickupSlot,
                  paymentMethodCode: _paymentMethod,
                  orderNotes: _notesCtrl.text,
                );
                if (!context.mounted) return;
                if (err != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(err)));
                  return;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pesanan (Demo) berhasil dibuat!'),
                  ),
                );
                context.go('/customer/orders');
              },
              child: const Text('KONFIRMASI CHECKOUT (DEMO)'),
            ),
          ],
        ],
      ),
    );
  }
}

class _RowSummary extends StatelessWidget {
  const _RowSummary({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      fontSize: bold ? 15 : 13,
      color: valueColor ?? CyberColors.primaryText,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
