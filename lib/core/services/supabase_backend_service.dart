import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_env.dart';

typedef JsonMap = Map<String, dynamic>;
typedef JsonList = List<JsonMap>;

class SupabaseBackendService {
  const SupabaseBackendService();

  bool get isLiveConfigured => !AppEnv.isDemoMode;

  Future<JsonMap> createOrderAtomic({
    required String canteenId,
    required String pickupSlotLabel,
    required String paymentMethod,
    required String? voucherCode,
    required String orderNotes,
    required JsonList items,
  }) async {
    if (!isLiveConfigured) {
      return {
        'mode': 'demo',
        'canteen_id': canteenId,
        'pickup_slot': pickupSlotLabel,
        'payment_method': paymentMethod,
        'voucher_code': voucherCode,
        'notes': orderNotes,
        'items_count': items.length,
      };
    }

    final res = await Supabase.instance.client.rpc(
      'create_order_atomic',
      params: {
        'p_canteen_id': canteenId,
        'p_pickup_slot': pickupSlotLabel,
        'p_payment_method': paymentMethod,
        'p_voucher_code': voucherCode,
        'p_order_notes': orderNotes,
        'p_items': items,
      },
    );

    if (res is JsonMap) return res;
    return {'result': res};
  }

  Stream<JsonList> watchUserOrders(String userId) {
    if (!isLiveConfigured) {
      return const Stream.empty();
    }

    return Supabase.instance.client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('customer_id', userId);
  }
}

final supabaseBackendServiceProvider = Provider<SupabaseBackendService>(
  (ref) => const SupabaseBackendService(),
);
