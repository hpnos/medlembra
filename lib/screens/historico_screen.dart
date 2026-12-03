import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../utils/formatos.dart';
import '../widgets/calendario_mensal.dart';
import '../widgets/status_dose.dart';

/// Histórico de adesão ao tratamento em forma de calendário.
class HistoricoScreen extends StatefulWidget {
  const HistoricoScreen({super.key});

  @override
  State<HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends State<HistoricoScreen> {
  DateTime _mes = DateTime.now();
  DateTime _selecionado = DateTime.now();

  /// Verde = tomou tudo, amarelo = parcial, vermelho = não tomou nada.
  Color? _cor(ResumoDia r) {
    if (r.tomadas == 0 && r.perdidas == 0) return null; // sem dados ainda
    if (r.perdidas == 0) return Colors.green.shade600;
    if (r.tomadas == 0) return Colors.red.shade600;
    return Colors.amber.shade700;
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<AppState>();
    final hoje = DateTime.now();

    // Taxa de adesão do mês exibido (só dias até hoje).
    var tomadasMes = 0, perdidasMes = 0;
    final diasNoMes = DateTime(_mes.year, _mes.month + 1, 0).day;
    for (var d = 1; d <= diasNoMes; d++) {
      final dia = DateTime(_mes.year, _mes.month, d);
      if (dia.isAfter(hoje)) break;
      final r = estado.resumoDoDia(dia);
      tomadasMes += r.tomadas;
      perdidasMes += r.perdidas;
    }
    final totalMes = tomadasMes + perdidasMes;
    final adesao = totalMes == 0 ? null : (tomadasMes * 100 / totalMes).round();

    final doses = estado.dosesDoDia(_selecionado);

    return Scaffold(
      appBar: AppBar(title: const Text('Histórico de adesão')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: CalendarioMensal(
                mes: _mes,
                selecionado: _selecionado,
                corDoDia: (dia) =>
                    dia.isAfter(hoje) ? null : _cor(estado.resumoDoDia(dia)),
                onSelecionar: (dia) => setState(() => _selecionado = dia),
                onMudarMes: (delta) => setState(
                    () => _mes = DateTime(_mes.year, _mes.month + delta, 1)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            children: [
              _Legenda(Colors.green, 'Tudo tomado'),
              _Legenda(Colors.amber, 'Parcial'),
              _Legenda(Colors.red, 'Nada tomado'),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.insights, size: 32),
              title: const Text('Adesão no mês'),
              trailing: Text(
                adesao == null ? '--' : '$adesao%',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(dataPorExtenso(_selecionado),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (doses.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Nenhuma dose neste dia.', textAlign: TextAlign.center),
            ),
          for (final d in doses)
            Card(
              child: ListTile(
                leading: Text(d.horario,
                    style: Theme.of(context).textTheme.titleMedium),
                title: Text(d.nome),
                subtitle: Text(d.dosagem),
                trailing: StatusChip(d.status),
              ),
            ),
        ],
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda(this.cor, this.texto);

  final Color cor;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
              color: cor, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 4),
        Text(texto),
      ],
    );
  }
}
