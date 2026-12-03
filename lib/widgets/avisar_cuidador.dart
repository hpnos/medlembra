import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/registro_dose.dart';
import '../services/alerta_service.dart';
import '../state/app_state.dart';
import '../utils/formatos.dart';

/// Abre um painel para escolher o cuidador e o meio (SMS ou WhatsApp)
/// para avisar sobre uma dose não tomada / não confirmada.
Future<void> mostrarAvisarCuidador(BuildContext context, DoseDoDia dose) {
  final estado = context.read<AppState>();
  final mensagem = AlertaService.montarMensagem(
    nomePaciente: estado.paciente?.nome ?? 'O paciente',
    dose: dose,
    negada: dose.status == StatusDose.naoTomada,
  );

  return showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final cuidadores = estado.cuidadores;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Avisar cuidador',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(mensagem),
              ),
              const SizedBox(height: 12),
              if (cuidadores.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Nenhum cuidador cadastrado. '
                    'Cadastre um na aba "Cuidadores".',
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final c in cuidadores)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.nome,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(formatarTelefone(c.telefone)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => _enviar(context,
                                    () => AlertaService.enviarWhatsApp(c, mensagem)),
                                icon: const Icon(Icons.chat),
                                label: const Text('WhatsApp'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _enviar(context,
                                    () => AlertaService.enviarSms(c, mensagem)),
                                icon: const Icon(Icons.sms),
                                label: const Text('SMS'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> _enviar(BuildContext context, Future<bool> Function() acao) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  bool abriu;
  try {
    abriu = await acao();
  } catch (_) {
    abriu = false;
  }
  navigator.pop();
  if (!abriu) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Não foi possível abrir o aplicativo.')),
    );
  }
}
