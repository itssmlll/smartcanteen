import 'package:flutter/material.dart';

class CanteenInfo {
  const CanteenInfo({
    required this.id,
    required this.campusName,
    required this.name,
    required this.location,
    required this.hours,
    required this.accentColor,
    this.isOpen = true,
  });

  final String id;
  final String campusName;
  final String name;
  final String location;
  final String hours;
  final Color accentColor;
  final bool isOpen;
}

class MenuOption {
  const MenuOption({
    required this.id,
    required this.groupLabel,
    required this.name,
    required this.extraPriceIdr,
    this.isMultiSelect = false,
  });

  final String id;
  final String groupLabel;
  final String name;
  final int extraPriceIdr;
  final bool isMultiSelect;
}

class MenuProduct {
  const MenuProduct({
    required this.id,
    required this.canteenId,
    required this.canteenName,
    required this.category,
    required this.name,
    required this.description,
    required this.priceIdr,
    required this.stockQuantity,
    required this.isAvailable,
    required this.prepMinutes,
    required this.accentColor,
    required this.icon,
    required this.galleryLabels,
    required this.options,
  });

  final String id;
  final String canteenId;
  final String canteenName;
  final String category;
  final String name;
  final String description;
  final int priceIdr;
  final int stockQuantity;
  final bool isAvailable;
  final int prepMinutes;
  final Color accentColor;
  final IconData icon;
  final List<String> galleryLabels;
  final List<MenuOption> options;
}

class PromoVoucher {
  const PromoVoucher({
    required this.code,
    required this.title,
    required this.isPercentage,
    required this.discountValue,
    required this.minPurchaseIdr,
    required this.maxDiscountIdr,
  });

  final String code;
  final String title;
  final bool isPercentage;
  final int discountValue;
  final int minPurchaseIdr;
  final int maxDiscountIdr;

  int calculateDiscount(int subtotal) {
    if (subtotal < minPurchaseIdr) return 0;
    final raw = isPercentage
        ? ((subtotal * discountValue) / 100).round()
        : discountValue;
    return raw.clamp(0, maxDiscountIdr);
  }
}

class CartLineItem {
  const CartLineItem({
    required this.lineId,
    required this.product,
    required this.portionLabel,
    required this.selectedOptionIds,
    required this.unitPriceIdr,
    required this.quantity,
    this.specialNotes = '',
  });

  final String lineId;
  final MenuProduct product;
  final String portionLabel;
  final List<String> selectedOptionIds;
  final int unitPriceIdr;
  final int quantity;
  final String specialNotes;

  int get lineTotalIdr => unitPriceIdr * quantity;

  CartLineItem copyWith({int? quantity}) => CartLineItem(
    lineId: lineId,
    product: product,
    portionLabel: portionLabel,
    selectedOptionIds: selectedOptionIds,
    unitPriceIdr: unitPriceIdr,
    quantity: quantity ?? this.quantity,
    specialNotes: specialNotes,
  );
}

enum CanteenOrderStatus {
  pending('pending', 'Menunggu Konfirmasi', 0),
  confirmed('confirmed', 'Dikonfirmasi', 1),
  preparing('preparing', 'Sedang Disiapkan', 2),
  readyForPickup('ready_for_pickup', 'Siap Diambil', 3),
  completed('completed', 'Selesai', 4),
  cancelled('cancelled', 'Dibatalkan', -1);

  const CanteenOrderStatus(this.code, this.labelId, this.stepIndex);
  final String code;
  final String labelId;
  final int stepIndex;

  bool get isActive =>
      this != CanteenOrderStatus.completed &&
      this != CanteenOrderStatus.cancelled;
}

class CanteenOrderItemSnapshot {
  const CanteenOrderItemSnapshot({
    required this.productId,
    required this.productName,
    required this.unitPriceIdr,
    required this.quantity,
    required this.lineTotalIdr,
    required this.summaryText,
  });

  final String productId;
  final String productName;
  final int unitPriceIdr;
  final int quantity;
  final int lineTotalIdr;
  final String summaryText;
}

class CanteenOrder {
  const CanteenOrder({
    required this.id,
    required this.orderNumber,
    required this.pickupCode,
    required this.canteenId,
    required this.canteenName,
    required this.pickupLocation,
    required this.pickupSlotLabel,
    required this.paymentMethodLabel,
    required this.paymentStatusLabel,
    required this.isDemoTransaction,
    required this.status,
    required this.subtotalIdr,
    required this.discountIdr,
    required this.serviceFeeIdr,
    required this.totalIdr,
    required this.createdAt,
    required this.estimatedMinutes,
    required this.items,
    this.voucherCode,
    this.orderNotes = '',
    this.ratingStars,
    this.ratingComment,
  });

  final String id;
  final String orderNumber;
  final String pickupCode;
  final String canteenId;
  final String canteenName;
  final String pickupLocation;
  final String pickupSlotLabel;
  final String paymentMethodLabel;
  final String paymentStatusLabel;
  final bool isDemoTransaction;
  final CanteenOrderStatus status;
  final int subtotalIdr;
  final int discountIdr;
  final int serviceFeeIdr;
  final int totalIdr;
  final DateTime createdAt;
  final int estimatedMinutes;
  final List<CanteenOrderItemSnapshot> items;
  final String? voucherCode;
  final String orderNotes;
  final int? ratingStars;
  final String? ratingComment;

  CanteenOrder copyWith({
    CanteenOrderStatus? status,
    String? paymentStatusLabel,
    int? ratingStars,
    String? ratingComment,
  }) => CanteenOrder(
    id: id,
    orderNumber: orderNumber,
    pickupCode: pickupCode,
    canteenId: canteenId,
    canteenName: canteenName,
    pickupLocation: pickupLocation,
    pickupSlotLabel: pickupSlotLabel,
    paymentMethodLabel: paymentMethodLabel,
    paymentStatusLabel: paymentStatusLabel ?? this.paymentStatusLabel,
    isDemoTransaction: isDemoTransaction,
    status: status ?? this.status,
    subtotalIdr: subtotalIdr,
    discountIdr: discountIdr,
    serviceFeeIdr: serviceFeeIdr,
    totalIdr: totalIdr,
    createdAt: createdAt,
    estimatedMinutes: estimatedMinutes,
    items: items,
    voucherCode: voucherCode,
    orderNotes: orderNotes,
    ratingStars: ratingStars ?? this.ratingStars,
    ratingComment: ratingComment ?? this.ratingComment,
  );
}
