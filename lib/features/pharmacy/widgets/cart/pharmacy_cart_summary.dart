import 'package:material_ui/material_ui.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/utils/currency_formatter.dart';
/// Ringkasan Finansial & CTA Pembayaran di Bagian Bawah Keranjang Apotek
class PharmacyCartSummary extends StatelessWidget {
  final int totalQty;
  final num subtotal;
  final num effectiveTuslah;
  final bool taxEnabled;
  final double taxRate;
  final String taxName;
  final bool taxInclusive;
  final num taxAmount;
  final num grandTotal;
  final bool hasItems;
  final VoidCallback onProceedToPayment;

  const PharmacyCartSummary({
    super.key,
    required this.totalQty,
    required this.subtotal,
    required this.effectiveTuslah,
    required this.taxEnabled,
    required this.taxRate,
    required this.taxName,
    required this.taxInclusive,
    required this.taxAmount,
    required this.grandTotal,
    required this.hasItems,
    required this.onProceedToPayment,
  });

  @override
  Widget build(BuildContext context) {
    const primaryEmerald = Color(0xFF059669);
    final borderColor = context.palette.line;
    final textPrimary = context.palette.textPrimary;
    final textMuted = context.palette.textSecondary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.palette.surface,
        border: Border(top: BorderSide(color: borderColor, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal ($totalQty item)', style: TextStyle(color: textMuted, fontSize: 11.5)),
              Text(
                CurrencyFormatter.format(subtotal),
                style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 3),
          if (effectiveTuslah > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tuslah & Embalase Resep', style: TextStyle(color: textMuted, fontSize: 11.5)),
                Text(
                  CurrencyFormatter.format(effectiveTuslah),
                  style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 3),
          ],
          if (taxEnabled && taxRate > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$taxName (${(taxRate * 100).toStringAsFixed(0)}%${taxInclusive ? " Termasuk" : ""})',
                  style: TextStyle(color: textMuted, fontSize: 11),
                ),
                Text(
                  CurrencyFormatter.format(taxAmount),
                  style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 11, color: context.palette.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 3),
          ],
          const SizedBox(height: 10),

          // Grand Total Hero Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF047857), Color(0xFF0D9488)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: primaryEmerald.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL TAGIHAN',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9.5,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.bold,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      CurrencyFormatter.format(grandTotal),
                      style: const TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: context.palette.surface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$totalQty Item',
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Action Button: Lanjut ke Pembayaran (Target Sentuh Minimal 48dp & Aksesibilitas WCAG)
          Semantics(
            button: true,
            label: hasItems ? 'Lanjut ke Pembayaran Kasir' : 'Keranjang Kasir Masih Kosong',
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: hasItems ? onProceedToPayment : null,
                icon: const Icon(Icons.payments_rounded, size: 20),
                label: Text(
                  hasItems
                      ? 'Lanjut ke Pembayaran'
                      : 'Keranjang Masih Kosong',
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.palette.textPrimary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: context.palette.line,
                  disabledForegroundColor: context.palette.textTertiary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: hasItems ? 2 : 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
