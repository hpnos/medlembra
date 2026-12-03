import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'cuidadores_screen.dart';
import 'historico_screen.dart';
import 'hoje_screen.dart';
import 'medicamentos_screen.dart';

/// Estrutura principal com a barra de navegação inferior (4 abas).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _aba = 0;

  static const _telas = [
    HojeScreen(),
    MedicamentosScreen(),
    HistoricoScreen(),
    CuidadoresScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Garante que os lembretes dos próximos dias estão agendados.
    context.read<AppState>().reagendarNotificacoes();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Quando o app volta para a tela (ex.: ao tocar numa notificação),
  /// atualiza os status e renova os agendamentos.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final estado = context.read<AppState>();
      estado.reagendarNotificacoes();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _aba, children: _telas),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: (i) => setState(() => _aba = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today), label: 'Hoje'),
          NavigationDestination(icon: Icon(Icons.medication), label: 'Remédios'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month), label: 'Histórico'),
          NavigationDestination(icon: Icon(Icons.group), label: 'Cuidadores'),
        ],
      ),
    );
  }
}
