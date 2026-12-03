import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cuidador.dart';
import '../services/alerta_service.dart';
import '../services/notificacao_service.dart';
import '../state/app_state.dart';
import '../utils/formatos.dart';
import 'cadastro_paciente_screen.dart';
import 'cuidador_form_screen.dart';

/// Dados do paciente e lista de cuidadores vinculados.
class CuidadoresScreen extends StatelessWidget {
  const CuidadoresScreen({super.key});

  void _abrirFormulario(BuildContext context, [Cuidador? c]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CuidadorFormScreen(cuidador: c)),
    );
  }

  Future<void> _confirmarExclusao(BuildContext context, Cuidador c) async {
    final estado = context.read<AppState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover cuidador'),
        content: Text('Remover ${c.nome} da lista de cuidadores?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remover')),
        ],
      ),
    );
    if (ok == true) await estado.removerCuidador(c.id);
  }

  Future<void> _menu(BuildContext context, String opcao) async {
    final estado = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    switch (opcao) {
      case 'teste':
        await NotificacaoService.pedirPermissao();
        await NotificacaoService.testar();
      case 'demo':
        await estado.gerarDadosDemonstracao();
        messenger.showSnackBar(const SnackBar(
            content: Text('Dados de demonstração criados. Veja o Histórico!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<AppState>();
    final p = estado.paciente;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paciente e cuidadores'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => _menu(context, v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'teste', child: Text('Testar notificação')),
              PopupMenuItem(
                  value: 'demo', child: Text('Gerar dados de demonstração')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-cuidadores',
        onPressed: () => _abrirFormulario(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Cuidador'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          if (p != null)
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: const CircleAvatar(radius: 26, child: Icon(Icons.person)),
                title: Text(p.nome, style: Theme.of(context).textTheme.titleLarge),
                subtitle: Text('${p.idade} anos • ${formatarTelefone(p.telefone)}'),
                trailing: IconButton(
                  tooltip: 'Editar meus dados',
                  icon: const Icon(Icons.edit),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CadastroPacienteScreen()),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text('Cuidadores', style: Theme.of(context).textTheme.titleMedium),
          const Text(
            'Recebem um aviso por WhatsApp ou SMS quando uma dose '
            'não é tomada ou não é confirmada.',
          ),
          const SizedBox(height: 8),
          if (estado.cuidadores.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Nenhum cuidador cadastrado.',
                  textAlign: TextAlign.center),
            ),
          for (final c in estado.cuidadores)
            Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.favorite)),
                title: Text(c.nome),
                subtitle: Text([
                  if (c.parentesco.isNotEmpty) c.parentesco,
                  formatarTelefone(c.telefone),
                ].join(' • ')),
                onTap: () => _abrirFormulario(context, c),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Ligar',
                      icon: const Icon(Icons.call),
                      onPressed: () => AlertaService.ligar(c),
                    ),
                    IconButton(
                      tooltip: 'Remover',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _confirmarExclusao(context, c),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
