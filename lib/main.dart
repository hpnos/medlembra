import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/cadastro_paciente_screen.dart';
import 'screens/home_shell.dart';
import 'services/notificacao_service.dart';
import 'services/storage_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Datas em português (ex.: "quarta-feira, 25 de novembro").
  Intl.defaultLocale = 'pt_BR';
  await initializeDateFormatting('pt_BR');

  await NotificacaoService.inicializar();

  // Carrega os dados salvos no celular antes de abrir a primeira tela.
  final estado = AppState(StorageService());
  await estado.carregar();

  runApp(
    ChangeNotifierProvider.value(
      value: estado,
      child: const MedLembraApp(),
    ),
  );
}

class MedLembraApp extends StatelessWidget {
  const MedLembraApp({super.key});

  @override
  Widget build(BuildContext context) {
    final temPaciente = context.select<AppState, bool>((s) => s.temPaciente);

    return MaterialApp(
      title: 'MedLembra',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      // Português do Brasil nos componentes (ex.: seletor de hora).
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // Primeiro acesso: cadastro do paciente. Depois: tela principal.
      home: temPaciente
          ? const HomeShell()
          : const CadastroPacienteScreen(primeiroAcesso: true),
    );
  }
}
