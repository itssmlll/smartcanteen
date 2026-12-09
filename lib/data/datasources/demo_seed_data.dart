import '../models/app_user_profile.dart';
import '../models/user_role.dart';

class DemoSeedData {
  const DemoSeedData._();

  static const AppUserProfile demoCustomer = AppUserProfile(
    id: 'demo-customer-001',
    fullName: 'Raka Pratama (Demo)',
    email: 'mahasiswa.demo@kampus.ac.id',
    role: UserRole.customer,
    phone: '+6281234567890',
    campusId: 'campus-nusantara-01',
    isDemo: true,
  );

  static const AppUserProfile demoVendor = AppUserProfile(
    id: 'demo-vendor-001',
    fullName: 'Kantin Cyber Ramen (Demo)',
    email: 'vendor.demo@kampus.ac.id',
    role: UserRole.vendor,
    phone: '+6281298765432',
    campusId: 'campus-nusantara-01',
    isDemo: true,
  );

  static const AppUserProfile demoAdmin = AppUserProfile(
    id: 'demo-admin-001',
    fullName: 'Admin Sistem Kampus (Demo)',
    email: 'admin.demo@kampus.ac.id',
    role: UserRole.administrator,
    campusId: 'campus-nusantara-01',
    isDemo: true,
  );

  static const List<Map<String, Object>> sampleMenus = [
    {
      'eid': 'prod-cyber-ramen',
      'name': 'Cyber Tokyo Spicy Ramen',
      'canteen': 'Kantin Neo-Shibuya Lt. 1',
      'price': 28000,
      'prep_minutes': 12,
      'tag': 'POPULER',
      'accent': 0xFFF1744,
    },
    {
      'eid': 'prod-plasma-burger',
      'name': 'Double Plasma Wagyu Burger',
      'canteen': 'Grid Burger Lab',
      'price': 35000,
      'prep_minutes': 10,
      'tag': '3D HERO',
      'accent': 0xFFFAA36,
    },
    {
      'eid': 'prod-cyan-matcha',
      'name': 'Electric Cyan Iced Matcha Latte',
      'canteen': 'Synth Coffee Bar',
      'price': 18000,
      'prep_minutes': 5,
      'tag': 'CEPAT',
      'accent': 0xFF00D9FF,
    },
  ];
}
