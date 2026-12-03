import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/formatos.dart';

/// Calendário mensal simples, feito com uma grade de 7 colunas.
/// [corDoDia] devolve a cor de fundo de cada dia (ou null para sem cor).
class CalendarioMensal extends StatelessWidget {
  const CalendarioMensal({
    super.key,
    required this.mes,
    required this.selecionado,
    required this.corDoDia,
    required this.onSelecionar,
    required this.onMudarMes,
  });

  final DateTime mes; // qualquer dia do mês exibido
  final DateTime selecionado;
  final Color? Function(DateTime dia) corDoDia;
  final ValueChanged<DateTime> onSelecionar;
  final ValueChanged<int> onMudarMes; // -1 = anterior, +1 = próximo

  static const _semana = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final primeiro = DateTime(mes.year, mes.month, 1);
    final diasNoMes = DateTime(mes.year, mes.month + 1, 0).day;
    final vazios = primeiro.weekday % 7; // domingo = 0
    final hoje = DateTime.now();
    final titulo = DateFormat('MMMM yyyy', 'pt_BR').format(primeiro);

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Mês anterior',
              onPressed: () => onMudarMes(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                titulo[0].toUpperCase() + titulo.substring(1),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              tooltip: 'Próximo mês',
              onPressed: () => onMudarMes(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final d in _semana)
              Expanded(
                child: Text(d,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: vazios + diasNoMes,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemBuilder: (context, i) {
            if (i < vazios) return const SizedBox.shrink();
            final dia = DateTime(mes.year, mes.month, i - vazios + 1);
            final cor = corDoDia(dia);
            final ehSelecionado = mesmoDia(dia, selecionado);
            final ehHoje = mesmoDia(dia, hoje);

            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => onSelecionar(dia),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cor?.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(10),
                  border: ehSelecionado
                      ? Border.all(
                          color: Theme.of(context).colorScheme.primary, width: 3)
                      : ehHoje
                          ? Border.all(
                              color: Theme.of(context).colorScheme.outline)
                          : null,
                ),
                child: Text(
                  '${dia.day}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: ehHoje ? FontWeight.bold : FontWeight.normal,
                    color: cor != null ? Colors.white : null,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
