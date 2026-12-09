import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/cyber_colors.dart';
import '../models/canteen_models.dart';

class VendorApprovalItem {
  const VendorApprovalItem({
    required this.id,
    required this.vendorName,
    required this.canteenName,
    required this.campusName,
    required this.status,
  });

  final String id;
  final String vendorName;
  final String canteenName;
  final String campusName;
  final String status;

  VendorApprovalItem copyWith({String? status}) => VendorApprovalItem(
    id: id,
    vendorName: vendorName,
    canteenName: canteenName,
    campusName: campusName,
    status: status ?? this.status,
  );
}

class CanteenState {
  const CanteenState({
    required this.canteens,
    required this.products,
    required this.vouchers,
    required this.cartsByCanteen,
    required this.activeCartCanteenId,
    required this.favoriteProductIds,
    required this.orders,
    required this.categories,
    required this.vendorApplications,
    this.searchQuery = '',
    this.selectedCategory = 'Semua',
    this.maxPriceIdr = 60000,
    this.onlyAvailable = false,
    this.sortBy = 'populer',
    this.appliedVoucherCode,
  });

  final List<CanteenInfo> canteens;
  final List<MenuProduct> products;
  final List<PromoVoucher> vouchers;
  final Map<String, List<CartLineItem>> cartsByCanteen;
  final String activeCartCanteenId;
  final Set<String> favoriteProductIds;
  final List<CanteenOrder> orders;
  final List<String> categories;
  final List<VendorApprovalItem> vendorApplications;
  final String searchQuery;
  final String selectedCategory;
  final int maxPriceIdr;
  final bool onlyAvailable;
  final String sortBy;
  final String? appliedVoucherCode;

  List<CartLineItem> get activeCartItems =>
      cartsByCanteen[activeCartCanteenId] ?? const [];

  int get totalCartCount => cartsByCanteen.values
      .expand((list) => list)
      .fold(0, (sum, item) => sum + item.quantity);

  int get activeSubtotalIdr =>
      activeCartItems.fold(0, (sum, item) => sum + item.lineTotalIdr);

  int get activeServiceFeeIdr => activeSubtotalIdr == 0 ? 0 : 2000;

  PromoVoucher? get appliedVoucher {
    final code = appliedVoucherCode;
    if (code == null) return null;
    for (final v in vouchers) {
      if (v.code.toUpperCase() == code.toUpperCase()) return v;
    }
    return null;
  }

  int get activeDiscountIdr =>
      appliedVoucher?.calculateDiscount(activeSubtotalIdr) ?? 0;

  int get activeFinalTotalIdr {
    if (activeSubtotalIdr == 0) return 0;
    final raw = activeSubtotalIdr - activeDiscountIdr + activeServiceFeeIdr;
    return raw < 0 ? 0 : raw;
  }

  int get grossRevenueIdr => orders
      .where((o) => o.status != CanteenOrderStatus.cancelled)
      .fold(0, (sum, o) => sum + o.totalIdr);

  CanteenState copyWith({
    List<CanteenInfo>? canteens,
    List<MenuProduct>? products,
    List<PromoVoucher>? vouchers,
    Map<String, List<CartLineItem>>? cartsByCanteen,
    String? activeCartCanteenId,
    Set<String>? favoriteProductIds,
    List<CanteenOrder>? orders,
    List<String>? categories,
    List<VendorApprovalItem>? vendorApplications,
    String? searchQuery,
    String? selectedCategory,
    int? maxPriceIdr,
    bool? onlyAvailable,
    String? sortBy,
    String? appliedVoucherCode,
    bool clearVoucher = false,
  }) {
    return CanteenState(
      canteens: canteens ?? this.canteens,
      products: products ?? this.products,
      vouchers: vouchers ?? this.vouchers,
      cartsByCanteen: cartsByCanteen ?? this.cartsByCanteen,
      activeCartCanteenId: activeCartCanteenId ?? this.activeCartCanteenId,
      favoriteProductIds: favoriteProductIds ?? this.favoriteProductIds,
      orders: orders ?? this.orders,
      categories: categories ?? this.categories,
      vendorApplications: vendorApplications ?? this.vendorApplications,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      maxPriceIdr: maxPriceIdr ?? this.maxPriceIdr,
      onlyAvailable: onlyAvailable ?? this.onlyAvailable,
      sortBy: sortBy ?? this.sortBy,
      appliedVoucherCode: clearVoucher
          ? null
          : (appliedVoucherCode ?? this.appliedVoucherCode),
    );
  }
}

class CanteenStore extends Notifier<CanteenState> {
  @override
  CanteenState build() {
    const canteens = [
      CanteenInfo(
        id: 'cnt-shibuya',
        campusName: 'Kampus Nusantara Pusat',
        name: 'Kantin Neo-Shibuya Lt. 1',
        location: 'Gedung Teknik Lt. 1 • Loket A',
        hours: '07:00 - 21:00 WIB',
        accentColor: CyberColors.cyberRed,
      ),
      CanteenInfo(
        id: 'cnt-burger',
        campusName: 'Kampus Nusantara Pusat',
        name: 'Grid Burger Lab',
        location: 'Plaza Inovasi • Loket B',
        hours: '08:00 - 21:00 WIB',
        accentColor: CyberColors.neonOrange,
      ),
      CanteenInfo(
        id: 'cnt-coffee',
        campusName: 'Kampus Teknologi Selatan',
        name: 'Synth Coffee & Dessert Bar',
        location: 'Perpustakaan Sayap Timur • Loket C',
        hours: '07:30 - 22:00 WIB',
        accentColor: CyberColors.electricCyan,
      ),
    ];

    const products = [
      MenuProduct(
        id: 'prd-ramen-01',
        canteenId: 'cnt-shibuya',
        canteenName: 'Kantin Neo-Shibuya Lt. 1',
        category: 'Ramen & Mie',
        name: 'Cyber Tokyo Spicy Ramen',
        description:
            'Kaldu tulang ayam 14 jam, mi kenyal, telur ajitama, daun bawang, dan cabai chili-oil level kampus.',
        priceIdr: 28000,
        stockQuantity: 18,
        isAvailable: true,
        prepMinutes: 12,
        accentColor: CyberColors.cyberRed,
        icon: Icons.ramen_dining,
        galleryLabels: ['Sudut Utama', 'Kaldu & Topping', 'Kemasan Panas'],
        options: [
          MenuOption(
            id: 'opt-egg',
            groupLabel: 'Add-on',
            name: 'Ekstra Telur Ajitama',
            extraPriceIdr: 5000,
            isMultiSelect: true,
          ),
          MenuOption(
            id: 'opt-chashu',
            groupLabel: 'Add-on',
            name: 'Ekstra Daging Panggang',
            extraPriceIdr: 9000,
            isMultiSelect: true,
          ),
        ],
      ),
      MenuProduct(
        id: 'prd-burger-01',
        canteenId: 'cnt-burger',
        canteenName: 'Grid Burger Lab',
        category: 'Burger',
        name: 'Double Plasma Wagyu Burger',
        description:
            'Double patty panggang, keju cheddar leleh, acar renyah, dan saus smoky glaze pada brioche bun.',
        priceIdr: 35000,
        stockQuantity: 14,
        isAvailable: true,
        prepMinutes: 10,
        accentColor: CyberColors.neonOrange,
        icon: Icons.lunch_dining,
        galleryLabels: ['3D Hero View', 'Cross-Section', 'Combo Box'],
        options: [
          MenuOption(
            id: 'opt-cheese',
            groupLabel: 'Add-on',
            name: 'Double Keju Cheddar',
            extraPriceIdr: 6000,
            isMultiSelect: true,
          ),
          MenuOption(
            id: 'opt-fries',
            groupLabel: 'Add-on',
            name: 'Kentang Goreng Krispi',
            extraPriceIdr: 8000,
            isMultiSelect: true,
          ),
        ],
      ),
      MenuProduct(
        id: 'prd-pizza-01',
        canteenId: 'cnt-burger',
        canteenName: 'Grid Burger Lab',
        category: 'Pizza',
        name: 'Grid Pepperoni Melt Pizza',
        description:
            'Adonan crust renyah, saus tomat herba, mozzarella lumer, dan irisan pepperoni gurih.',
        priceIdr: 32000,
        stockQuantity: 9,
        isAvailable: true,
        prepMinutes: 14,
        accentColor: CyberColors.electricCyan,
        icon: Icons.local_pizza,
        galleryLabels: ['Whole Slice', 'Cheese Pull', 'Hot Box'],
        options: [
          MenuOption(
            id: 'opt-crust',
            groupLabel: 'Add-on',
            name: 'Pinggiran Keju Mozzarella',
            extraPriceIdr: 7000,
            isMultiSelect: true,
          ),
        ],
      ),
      MenuProduct(
        id: 'prd-coffee-01',
        canteenId: 'cnt-coffee',
        canteenName: 'Synth Coffee & Dessert Bar',
        category: 'Kopi & Minuman',
        name: 'Electric Cyan Iced Matcha Latte',
        description:
            'Matcha ceremonial grade dipadukan susu segar dingin dan sentuhan vanilla sirup ringan.',
        priceIdr: 18000,
        stockQuantity: 25,
        isAvailable: true,
        prepMinutes: 5,
        accentColor: CyberColors.electricCyan,
        icon: Icons.local_cafe,
        galleryLabels: ['Layered Glass', 'Pouring Shot', 'Takeaway Cup'],
        options: [
          MenuOption(
            id: 'opt-oat',
            groupLabel: 'Add-on',
            name: 'Ganti Susu Oat',
            extraPriceIdr: 6000,
            isMultiSelect: true,
          ),
          MenuOption(
            id: 'opt-shot',
            groupLabel: 'Add-on',
            name: 'Tambah Espresso Shot',
            extraPriceIdr: 5000,
            isMultiSelect: true,
          ),
        ],
      ),
      MenuProduct(
        id: 'prd-dessert-01',
        canteenId: 'cnt-coffee',
        canteenName: 'Synth Coffee & Dessert Bar',
        category: 'Dessert',
        name: 'Neon Berry Mochi Parfait',
        description:
            'Mochi lembut isian krim stroberi dan cokelat gelap dengan taburan crumble renyah.',
        priceIdr: 16000,
        stockQuantity: 0,
        isAvailable: false,
        prepMinutes: 6,
        accentColor: CyberColors.cyberPurple,
        icon: Icons.icecream,
        galleryLabels: ['Parfait Cup', 'Mochi Detail'],
        options: [
          MenuOption(
            id: 'opt-choco',
            groupLabel: 'Add-on',
            name: 'Saus Cokelat Panas',
            extraPriceIdr: 4000,
            isMultiSelect: true,
          ),
        ],
      ),
      MenuProduct(
        id: 'prd-tray-01',
        canteenId: 'cnt-shibuya',
        canteenName: 'Kantin Neo-Shibuya Lt. 1',
        category: 'Paket Nampan',
        name: 'Cyber Student Bento Tray',
        description:
            'Nasi hangat, ayam teriyaki, gyoza panggang, salad sayuran, dan teh hijau dingin dalam satu nampan.',
        priceIdr: 42000,
        stockQuantity: 11,
        isAvailable: true,
        prepMinutes: 11,
        accentColor: CyberColors.cyberBlue,
        icon: Icons.takeout_dining,
        galleryLabels: ['Full Tray', 'Side Dishes'],
        options: [
          MenuOption(
            id: 'opt-gyoza',
            groupLabel: 'Add-on',
            name: 'Ekstra 2 Gyoza',
            extraPriceIdr: 7000,
            isMultiSelect: true,
          ),
        ],
      ),
    ];

    const vouchers = [
      PromoVoucher(
        code: 'KAMPUS20',
        title: 'Diskon 20% (maks. Rp 8.000, min. Rp 25.000)',
        isPercentage: true,
        discountValue: 20,
        minPurchaseIdr: 25000,
        maxDiscountIdr: 8000,
      ),
      PromoVoucher(
        code: 'HEMAT5K',
        title: 'Potongan Rp 5.000 (min. Rp 20.000)',
        isPercentage: false,
        discountValue: 5000,
        minPurchaseIdr: 20000,
        maxDiscountIdr: 5000,
      ),
    ];

    final initialOrder = CanteenOrder(
      id: 'ord-seed-001',
      orderNumber: 'SC-20261127-101',
      pickupCode: 'PK-842',
      canteenId: 'cnt-shibuya',
      canteenName: 'Kantin Neo-Shibuya Lt. 1',
      pickupLocation: 'Gedung Teknik Lt. 1 • Loket A',
      pickupSlotLabel: '12:15 WIB (Istirahat Siang)',
      paymentMethodLabel: 'QRIS Demo',
      paymentStatusLabel: 'Lunas (Simulasi Demo)',
      isDemoTransaction: true,
      status: CanteenOrderStatus.preparing,
      subtotalIdr: 28000,
      discountIdr: 0,
      serviceFeeIdr: 2000,
      totalIdr: 30000,
      createdAt: DateTime.now().subtract(const Duration(minutes: 6)),
      estimatedMinutes: 8,
      voucherCode: null,
      orderNotes: 'Kurangi daun bawang',
      items: const [
        CanteenOrderItemSnapshot(
          productId: 'prd-ramen-01',
          productName: 'Cyber Tokyo Spicy Ramen',
          unitPriceIdr: 28000,
          quantity: 1,
          lineTotalIdr: 28000,
          summaryText: 'Porsi Regular',
        ),
      ],
    );

    const initialApps = [
      VendorApprovalItem(
        id: 'app-01',
        vendorName: 'Bima Santoso',
        canteenName: 'Kantin Neo-Shibuya Lt. 1',
        campusName: 'Kampus Nusantara Pusat',
        status: 'approved',
      ),
      VendorApprovalItem(
        id: 'app-02',
        vendorName: 'Nadia Kusuma',
        canteenName: 'Orbital Bowl & Salad Bar',
        campusName: 'Kampus Teknologi Selatan',
        status: 'pending',
      ),
    ];

    return CanteenState(
      canteens: canteens,
      products: products,
      vouchers: vouchers,
      cartsByCanteen: const {},
      activeCartCanteenId: 'cnt-shibuya',
      favoriteProductIds: {'prd-ramen-01', 'prd-coffee-01'},
      orders: [initialOrder],
      categories: const [
        'Semua',
        'Ramen & Mie',
        'Burger',
        'Pizza',
        'Kopi & Minuman',
        'Dessert',
        'Paket Nampan',
      ],
      vendorApplications: initialApps,
    );
  }

  void setSearchQuery(String query) =>
      state = state.copyWith(searchQuery: query.trim());

  void setCategory(String category) =>
      state = state.copyWith(selectedCategory: category);

  void setMaxPrice(int price) => state = state.copyWith(maxPriceIdr: price);

  void setOnlyAvailable(bool value) =>
      state = state.copyWith(onlyAvailable: value);

  void setSortBy(String sort) => state = state.copyWith(sortBy: sort);

  void setActiveCartCanteen(String canteenId) =>
      state = state.copyWith(activeCartCanteenId: canteenId);

  void toggleFavorite(String productId) {
    final next = Set<String>.from(state.favoriteProductIds);
    if (!next.remove(productId)) {
      next.add(productId);
    }
    state = state.copyWith(favoriteProductIds: next);
  }

  String? addToCart({
    required MenuProduct product,
    required String portionLabel,
    required int portionExtraIdr,
    required List<String> selectedOptionIds,
    required int quantity,
    String specialNotes = '',
  }) {
    if (!product.isAvailable || product.stockQuantity < quantity) {
      return 'Stok ${product.name} tidak mencukupi (tersedia ${product.stockQuantity}).';
    }

    int optionsExtra = 0;
    for (final opt in product.options) {
      if (selectedOptionIds.contains(opt.id)) {
        optionsExtra += opt.extraPriceIdr;
      }
    }

    final unitPrice = product.priceIdr + portionExtraIdr + optionsExtra;
    final sortedOpts = List<String>.from(selectedOptionIds)..sort();
    final lineId =
        '${product.id}|$portionLabel|${sortedOpts.join(",")}|${specialNotes.trim()}';

    final currentList = List<CartLineItem>.from(
      state.cartsByCanteen[product.canteenId] ?? [],
    );
    final existingIdx = currentList.indexWhere((e) => e.lineId == lineId);

    if (existingIdx >= 0) {
      final existing = currentList[existingIdx];
      final nextQty = existing.quantity + quantity;
      if (nextQty > product.stockQuantity) {
        return 'Jumlah di keranjang melebihi stok (${product.stockQuantity}).';
      }
      currentList[existingIdx] = existing.copyWith(quantity: nextQty);
    } else {
      currentList.add(
        CartLineItem(
          lineId: lineId,
          product: product,
          portionLabel: portionLabel,
          selectedOptionIds: sortedOpts,
          unitPriceIdr: unitPrice,
          quantity: quantity,
          specialNotes: specialNotes.trim(),
        ),
      );
    }

    final nextCarts = Map<String, List<CartLineItem>>.from(state.cartsByCanteen)
      ..[product.canteenId] = currentList;

    state = state.copyWith(
      cartsByCanteen: nextCarts,
      activeCartCanteenId: product.canteenId,
    );
    return null;
  }

  void updateCartQuantity(String canteenId, String lineId, int delta) {
    final list = List<CartLineItem>.from(state.cartsByCanteen[canteenId] ?? []);
    final idx = list.indexWhere((e) => e.lineId == lineId);
    if (idx < 0) return;

    final item = list[idx];
    final nextQty = item.quantity + delta;
    if (nextQty <= 0) {
      list.removeAt(idx);
    } else if (nextQty <= item.product.stockQuantity) {
      list[idx] = item.copyWith(quantity: nextQty);
    }

    final nextCarts = Map<String, List<CartLineItem>>.from(
      state.cartsByCanteen,
    );
    if (list.isEmpty) {
      nextCarts.remove(canteenId);
    } else {
      nextCarts[canteenId] = list;
    }
    state = state.copyWith(cartsByCanteen: nextCarts);
  }

  String? applyVoucherCode(String rawCode) {
    final normalized = rawCode.trim().toUpperCase();
    if (normalized.isEmpty) {
      state = state.copyWith(clearVoucher: true);
      return null;
    }

    PromoVoucher? found;
    for (final v in state.vouchers) {
      if (v.code.toUpperCase() == normalized) {
        found = v;
        break;
      }
    }

    if (found == null) {
      return 'Kode voucher "$normalized" tidak ditemukan.';
    }
    if (state.activeSubtotalIdr < found.minPurchaseIdr) {
      return 'Minimal pembelian untuk ${found.code} adalah Rp ${found.minPurchaseIdr}.';
    }

    state = state.copyWith(appliedVoucherCode: found.code);
    return null;
  }

  String? checkoutActiveCart({
    required String pickupSlotLabel,
    required String paymentMethodCode,
    required String orderNotes,
  }) {
    final canteenId = state.activeCartCanteenId;
    final items = state.activeCartItems;
    if (items.isEmpty) {
      return 'Keranjang pada kantin ini masih kosong.';
    }

    CanteenInfo? canteen;
    for (final c in state.canteens) {
      if (c.id == canteenId) {
        canteen = c;
        break;
      }
    }
    if (canteen == null || !canteen.isOpen) {
      return 'Kantin sedang tutup atau tidak tersedia.';
    }

    final updatedProducts = List<MenuProduct>.from(state.products);
    int maxPrep = 5;
    final snapshots = <CanteenOrderItemSnapshot>[];

    for (final line in items) {
      final prodIdx = updatedProducts.indexWhere(
        (p) => p.id == line.product.id,
      );
      if (prodIdx < 0) return 'Produk ${line.product.name} tidak tersedia.';

      final prod = updatedProducts[prodIdx];
      if (!prod.isAvailable || prod.stockQuantity < line.quantity) {
        return 'Stok ${prod.name} tidak mencukupi.';
      }

      final nextStock = prod.stockQuantity - line.quantity;
      updatedProducts[prodIdx] = MenuProduct(
        id: prod.id,
        canteenId: prod.canteenId,
        canteenName: prod.canteenName,
        category: prod.category,
        name: prod.name,
        description: prod.description,
        priceIdr: prod.priceIdr,
        stockQuantity: nextStock,
        isAvailable: nextStock > 0,
        prepMinutes: prod.prepMinutes,
        accentColor: prod.accentColor,
        icon: prod.icon,
        galleryLabels: prod.galleryLabels,
        options: prod.options,
      );

      if (prod.prepMinutes > maxPrep) {
        maxPrep = prod.prepMinutes;
      }

      final optNames = prod.options
          .where((o) => line.selectedOptionIds.contains(o.id))
          .map((o) => o.name)
          .join(', ');
      final summary = optNames.isEmpty
          ? line.portionLabel
          : '${line.portionLabel} + $optNames';

      snapshots.add(
        CanteenOrderItemSnapshot(
          productId: prod.id,
          productName: prod.name,
          unitPriceIdr: line.unitPriceIdr,
          quantity: line.quantity,
          lineTotalIdr: line.lineTotalIdr,
          summaryText: summary,
        ),
      );
    }

    final subtotal = state.activeSubtotalIdr;
    final discount = state.activeDiscountIdr;
    final fee = state.activeServiceFeeIdr;
    final total = state.activeFinalTotalIdr;

    final isQris = paymentMethodCode == 'qris_demo';
    final rng = math.Random();
    final pickupCode = 'PK-${100 + rng.nextInt(899)}';
    final orderNumber =
        'SC-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';

    final newOrder = CanteenOrder(
      id: 'ord-${DateTime.now().microsecondsSinceEpoch}',
      orderNumber: orderNumber,
      pickupCode: pickupCode,
      canteenId: canteen.id,
      canteenName: canteen.name,
      pickupLocation: canteen.location,
      pickupSlotLabel: pickupSlotLabel,
      paymentMethodLabel: isQris ? 'QRIS Demo' : 'Tunai di Kantin',
      paymentStatusLabel: isQris
          ? 'Lunas (Simulasi Demo)'
          : 'Menunggu Bayar di Loket (Demo)',
      isDemoTransaction: true,
      status: CanteenOrderStatus.pending,
      subtotalIdr: subtotal,
      discountIdr: discount,
      serviceFeeIdr: fee,
      totalIdr: total,
      createdAt: DateTime.now(),
      estimatedMinutes: maxPrep,
      voucherCode: state.appliedVoucher?.code,
      orderNotes: orderNotes.trim(),
      items: snapshots,
    );

    final nextCarts = Map<String, List<CartLineItem>>.from(state.cartsByCanteen)
      ..remove(canteenId);

    state = state.copyWith(
      products: updatedProducts,
      cartsByCanteen: nextCarts,
      orders: [newOrder, ...state.orders],
      clearVoucher: true,
    );
    return null;
  }

  void advanceOrderStatus(String orderId) {
    const flow = [
      CanteenOrderStatus.pending,
      CanteenOrderStatus.confirmed,
      CanteenOrderStatus.preparing,
      CanteenOrderStatus.readyForPickup,
      CanteenOrderStatus.completed,
    ];

    state = state.copyWith(
      orders: state.orders.map((ord) {
        if (ord.id != orderId) return ord;
        final idx = flow.indexOf(ord.status);
        if (idx < 0 || idx >= flow.length - 1) return ord;
        final nextStatus = flow[idx + 1];
        return ord.copyWith(
          status: nextStatus,
          paymentStatusLabel: nextStatus == CanteenOrderStatus.completed
              ? 'Lunas (Simulasi Demo)'
              : ord.paymentStatusLabel,
        );
      }).toList(),
    );
  }

  void cancelOrder(String orderId) {
    state = state.copyWith(
      orders: state.orders.map((ord) {
        if (ord.id != orderId || ord.status != CanteenOrderStatus.pending) {
          return ord;
        }
        return ord.copyWith(status: CanteenOrderStatus.cancelled);
      }).toList(),
    );
  }

  void reorderFromHistory(CanteenOrder order) {
    for (final snap in order.items) {
      MenuProduct? prod;
      for (final p in state.products) {
        if (p.id == snap.productId) {
          prod = p;
          break;
        }
      }
      if (prod != null &&
          prod.isAvailable &&
          prod.stockQuantity >= snap.quantity) {
        addToCart(
          product: prod,
          portionLabel: 'Porsi Regular',
          portionExtraIdr: 0,
          selectedOptionIds: const [],
          quantity: snap.quantity,
        );
      }
    }
  }

  void submitOrderRating(String orderId, int stars, String comment) {
    state = state.copyWith(
      orders: state.orders.map((ord) {
        if (ord.id != orderId) return ord;
        return ord.copyWith(
          ratingStars: stars.clamp(1, 5),
          ratingComment: comment.trim(),
        );
      }).toList(),
    );
  }

  // --- Stage 4 Vendor & Admin Actions ---

  void upsertVendorMenu({
    String? existingId,
    required String canteenId,
    required String canteenName,
    required String name,
    required String category,
    required int priceIdr,
    required int stockQuantity,
    required int prepMinutes,
    required String description,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty || priceIdr <= 0) return;

    final safeStock = stockQuantity < 0 ? 0 : stockQuantity;
    final list = List<MenuProduct>.from(state.products);

    if (existingId != null) {
      final idx = list.indexWhere((p) => p.id == existingId);
      if (idx >= 0) {
        final old = list[idx];
        list[idx] = MenuProduct(
          id: old.id,
          canteenId: old.canteenId,
          canteenName: old.canteenName,
          category: category,
          name: trimmedName,
          description: description.trim().isEmpty
              ? old.description
              : description.trim(),
          priceIdr: priceIdr,
          stockQuantity: safeStock,
          isAvailable: safeStock > 0,
          prepMinutes: prepMinutes.clamp(1, 90),
          accentColor: old.accentColor,
          icon: old.icon,
          galleryLabels: old.galleryLabels,
          options: old.options,
        );
      }
    } else {
      list.insert(
        0,
        MenuProduct(
          id: 'prd-${DateTime.now().microsecondsSinceEpoch}',
          canteenId: canteenId,
          canteenName: canteenName,
          category: category,
          name: trimmedName,
          description: description.trim().isEmpty
              ? 'Menu baru kantin kampus dengan bahan segar.'
              : description.trim(),
          priceIdr: priceIdr,
          stockQuantity: safeStock,
          isAvailable: safeStock > 0,
          prepMinutes: prepMinutes.clamp(1, 90),
          accentColor: CyberColors.electricCyan,
          icon: Icons.fastfood,
          galleryLabels: const ['Utama', 'Kemasan'],
          options: const [],
        ),
      );
    }

    state = state.copyWith(products: list);
  }

  void toggleProductStock(String productId, {int delta = 0}) {
    state = state.copyWith(
      products: state.products.map((p) {
        if (p.id != productId) return p;
        final nextStock = delta != 0
            ? (p.stockQuantity + delta).clamp(0, 999)
            : (p.isAvailable
                  ? 0
                  : (p.stockQuantity > 0 ? p.stockQuantity : 10));
        return MenuProduct(
          id: p.id,
          canteenId: p.canteenId,
          canteenName: p.canteenName,
          category: p.category,
          name: p.name,
          description: p.description,
          priceIdr: p.priceIdr,
          stockQuantity: nextStock,
          isAvailable: nextStock > 0,
          prepMinutes: p.prepMinutes,
          accentColor: p.accentColor,
          icon: p.icon,
          galleryLabels: p.galleryLabels,
          options: p.options,
        );
      }).toList(),
    );
  }

  void toggleCanteenOpen(String canteenId) {
    state = state.copyWith(
      canteens: state.canteens.map((c) {
        if (c.id != canteenId) return c;
        return CanteenInfo(
          id: c.id,
          campusName: c.campusName,
          name: c.name,
          location: c.location,
          hours: c.hours,
          accentColor: c.accentColor,
          isOpen: !c.isOpen,
        );
      }).toList(),
    );
  }

  void setVendorApplicationStatus(String appId, String status) {
    state = state.copyWith(
      vendorApplications: state.vendorApplications.map((a) {
        if (a.id != appId) return a;
        return a.copyWith(status: status);
      }).toList(),
    );
  }

  void addCategory(String name) {
    final clean = name.trim();
    if (clean.isEmpty || state.categories.contains(clean)) return;
    state = state.copyWith(categories: [...state.categories, clean]);
  }

  void addVoucher({
    required String code,
    required String title,
    required bool isPercentage,
    required int discountValue,
    required int minPurchaseIdr,
    required int maxDiscountIdr,
  }) {
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode.isEmpty || discountValue <= 0) return;
    state = state.copyWith(
      vouchers: [
        ...state.vouchers,
        PromoVoucher(
          code: cleanCode,
          title: title.trim().isEmpty ? 'Promo $cleanCode' : title.trim(),
          isPercentage: isPercentage,
          discountValue: discountValue,
          minPurchaseIdr: minPurchaseIdr,
          maxDiscountIdr: maxDiscountIdr,
        ),
      ],
    );
  }
}

final canteenStoreProvider = NotifierProvider<CanteenStore, CanteenState>(
  CanteenStore.new,
);
