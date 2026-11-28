import 'package:material_ui/material_ui.dart';
import '../../core/config/business_vertical.dart';
import '../finance/expenses_screen.dart';
import '../finance/return_screen.dart';
import '../fnb_customer/screens/customer_home_screen.dart';
import '../settings/settings_screen.dart';
import '../shared_pos/widgets/printer_settings_screen.dart';
import '../subscription/subscription_screen.dart';
import 'more_entry.dart';

/// Centralized Factory for MoreScreen menu entries per business vertical.
/// Menyediakan modul sekunder & operasional pendukung (tanpa menduplikasi tab utama).
class MoreMenuFactory {
  static List<MoreEntry> entriesFor(BusinessVertical vertical) {
    switch (vertical) {
      case BusinessVertical.fnb:
        return [
          // 1. Operasional Tambahan
          MoreEntry(
            category: 'Operasional Kasir',
            icon: Icons.coffee_rounded,
            iconColor: const Color(0xFF059669),
            iconBg: const Color(0xFF059669).withValues(alpha: 0.14),
            badge: 'Self-Order',
            badgeColor: const Color(0xFF059669).withValues(alpha: 0.14),
            badgeTextColor: const Color(0xFF059669),
            title: 'Mode Pelanggan (Customer Self-Order)',
            subtitle: 'Layar eksplorasi menu meja & live tracking pesanan tamu',
            builder: _buildCustomerHome,
          ),
          MoreEntry(
            category: 'Operasional Kasir',
            icon: Icons.payments_outlined,
            iconColor: const Color(0xFFD97706),
            iconBg: const Color(0xFFD97706).withValues(alpha: 0.14),
            badge: 'Petty Cash',
            badgeColor: const Color(0xFFD97706).withValues(alpha: 0.14),
            badgeTextColor: const Color(0xFFD97706),
            title: 'Pengeluaran Kasir (Petty Cash)',
            subtitle: 'Pencatatan kas kecil operasional harian (es, galon, dsb)',
            builder: _buildExpenses,
          ),

          // 2. Perangkat Keras & Hardware
          MoreEntry(
            category: 'Perangkat Keras',
            icon: Icons.print_rounded,
            iconColor: const Color(0xFF6366F1),
            iconBg: const Color(0xFF6366F1).withValues(alpha: 0.14),
            badge: 'Bluetooth / LAN',
            badgeColor: const Color(0xFF6366F1).withValues(alpha: 0.14),
            badgeTextColor: const Color(0xFF6366F1),
            title: 'Printer Struk & Hardware Kasir',
            subtitle: 'Konfigurasi Bluetooth, LAN port 9100, kertas & laci kas',
            builder: _buildPrinter,
          ),

          // 3. Bisnis & Lisensi
          MoreEntry(
            category: 'Bisnis & Lisensi',
            icon: Icons.workspace_premium_rounded,
            iconColor: const Color(0xFF8B5CF6),
            iconBg: const Color(0xFF8B5CF6).withValues(alpha: 0.14),
            badge: 'Velora Pro',
            badgeColor: const Color(0xFF8B5CF6).withValues(alpha: 0.14),
            badgeTextColor: const Color(0xFF8B5CF6),
            title: 'Paket & Langganan Toko',
            subtitle: 'Status paket Velora Pro, kuota outlet, & masa aktif',
            builder: _buildSubscription,
          ),

          // 4. Pengaturan & Akun
          MoreEntry(
            category: 'Pengaturan & Akun',
            icon: Icons.settings_outlined,
            iconColor: const Color(0xFF0EA5E9),
            iconBg: const Color(0xFF0EA5E9).withValues(alpha: 0.14),
            badge: 'Keamanan',
            badgeColor: const Color(0xFF0EA5E9).withValues(alpha: 0.14),
            badgeTextColor: const Color(0xFF0EA5E9),
            title: 'Pengaturan Akun & Keamanan',
            subtitle: 'Profil pengguna, PIN 4 digit kasir, & sesi login',
            builder: _buildSettings,
          ),
        ];

      case BusinessVertical.retail:
      default:
        return [
          // 1. Operasional Tambahan Toko
          MoreEntry(
            category: 'Operasional Kasir',
            icon: Icons.assignment_return_outlined,
            iconColor: const Color(0xFFE11D48),
            iconBg: const Color(0xFFE11D48).withValues(alpha: 0.14),
            badge: 'Retur Faktur',
            badgeColor: const Color(0xFFE11D48).withValues(alpha: 0.14),
            badgeTextColor: const Color(0xFFE11D48),
            title: 'Retur Penjualan & Faktur',
            subtitle: 'Retur barang invoice transaksi atau ke supplier',
            builder: _buildReturn,
          ),
          MoreEntry(
            category: 'Operasional Kasir',
            icon: Icons.payments_outlined,
            iconColor: const Color(0xFFD97706),
            iconBg: const Color(0xFFD97706).withValues(alpha: 0.14),
            badge: 'Petty Cash',
            badgeColor: const Color(0xFFD97706).withValues(alpha: 0.14),
            badgeTextColor: const Color(0xFFD97706),
            title: 'Pengeluaran Kasir (Petty Cash)',
            subtitle: 'Pencatatan kas operasional toko harian',
            builder: _buildExpenses,
          ),

          // 2. Perangkat Keras
          MoreEntry(
            category: 'Perangkat Keras',
            icon: Icons.print_rounded,
            iconColor: const Color(0xFF6366F1),
            iconBg: const Color(0xFF6366F1).withValues(alpha: 0.14),
            badge: 'Bluetooth / LAN',
            badgeColor: const Color(0xFF6366F1).withValues(alpha: 0.14),
            badgeTextColor: const Color(0xFF6366F1),
            title: 'Printer Struk & Hardware Kasir',
            subtitle: 'Konfigurasi Bluetooth, LAN port 9100, & laci kas',
            builder: _buildPrinter,
          ),

          // 3. Bisnis & Lisensi
          MoreEntry(
            category: 'Bisnis & Lisensi',
            icon: Icons.workspace_premium_rounded,
            iconColor: const Color(0xFF8B5CF6),
            iconBg: const Color(0xFF8B5CF6).withValues(alpha: 0.14),
            badge: 'Velora Pro',
            badgeColor: const Color(0xFF8B5CF6).withValues(alpha: 0.14),
            badgeTextColor: const Color(0xFF8B5CF6),
            title: 'Paket & Langganan Toko',
            subtitle: 'Status paket Velora Pro, kuota outlet, & masa aktif',
            builder: _buildSubscription,
          ),

          // 4. Pengaturan & Akun
          MoreEntry(
            category: 'Pengaturan & Akun',
            icon: Icons.settings_outlined,
            iconColor: const Color(0xFF0EA5E9),
            iconBg: const Color(0xFF0EA5E9).withValues(alpha: 0.14),
            badge: 'Keamanan',
            badgeColor: const Color(0xFF0EA5E9).withValues(alpha: 0.14),
            badgeTextColor: const Color(0xFF0EA5E9),
            title: 'Pengaturan Akun & Keamanan',
            subtitle: 'Profil pengguna, PIN 4 digit kasir, & sesi login',
            builder: _buildSettings,
          ),
        ];
    }
  }

  static Widget _buildCustomerHome(BuildContext context) => const CustomerHomeScreen();
  static Widget _buildExpenses(BuildContext context) => const ExpensesScreen();
  static Widget _buildReturn(BuildContext context) => const ReturnScreen();
  static Widget _buildPrinter(BuildContext context) => const PrinterSettingsScreen();
  static Widget _buildSubscription(BuildContext context) => const SubscriptionScreen();
  static Widget _buildSettings(BuildContext context) => const SettingsScreen();
}
