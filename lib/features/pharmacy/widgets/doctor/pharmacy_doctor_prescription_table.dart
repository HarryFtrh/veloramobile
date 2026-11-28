import 'package:material_ui/material_ui.dart';
import '../../../../core/design/tokens.dart';
import '../../pharmacy_colors.dart';

/// Doctor prescription table for adding, displaying, and removing prescribed items
class DoctorPrescriptionTable extends StatelessWidget {
  final List<Map<String, String>> prescribedItems;
  final VoidCallback onAddDrug;
  final ValueChanged<Map<String, String>> onRemoveDrug;

  const DoctorPrescriptionTable({
    super.key,
    required this.prescribedItems,
    required this.onAddDrug,
    required this.onRemoveDrug,
  });

  @override
  Widget build(BuildContext context) {
    const emeraldPrimary = PharmacyColors.primary;
    final textPrimary = context.palette.textPrimary;
    final textMuted = context.palette.textSecondary;
    final borderColor = context.palette.line;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'e-Resep Elektronik Obat (R/)',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                  color: textPrimary,
                ),
              ),
              InkWell(
                onTap: onAddDrug,
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: emeraldPrimary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_circle_outline_rounded, size: 14, color: emeraldPrimary),
                      SizedBox(width: 4),
                      Text('+ Tambah Obat', style: TextStyle(fontSize: 11, color: emeraldPrimary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (prescribedItems.isNotEmpty)
            ...prescribedItems.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.palette.canvas,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.medication_rounded, size: 18, color: emeraldPrimary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text('Signa: ${item['signa']}', style: TextStyle(fontSize: 11, color: textMuted)),
                        ],
                      ),
                    ),
                    Text(
                      item['dose'] ?? '',
                      style: TextStyle(fontFamily: 'JetBrains Mono', fontWeight: FontWeight.bold, fontSize: 11.5, color: textPrimary),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFBA1A1A)),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => onRemoveDrug(item),
                    ),
                  ],
                ),
              );
            })
          else
            Container(
              padding: const EdgeInsets.all(20),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(Icons.edit_note_rounded, size: 36, color: context.palette.textTertiary),
                  const SizedBox(height: 6),
                  Text('Belum ada resep obat tertulis.', style: TextStyle(fontSize: 12, color: textMuted)),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: onAddDrug,
                    icon: const Icon(Icons.add, size: 14),
                    label: const Text('Tulis Resep Obat', style: TextStyle(fontSize: 11.5)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: emeraldPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
