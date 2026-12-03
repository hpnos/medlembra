import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/registro_dose.dart';
import '../state/app_state.dart';
import '../utils/formatos.dart';
import '../widgets/avisar_cuidador.dart';
import '../widgets/status_dose.dart';

/// Tela inicial: doses de hoje com os botões "Tomei" / "Não tomei".
class HojeScreen extends StatefulWidget {
  const HojeScreen({super.key});

  @override
  State<HojeScreen> createState() => _HojeScreenState();
}

class _HojeScreenState extends State<HojeScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Atualiza a cada minuto para uma dose virar "não confirmada" sozinha.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _naoTomei(DoseDoDia dose) async {
    final estado = context.read<AppState>();
    await estado.registrarDose(dose, tomada: false);
    if (!mounted) return;

    final avisar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dose não tomada'),
        content: const Text('Deseja avisar um cuidador?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Agora não'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Avisar'),
          ),
        ],
      ),
    );
    if (avisar == true && mounted) {
      final atualizada = estado
          .dosesDoDia(DateTime.now())
          .firstWhere((d) =>
              d.medicamentoId == dose.medicamentoId && d.horario == dose.horario);
      await mostrarAvisarCuidador(context, atualizada);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<AppState>();
    final hoje = DateTime.now();
    final doses = estado.dosesDoDia(hoje);
    final tomadas = doses.where((d) => d.status == StatusDose.tomada).length;
    final primeiroNome = (estado.paciente?.nome ?? '').split(' ').first;

    return Scaffold(
      appBar: AppBar(title: const Text('MedLembra')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Olá, $primeiroNome!',
              style: Theme.of(context).textTheme.headlineSmall),
          Text(dataPorExtenso(hoje),
              style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          if (doses.isNotEmpty) _Progresso(tomadas: tomadas, total: doses.length),
          const SizedBox(height: 8),
          if (doses.isEmpty)
            const _Vazio()
          else
            for (final dose in doses)
              _CartaoDose(
                dose: dose,
                onTomei: () => estado.registrarDose(dose, tomada: true),
                onNaoTomei: () => _naoTomei(dose),
                onDesfazer: () => estado.desfazerRegistro(dose),
                onAvisar: () => mostrarAvisarCuidador(context, dose),
              ),
        ],
      ),
    );
  }
}

class _Progresso extends StatelessWidget {
  const _Progresso({required this.tomadas, required this.total});

  final int tomadas;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$tomadas de $total doses tomadas hoje',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: total == 0 ? 0 : tomadas / total,
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartaoDose extends StatelessWidget {
  const _CartaoDose({
    required this.dose,
    required this.onTomei,
    required this.onNaoTomei,
    required this.onDesfazer,
    required this.onAvisar,
  });

  final DoseDoDia dose;
  final VoidCallback onTomei;
  final VoidCallback onNaoTomei;
  final VoidCallback onDesfazer;
  final VoidCallback onAvisar;

  @override
  Widget build(BuildContext context) {
    final respondida =
        dose.status == StatusDose.tomada || dose.status == StatusDose.naoTomada;
    final precisaAviso =
        dose.status == StatusDose.atrasada || dose.status == StatusDose.naoTomada;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: dose.status.cor.withValues(alpha: 0.5), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(dose.horario,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dose.nome,
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(dose.dosagem),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            StatusChip(dose.status),
            const SizedBox(height: 12),
            if (!respondida)
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onTomei,
                      icon: const Icon(Icons.check),
                      label: const Text('Tomei'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onNaoTomei,
                      icon: const Icon(Icons.close),
                      label: const Text('Não tomei'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
                  ),
                ],
              )
            else
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onDesfazer,
                  icon: const Icon(Icons.undo),
                  label: const Text('Desfazer'),
                ),
              ),
            if (precisaAviso) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: onAvisar,
                  icon: const Icon(Icons.notification_important),
                  label: const Text('Avisar cuidador'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Vazio extends StatelessWidget {
  const _Vazio();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.medication_outlined,
              size: 72, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          const Text(
            'Nenhuma dose para hoje.\n'
            'Cadastre seus remédios na aba "Remédios".',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
