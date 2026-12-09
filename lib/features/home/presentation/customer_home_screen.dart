import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/cyber_colors.dart';
import '../../../core/theme/cyber_effects.dart';
import '../../../core/utils/idr_formatter.dart';
import '../../../data/datasources/demo_seed_data.dart';
import '../../../data/repositories/auth_repository.dart';
import 'cyber_3d_plaza_hero.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  static const List<String> _campuses = [
    'Kampus Nusantara Pusat',
    'Kampus Teknologi Selatan',
  ];

  static const List<String> _canteens = [
    'Kantin Neo-Shibuya Lt. 1',
    'Grid Burger Lab',
    'Synth Coffee Bar',
  ];

  int _campusIndex = 0;
  int _canteenIndex = 0;
  bool _lowPowerMode = false;

  void _pickCampus() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: CyberColors.secondaryBlack,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(_campuses.length, (i) {
            return ListTile(
              title: Text(_campuses[i]),
              trailing: i == _campusIndex
                  ? const Icon(
                      Icons.check_circle,
                      color: CyberColors.electricCyan,
                    )
                  : null,
              onTap: () {
                setState(() => _campusIndex = i);
                Navigator.pop(ctx);
              },
            );
          }),
        ),
      ),
    );
  }

  void _pickCanteen() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: CyberColors.secondaryBlack,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(_canteens.length, (i) {
            return ListTile(
              title: Text(_canteens[i]),
              subtitle: const Text('Buka 07:00 - 21:00 WIB'),
              trailing: i == _canteenIndex
                  ? const Icon(Icons.check_circle, color: CyberColors.cyberRed)
                  : null,
              onTap: () {
                setState(() => _canteenIndex = i);
                Navigator.pop(ctx);
              },
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionProvider).valueOrNull;
    final greetingName = user?.fullName.split(' ').first ?? 'Explorer';

    return CrtScanlineOverlay(
      intensity: _lowPowerMode ? 0.0 : 0.03,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SELAMAT DATANG KEMBALI,',
                        style: TextStyle(
                          color: CyberColors.electricCyan,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.3,
                        ),
                      ),
                      Text(
                        greetingName.toUpperCase(),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Mode Hemat Efek',
                    onPressed: () =>
                        setState(() => _lowPowerMode = !_lowPowerMode),
                    icon: Icon(
                      _lowPowerMode ? Icons.bolt_outlined : Icons.auto_awesome,
                      color: _lowPowerMode
                          ? CyberColors.secondaryText
                          : CyberColors.neonOrange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Cyber3dPlazaHero(
                campusName: _campuses[_campusIndex],
                canteenName: _canteens[_canteenIndex],
                onSelectCampus: _pickCampus,
                onSelectCanteen: _pickCanteen,
                lowPowerMode: _lowPowerMode,
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'MENU POPULER',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton(
                    onPressed: () => context.go('/customer/explore'),
                    child: const Text(
                      'LIHAT SEMUA',
                      style: TextStyle(color: CyberColors.electricCyan),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...DemoSeedData.sampleMenus.map(
                (item) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Color(
                        item['accent']! as int,
                      ).withValues(alpha: 0.2),
                      child: Icon(
                        Icons.fastfood,
                        color: Color(item['accent']! as int),
                      ),
                    ),
                    title: Text(item['name']! as String),
                    subtitle: Text(
                      '${item['canteen']} • Estimasi ${item['prep_minutes']} mnt',
                    ),
                    trailing: Text(
                      IdrFormatter.format(item['price']! as int),
                      style: const TextStyle(
                        color: CyberColors.neonOrange,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () => context.go('/customer/explore'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
