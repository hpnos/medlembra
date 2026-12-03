import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/paciente.dart';
import '../services/notificacao_service.dart';
import '../state/app_state.dart';
import '../utils/formatos.dart';
import '../utils/validadores.dart';

/// Tela de cadastro (primeiro acesso) e edição dos dados do paciente.
class CadastroPacienteScreen extends StatefulWidget {
  const CadastroPacienteScreen({super.key, this.primeiroAcesso = false});

  final bool primeiroAcesso;

  @override
  State<CadastroPacienteScreen> createState() => _CadastroPacienteScreenState();
}

class _CadastroPacienteScreenState extends State<CadastroPacienteScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _idade;
  late final TextEditingController _telefone;

  @override
  void initState() {
    super.initState();
    final p = context.read<AppState>().paciente;
    _nome = TextEditingController(text: p?.nome ?? '');
    _idade = TextEditingController(text: p?.idade.toString() ?? '');
    _telefone = TextEditingController(
        text: p == null ? '' : formatarTelefone(p.telefone));
  }

  @override
  void dispose() {
    _nome.dispose();
    _idade.dispose();
    _telefone.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final estado = context.read<AppState>();
    final navigator = Navigator.of(context);

    await estado.salvarPaciente(Paciente(
      nome: _nome.text.trim(),
      idade: int.parse(_idade.text.trim()),
      telefone: somenteDigitos(_telefone.text),
    ));

    if (widget.primeiroAcesso) {
      // No primeiro acesso já pedimos a permissão de notificação.
      await NotificacaoService.pedirPermissao();
    } else {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.primeiroAcesso ? 'Bem-vindo ao MedLembra' : 'Meus dados'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (widget.primeiroAcesso) ...[
                Icon(Icons.medication_rounded,
                    size: 80, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 12),
                Text(
                  'Vamos começar com alguns dados do paciente.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
              ],
              TextFormField(
                controller: _nome,
                decoration: const InputDecoration(
                  labelText: 'Nome completo',
                  prefixIcon: Icon(Icons.person),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (v) => validarObrigatorio(v, 'o nome', minimo: 3),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _idade,
                decoration: const InputDecoration(
                  labelText: 'Idade',
                  prefixIcon: Icon(Icons.cake),
                ),
                keyboardType: TextInputType.number,
                validator: validarIdade,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telefone,
                decoration: const InputDecoration(
                  labelText: 'Telefone com DDD',
                  hintText: '(71) 99999-8888',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: validarTelefone,
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _salvar,
                icon: const Icon(Icons.check),
                label: Text(widget.primeiroAcesso ? 'Começar' : 'Salvar'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
