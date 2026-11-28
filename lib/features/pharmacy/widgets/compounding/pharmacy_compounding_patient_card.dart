import 'package:material_ui/material_ui.dart';
import '../../../../core/design/tokens.dart';
import '../../pharmacy_colors.dart';

/// Patient context and recipe banner for compounding workstation
class CompoundingPatientRecipeCard extends StatelessWidget {
  final String selectedPatient;
  final String dosageForm;
  final int packageCount;
  final bool isDtd;
  final String signa;

  const CompoundingPatientRecipeCard({
    super.key,
    required this.selectedPatient,
    required this.dosageForm,
    required this.packageCount,
    required this.isDtd,
    required this.signa,
  });

  @override
  Widget build(BuildContext context) {
    const emeraldPrimary = PharmacyColors.primary;
    final textPrimary = context.palette.textPrimary;
    final textMuted = context.palette.textSecondary;
    final borderColor = context.palette.line;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pasien Tujuan:', style: TextStyle(fontSize: 11, color: textMuted)),
                  Text(
                    selectedPatient,
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  dosageForm,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: emeraldPrimary,
                  ),
                ),
              ),
            ],
          ),
          Divider(height: 18, color: context.palette.surfaceMuted),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Jumlah Sediaan Racik:', style: TextStyle(fontSize: 11, color: textMuted)),
                    const SizedBox(height: 2),
                    Text(
                      '$packageCount Bungkus (da in pulv no. XV)',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: textPrimary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.32), width: 0.8),
                ),
                child: Text(
                  isDtd ? 'Metode: d.t.d (Dosis Tunggal)' : 'Metode: Non-dtd (Bagi Rata)',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6D28D9)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Signa: $signa',
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0D9488),
            ),
          ),
        ],
      ),
    );
  }
}
