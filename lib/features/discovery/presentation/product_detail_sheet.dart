import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/cyber_colors.dart';
import '../../../core/utils/idr_formatter.dart';
import '../../canteen/models/canteen_models.dart';
import '../../canteen/state/canteen_store.dart';

class ProductDetailSheet extends ConsumerStatefulWidget {
  const ProductDetailSheet({super.key, required this.product});

  final MenuProduct product;

  @override
  ConsumerState<ProductDetailSheet> createState() => _ProductDetailSheetState();
}

class _ProductDetailSheetState extends ConsumerState<ProductDetailSheet> {
  int _galleryIdx = 0;
  String _portion = 'Porsi Regular';
  int _portionExtra = 0;
  final Set<String> _selectedOptionIds = {};
  int _qty = 1;
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  int get _unitPrice {
    int optSum = 0;
    for (final opt in widget.product.options) {
      if (_selectedOptionIds.contains(opt.id)) {
        optSum += opt.extraPriceIdr;
      }
    }
    return widget.product.priceIdr + _portionExtra + optSum;
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(canteenStoreProvider);
    final isFav = store.favoriteProductIds.contains(widget.product.id);
    final portions = [('Porsi Regular', 0), ('Porsi Jumbo (+Rp 7.000)', 7000)];

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollCtrl) {
        return ListView(
          controller: scrollCtrl,
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.product.canteenName.toUpperCase(),
                  style: const TextStyle(
                    color: CyberColors.electricCyan,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                IconButton(
                  onPressed: () => ref
                      .read(canteenStoreProvider.notifier)
                      .toggleFavorite(widget.product.id),
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav
                        ? CyberColors.cyberRed
                        : CyberColors.secondaryText,
                  ),
                ),
              ],
            ),
            Text(
              widget.product.name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),

            // Interactive pseudo-3D holographic gallery card
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0014)
                ..rotateY((_galleryIdx - 1) * 0.04),
              child: Container(
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: [
                      widget.product.accentColor.withValues(alpha: 0.26),
                      CyberColors.elevatedSurface,
                    ],
                  ),
                  border: Border.all(
                    color: widget.product.accentColor.withValues(alpha: 0.65),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      widget.product.icon,
                      size: 52,
                      color: widget.product.accentColor,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'GALERI // ${widget.product.galleryLabels[_galleryIdx]}',
                      style: const TextStyle(
                        color: CyberColors.primaryText,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'Stok: ${widget.product.stockQuantity} • ~${widget.product.prepMinutes} menit',
                      style: const TextStyle(
                        color: CyberColors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(widget.product.galleryLabels.length, (
                  i,
                ) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: _galleryIdx == i,
                      label: Text(widget.product.galleryLabels[i]),
                      onSelected: (_) => setState(() => _galleryIdx = i),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
            Text(widget.product.description),
            const SizedBox(height: 16),

            Text('PILIH PORSI', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: portions.map((p) {
                final selected = _portion == p.$1;
                return ChoiceChip(
                  selected: selected,
                  label: Text(p.$1),
                  selectedColor: CyberColors.cyberRed.withValues(alpha: 0.25),
                  onSelected: (_) => setState(() {
                    _portion = p.$1;
                    _portionExtra = p.$2;
                  }),
                );
              }).toList(),
            ),

            if (widget.product.options.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'ADD-ONS / TAMBAHAN',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              ...widget.product.options.map((opt) {
                final checked = _selectedOptionIds.contains(opt.id);
                return CheckboxListTile(
                  value: checked,
                  contentPadding: EdgeInsets.zero,
                  activeColor: CyberColors.electricCyan,
                  title: Text(opt.name),
                  subtitle: Text('+ ${IdrFormatter.format(opt.extraPriceIdr)}'),
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        _selectedOptionIds.add(opt.id);
                      } else {
                        _selectedOptionIds.remove(opt.id);
                      }
                    });
                  },
                );
              }),
            ],

            const SizedBox(height: 8),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Catatan Khusus (opsional, mis. tidak pedas)',
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                IconButton(
                  onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(
                  '$_qty',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                IconButton(
                  onPressed: _qty < widget.product.stockQuantity
                      ? () => setState(() => _qty++)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: !widget.product.isAvailable
                        ? null
                        : () {
                            final err = ref
                                .read(canteenStoreProvider.notifier)
                                .addToCart(
                                  product: widget.product,
                                  portionLabel: _portion,
                                  portionExtraIdr: _portionExtra,
                                  selectedOptionIds: _selectedOptionIds
                                      .toList(),
                                  quantity: _qty,
                                  specialNotes: _notesCtrl.text,
                                );
                            if (!context.mounted) return;
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  err ??
                                      'Ditambahkan ke keranjang (${IdrFormatter.format(_unitPrice * _qty)})',
                                ),
                              ),
                            );
                          },
                    child: Text(
                      widget.product.isAvailable
                          ? 'TAMBAH • ${IdrFormatter.format(_unitPrice * _qty)}'
                          : 'STOK HABIS',
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
