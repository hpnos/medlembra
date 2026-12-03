import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cuidador.dart';
import '../state/app_state.dart';
import '../utils/formatos.dart';
import '../utils/validadores.dart';

/// Formulário de cadastro/edição de cuidador.
class CuidadorFormScreen extends StatefulWidget {
  const CuidadorFormScreen({super.key, this.cuidador});

  final Cuidador? cuidador;

  @override
  State<CuidadorFormScreen> createState() => _CuidadorFormScreenState();
}

class _CuidadorFormScreenState extends State<CuidadorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _telefone;
  late final TextEditingController _parentesco;

  @override
  void initState() {
    super.initState();
    final c = widget.cuidador;
    _nome = TextEditingController(text: c?.nome ?? '');
    _telefone = TextEditingController(
        text: c == null ? '' : formatarTelefone(c.telefone));
    _parentesco = TextEditingController(text: c?.parentesco ?? '');
  }

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _parentesco.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    await context.read<AppState>().salvarCuidador(Cuidador(
          id: widget.cuidador?.id ?? novoId(),
          nome: _nome.text.trim(),
          telefone: somenteDigitos(_telefone.text),
          parentesco: _parentesco.text.trim(),
        ));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cuidador == null ? 'Novo cuidador' : 'Editar cuidador'),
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
                  labelText: 'Nome',
                  prefixIcon: Icon(Icons.person),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (v) => validarObrigatorio(v, 'o nome', minimo: 2),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telefone,
                decoration: const InputDecoration(
                  labelText: 'Telefone / WhatsApp com DDD',
                  hintText: '(71) 99999-8888',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: validarTelefone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _parentesco,
                decoration: const InputDecoration(
                  labelText: 'Parentesco (opcional)',
                  hintText: 'Ex.: Filha, Enfermeiro',
                  prefixIcon: Icon(Icons.family_restroom),
                ),
                textCapitalization: TextCapitalization.sentences,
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
