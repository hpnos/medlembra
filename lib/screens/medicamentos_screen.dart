import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/medicamento.dart';
import '../state/app_state.dart';
import 'medicamento_form_screen.dart';

/// Lista de medicamentos cadastrados.
class MedicamentosScreen extends StatelessWidget {
  const MedicamentosScreen({super.key});

  void _abrirFormulario(BuildContext context, [Medicamento? m]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MedicamentoFormScreen(medicamento: m)),
    );
  }

  Future<void> _confirmarExclusao(BuildContext context, Medicamento m) async {
    final estado = context.read<AppState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir medicamento'),
        content: Text('Excluir "${m.nome}"? Os lembretes serão cancelados, '
            'mas o histórico já registrado continua salvo.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir')),
        ],
      ),
    );
    if (ok == true) await estado.removerMedicamento(m.id);
  }

  @override
  Widget build(BuildContext context) {
    final medicamentos = context.watch<AppState>().medicamentos;

    return Scaffold(
      appBar: AppBar(title: const Text('Meus remédios')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-remedios',
        onPressed: () => _abrirFormulario(context),
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
      body: medicamentos.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Nenhum remédio cadastrado.\nToque em "Adicionar" para começar.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: medicamentos.length,
              itemBuilder: (context, i) {
                final m = medicamentos[i];
                return Card(
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: const CircleAvatar(child: Icon(Icons.medication)),
                    title: Text(m.nome,
                        style: Theme.of(context).textTheme.titleMedium),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.dosagem),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            for (final h in m.horarios)
                              Chip(
                                label: Text(h),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                              ),
                          ],
                        ),
                      ],
                    ),
                    onTap: () => _abrirFormulario(context, m),
                    trailing: IconButton(
                      tooltip: 'Excluir',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _confirmarExclusao(context, m),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
