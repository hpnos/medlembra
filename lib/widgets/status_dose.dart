import 'package:material_ui/material_ui.dart';

import '../models/registro_dose.dart';

/// Cor, ícone e texto de cada status (usado em várias telas).
extension StatusDoseVisual on StatusDose {
  Color get cor => switch (this) {
        StatusDose.tomada => Colors.green.shade600,
        StatusDose.naoTomada => Colors.red.shade600,
        StatusDose.atrasada => Colors.orange.shade700,
        StatusDose.pendente => Colors.blueGrey,
      };

  IconData get icone => switch (this) {
        StatusDose.tomada => Icons.check_circle,
        StatusDose.naoTomada => Icons.cancel,
        StatusDose.atrasada => Icons.warning_amber_rounded,
        StatusDose.pendente => Icons.schedule,
      };

  String get texto => switch (this) {
        StatusDose.tomada => 'Tomada',
        StatusDose.naoTomada => 'Não tomada',
        StatusDose.atrasada => 'Não confirmada',
        StatusDose.pendente => 'Pendente',
      };
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final StatusDose status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icone, size: 16, color: status.cor),
          const SizedBox(width: 4),
          Text(status.texto,
              style: TextStyle(color: status.cor, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
