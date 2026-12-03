import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medlembra/main.dart';
import 'package:medlembra/services/storage_service.dart';
import 'package:medlembra/state/app_state.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Teste de "fumaça": abre todas as telas para garantir que nada quebra.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Intl.defaultLocale = 'pt_BR';
    await initializeDateFormatting('pt_BR');
  });

  testWidgets('fluxo completo pelas telas', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final estado = AppState(StorageService());
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: estado,
      child: const MedLembraApp(),
    ));
    await tester.pumpAndSettle();

    // 1) Cadastro do paciente com validação
    expect(find.text('Bem-vindo ao MedLembra'), findsOneWidget);
    await tester.tap(find.text('Começar'));
    await tester.pumpAndSettle();
    expect(find.text('Informe o nome'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'José da Silva');
    await tester.enterText(find.byType(TextFormField).at(1), '72');
    await tester.enterText(find.byType(TextFormField).at(2), '71999998888');
    await tester.runAsync(() async {
      await tester.tap(find.text('Começar'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.text('Olá, José!'), findsOneWidget);

    // 2) Dados de demonstração e todas as abas
    await tester.runAsync(() => estado.gerarDadosDemonstracao());
    await tester.pumpAndSettle();
    expect(find.text('Losartana'), findsWidgets);

    await tester.tap(find.text('Remédios'));
    await tester.pumpAndSettle();
    expect(find.text('Meus remédios'), findsOneWidget);

    await tester.tap(find.text('Histórico'));
    await tester.pumpAndSettle();
    expect(find.text('Adesão no mês'), findsOneWidget);

    await tester.tap(find.text('Cuidadores').last);
    await tester.pumpAndSettle();
    expect(find.text('Maria (filha)'), findsOneWidget);

    // 3) Formulário de cuidador (validação)
    await tester.tap(find.text('Cuidador'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Informe o telefone'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // 4) Formulário de remédio (exige horário)
    await tester.tap(find.text('Remédios'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Dipirona');
    await tester.enterText(find.byType(TextFormField).at(1), '1 comprimido');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Adicione pelo menos um horário'), findsOneWidget);
  });
}
