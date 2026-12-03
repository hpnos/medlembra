import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/medicamento.dart';
import '../state/app_state.dart';
import '../utils/formatos.dart';
import '../utils/validadores.dart';

/// Formulário para cadastrar ou editar um medicamento.
class MedicamentoFormScreen extends StatefulWidget {
  const MedicamentoFormScreen({super.key, this.medicamento});

  /// null = novo cadastro; preenchido = edição.
  final Medicamento? medicamento;

  @override
  State<MedicamentoFormScreen> createState() => _MedicamentoFormScreenState();
}

class _MedicamentoFormScreenState extends State<MedicamentoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _dosagem;
  late final TextEditingController _observacao;
  late List<String> _horarios;
  String? _erroHorarios;

  bool get _editando => widget.medicamento != null;

  @override
  void initState() {
    super.initState();
    final m = widget.medicamento;
    _nome = TextEditingController(text: m?.nome ?? '');
    _dosagem = TextEditingController(text: m?.dosagem ?? '');
    _observacao = TextEditingController(text: m?.observacao ?? '');
    _horarios = [...?m?.horarios];
  }

  @override
  void dispose() {
    _nome.dispose();
    _dosagem.dispose();
    _observacao.dispose();
    super.dispose();
  }

  /// Abre o relógio do celular para escolher um horário (formato 24h).
  Future<void> _adicionarHorario() async {
    final escolhido = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      helpText: 'Horário da dose',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (escolhido == null) return;

    final h = formatarHora(escolhido.hour, escolhido.minute);
    if (_horarios.contains(h)) {
      setState(() => _erroHorarios = 'O horário $h já foi adicionado');
      return;
    }
    setState(() {
      _horarios
        ..add(h)
        ..sort();
      _erroHorarios = null;
    });
  }

  Future<void> _salvar() async {
    final formOk = _formKey.currentState!.validate();
    if (_horarios.isEmpty) {
      setState(() => _erroHorarios = 'Adicione pelo menos um horário');
    }
    if (!formOk || _horarios.isEmpty) return;

    final navigator = Navigator.of(context);
    await context.read<AppState>().salvarMedicamento(Medicamento(
          id: widget.medicamento?.id ?? novoId(),
          nome: _nome.text.trim(),
          dosagem: _dosagem.text.trim(),
          horarios: _horarios,
          observacao: _observacao.text.trim(),
          criadoEm: widget.medicamento?.criadoEm ?? DateTime.now(),
        ));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar remédio' : 'Novo remédio'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _nome,
                decoration: const InputDecoration(
                  labelText: 'Nome do remédio',
                  hintText: 'Ex.: Losartana',
                  prefixIcon: Icon(Icons.medication),
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: (v) => validarObrigatorio(v, 'o nome do remédio', minimo: 2),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dosagem,
                decoration: const InputDecoration(
                  labelText: 'Dosagem',
                  hintText: 'Ex.: 1 comprimido de 50mg',
                  prefixIcon: Icon(Icons.scale),
                ),
                validator: (v) => validarObrigatorio(v, 'a dosagem'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _observacao,
                decoration: const InputDecoration(
                  labelText: 'Observação (opcional)',
                  hintText: 'Ex.: tomar após o almoço',
                  prefixIcon: Icon(Icons.notes),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              Text('Horários', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final h in _horarios)
                    InputChip(
                      label: Text(h, style: const TextStyle(fontSize: 18)),
                      avatar: const Icon(Icons.alarm),
                      onDeleted: () => setState(() => _horarios.remove(h)),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.add),
                    label: const Text('Adicionar horário'),
                    onPressed: _adicionarHorario,
                  ),
                ],
              ),
              if (_erroHorarios != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_erroHorarios!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: _salvar,
                icon: const Icon(Icons.save),
                label: const Text('Salvar'),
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
