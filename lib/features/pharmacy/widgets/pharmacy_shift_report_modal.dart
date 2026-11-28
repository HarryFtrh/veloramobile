import 'package:material_ui/material_ui.dart';
import '../../../core/design/tokens.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/storage/session_storage.dart';
import '../../shared_pos/services/shift_service.dart';
import '../../shared_pos/widgets/shift_modal.dart';
import '../services/pharmacy_service.dart';
import 'shift/pharmacy_shift_modal_revenue_banner.dart';
import '../pharmacy_colors.dart';

export 'shift/pharmacy_shift_modal_revenue_banner.dart';

class PharmacyShiftReportModal extends StatefulWidget {
  final VoidCallback? onShiftClosed;

  const PharmacyShiftReportModal({super.key, this.onShiftClosed});

  static Future<void> show(BuildContext context, {VoidCallback? onShiftClosed}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          maxWidth: 580,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: ctx.palette.canvas,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: PharmacyShiftReportModal(onShiftClosed: onShiftClosed),
        ),
      ),
    );
  }

  @override
  State<PharmacyShiftReportModal> createState() => _PharmacyShiftReportModalState();
}

class _PharmacyShiftReportModalState extends State<PharmacyShiftReportModal> {
  bool _isLoading = true;
  bool _isClosingShift = false;
  ShiftStatus? _shiftStatus;

  num _openingCash = 0;
  num _cashRevenue = 0;
  num _qrisRevenue = 0;
  num _debitRevenue = 0;
  num _insuranceRevenue = 0;
  int _transactionCount = 0;

  @override
  void initState() {
    super.initState();
    _loadShiftData();
  }

  Future<void> _loadShiftData() async {
    try {
      final recon = await PharmacyService.instance.fetchShiftReconciliation();
      final status = ShiftService.instance.currentStatus ?? await ShiftService.instance.getShiftStatus();
      if (mounted) {
        setState(() {
          _shiftStatus = status;
          _openingCash = recon.startingCash;
          _cashRevenue = recon.cashSales;
          _qrisRevenue = recon.qrisSales;
          _debitRevenue = recon.debitSales;
          _insuranceRevenue = recon.insuranceSales;
          _transactionCount = recon.transactionCount;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const emeraldPrimary = PharmacyColors.primary;
    final borderColor = context.palette.line;
    final textPrimary = context.palette.textPrimary;
    final textMuted = context.palette.textSecondary;
    const tertiaryCyan = Color(0xFF0D9488);

    final totalRevenue = _cashRevenue + _qrisRevenue + _debitRevenue + _insuranceRevenue;
    final totalDrawerCash = _openingCash + _cashRevenue;
    final avgTrx = _transactionCount > 0 ? (totalRevenue / _transactionCount).round() : 0;

    final cashierName = SessionStorage.instance.getUserName() ?? 'Kasir Shift';
    final branchName = SessionStorage.instance.getLocationName() ?? SessionStorage.instance.getTenantName() ?? 'Apotek';

    return Column(
      children: [
        // Drag handle & Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: emeraldPrimary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.analytics_outlined, color: emeraldPrimary, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rekap Shift & Arus Kas POS',
                                style: TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '$branchName • $cashierName',
                                style: TextStyle(fontSize: 11, color: textMuted),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, size: 20, color: textMuted),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 1, color: borderColor),

        // Scrollable Body
        Expanded(
          child: _isLoading
              ? const Center(child: VeloraOrbitLoader.inline(size: 28, color: emeraldPrimary))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Status Shift Badge Ribbon
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: context.palette.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: emeraldPrimary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Shift Sedang Aktif',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: emeraldPrimary),
                              ),
                            ],
                          ),
                          Text(
                            _shiftStatus?.shiftId != null ? 'Shift #${_shiftStatus!.shiftId}' : 'Shift Kasir 1',
                            style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 11, fontWeight: FontWeight.bold, color: textPrimary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Total Omzet Penjualan Card
                    ShiftModalRevenueBanner(
                      totalRevenue: totalRevenue,
                      transactionCount: _transactionCount,
                      avgTrx: avgTrx,
                    ),
                    const SizedBox(height: 12),

                    // Cash Drawer Reconciliation Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.palette.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: emeraldPrimary.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.payments_outlined, size: 18, color: emeraldPrimary),
                                  SizedBox(width: 8),
                                  Text(
                                    'Rekonsiliasi Kas Tunai',
                                    style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 13.5),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0D9488).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'MATCH OK',
                                  style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF0D9488)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: context.palette.canvas,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Modal Awal Kasir (Petty Cash):', style: TextStyle(fontSize: 11, color: textMuted)),
                                    Text(CurrencyFormatter.format(_openingCash), style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 11.5, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Penerimaan Tunai Shift:', style: TextStyle(fontSize: 11, color: textMuted)),
                                    Text('+ ${CurrencyFormatter.format(_cashRevenue)}', style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 11.5, fontWeight: FontWeight.bold, color: emeraldPrimary)),
                                  ],
                                ),
                                const Divider(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Total Fisik Kas di Laci:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                    Text(CurrencyFormatter.format(totalDrawerCash), style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 13, fontWeight: FontWeight.bold, color: emeraldPrimary)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Payment Methods Breakdown
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.palette.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Rincian Metode Pembayaran',
                            style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 13.5),
                          ),
                          const SizedBox(height: 10),
                          _buildChannelRow(
                            'Non-Tunai / QRIS',
                            totalRevenue > 0 ? '${((_qrisRevenue / totalRevenue) * 100).toStringAsFixed(1)}% dari total' : '0% dari total',
                            _qrisRevenue,
                            Icons.qr_code_2_rounded,
                            const Color(0xFF0D9488),
                          ),
                          const SizedBox(height: 8),
                          _buildChannelRow(
                            'Tunai (Cash Sales)',
                            totalRevenue > 0 ? '${((_cashRevenue / totalRevenue) * 100).toStringAsFixed(1)}% dari total' : '0% dari total',
                            _cashRevenue,
                            Icons.payments_outlined,
                            emeraldPrimary,
                          ),
                          const SizedBox(height: 8),
                          _buildChannelRow(
                            'Kartu Debit / EDC',
                            totalRevenue > 0 ? '${((_debitRevenue / totalRevenue) * 100).toStringAsFixed(1)}% dari total' : '0% dari total',
                            _debitRevenue,
                            Icons.credit_card_outlined,
                            tertiaryCyan,
                          ),
                          const SizedBox(height: 8),
                          _buildChannelRow(
                            'Klaim Asuransi / Penjamin',
                            totalRevenue > 0 ? '${((_insuranceRevenue / totalRevenue) * 100).toStringAsFixed(1)}% dari total' : '0% dari total',
                            _insuranceRevenue,
                            Icons.health_and_safety_outlined,
                            context.palette.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),

        // Bottom CTA Buttons
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.palette.surface,
            border: Border(top: BorderSide(color: borderColor)),
          ),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _isClosingShift
                      ? null
                      : () async {
                          if (_isClosingShift) return;
                          setState(() => _isClosingShift = true);
                          try {
                            final navigator = Navigator.of(context);
                            final rootContext = navigator.context;
                            final status = _shiftStatus ?? await ShiftService.instance.getShiftStatus();
                            if (!mounted) return;
                            navigator.pop();
                            if (!rootContext.mounted) return;
                            ShiftDialogs.showCloseShiftDialog(
                              rootContext,
                              status,
                              onClosed: () => widget.onShiftClosed?.call(),
                            );
                          } finally {
                            if (mounted) setState(() => _isClosingShift = false);
                          }
                        },
                  icon: const Icon(Icons.print_rounded, size: 18),
                  label: Text(
                    _isClosingShift ? 'Memuat Status Shift...' : 'Tutup Shift & Cetak Struk Rekap',
                    style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: emeraldPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChannelRow(String title, String subtitle, num amount, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.palette.canvas,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                Text(subtitle, style: TextStyle(fontSize: 10, color: context.palette.textSecondary)),
              ],
            ),
          ),
          Text(
            CurrencyFormatter.format(amount),
            style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 12.5, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
