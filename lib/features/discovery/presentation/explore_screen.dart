import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/cyber_colors.dart';
import '../../../core/utils/idr_formatter.dart';
import '../../canteen/models/canteen_models.dart';
import '../../canteen/state/canteen_store.dart';
import 'product_detail_sheet.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  static const List<String> _categories = [
    'Semua',
    'Ramen & Mie',
    'Burger',
    'Pizza',
    'Kopi & Minuman',
    'Dessert',
    'Paket Nampan',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(canteenStoreProvider);
    final notifier = ref.read(canteenStoreProvider.notifier);

    final filtered = state.products.where((p) {
      final matchesCat =
          state.selectedCategory == 'Semua' ||
          p.category == state.selectedCategory;
      final q = state.searchQuery.toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.canteenName.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      final matchesPrice = p.priceIdr <= state.maxPriceIdr;
      final matchesAvail = !state.onlyAvailable || p.isAvailable;
      return matchesCat && matchesQuery && matchesPrice && matchesAvail;
    }).toList();

    if (state.sortBy == 'harga_rendah') {
      filtered.sort((a, b) => a.priceIdr.compareTo(b.priceIdr));
    } else if (state.sortBy == 'harga_tinggi') {
      filtered.sort((a, b) => b.priceIdr.compareTo(a.priceIdr));
    } else if (state.sortBy == 'cepat') {
      filtered.sort((a, b) => a.prepMinutes.compareTo(b.prepMinutes));
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
          children: [
            Text(
              'EKSPLORASI MENU',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: notifier.setSearchQuery,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari menu, kantin, atau kategori...',
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((cat) {
                  final active = state.selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: active,
                      label: Text(cat),
                      selectedColor: CyberColors.cyberRed.withValues(
                        alpha: 0.28,
                      ),
                      onSelected: (_) => notifier.setCategory(cat),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Maks. Harga: ${IdrFormatter.format(state.maxPriceIdr)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Slider(
                        value: state.maxPriceIdr.toDouble(),
                        min: 15000,
                        max: 60000,
                        divisions: 9,
                        activeColor: CyberColors.electricCyan,
                        onChanged: (v) => notifier.setMaxPrice(v.round()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Tersedia'),
                  selected: state.onlyAvailable,
                  selectedColor: CyberColors.electricCyan.withValues(
                    alpha: 0.25,
                  ),
                  onSelected: notifier.setOnlyAvailable,
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${filtered.length} menu ditemukan'),
                DropdownButton<String>(
                  value: state.sortBy,
                  dropdownColor: CyberColors.secondaryBlack,
                  items: const [
                    DropdownMenuItem(
                      value: 'populer',
                      child: Text('Urut: Populer'),
                    ),
                    DropdownMenuItem(
                      value: 'harga_rendah',
                      child: Text('Harga Terendah'),
                    ),
                    DropdownMenuItem(
                      value: 'harga_tinggi',
                      child: Text('Harga Tertinggi'),
                    ),
                    DropdownMenuItem(value: 'cepat', child: Text('Tercepat')),
                  ],
                  onChanged: (v) {
                    if (v != null) notifier.setSortBy(v);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...filtered.map((p) => _ProductTile(product: p)),
          ],
        ),
      ),
    );
  }
}

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(canteenStoreProvider);
    final favs = state.products
        .where((p) => state.favoriteProductIds.contains(p.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('MENU FAVORIT')),
      body: favs.isEmpty
          ? const Center(child: Text('Belum ada menu favorit tersimpan.'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 96),
              itemCount: favs.length,
              itemBuilder: (_, i) => _ProductTile(product: favs[i]),
            ),
    );
  }
}

class _ProductTile extends ConsumerWidget {
  const _ProductTile({required this.product});
  final MenuProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref
        .watch(canteenStoreProvider)
        .favoriteProductIds
        .contains(product.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: product.accentColor.withValues(alpha: 0.2),
          child: Icon(product.icon, color: product.accentColor),
        ),
        title: Row(
          children: [
            Expanded(child: Text(product.name)),
            if (!product.isAvailable)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: CyberColors.cyberRed.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'HABIS',
                  style: TextStyle(color: CyberColors.cyberRed, fontSize: 10),
                ),
              ),
          ],
        ),
        subtitle: Text(
          '${product.canteenName} • Stok ${product.stockQuantity} • ~${product.prepMinutes} mnt',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              IdrFormatter.format(product.priceIdr),
              style: const TextStyle(
                color: CyberColors.neonOrange,
                fontWeight: FontWeight.w700,
              ),
            ),
            IconButton(
              onPressed: () => ref
                  .read(canteenStoreProvider.notifier)
                  .toggleFavorite(product.id),
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? CyberColors.cyberRed : CyberColors.secondaryText,
              ),
            ),
          ],
        ),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: CyberColors.secondaryBlack,
          builder: (_) => ProductDetailSheet(product: product),
        ),
      ),
    );
  }
}
