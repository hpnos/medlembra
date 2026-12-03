import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:medlembra/models/medicamento.dart';
import 'package:medlembra/models/registro_dose.dart';
import 'package:medlembra/services/storage_service.dart';
import 'package:medlembra/state/app_state.dart';
import 'package:medlembra/utils/validadores.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('pt_BR');
  });

  test('status da dose: pendente, atrasada e tomada', () async {
    final estado = AppState(StorageService());
    final hoje = DateTime.now();
    final dia = DateTime(hoje.year, hoje.month, hoje.day);

    estado.medicamentos = [
      Medicamento(
        id: 'm1',
        nome: 'Losartana',
        dosagem: '50mg',
        horarios: ['08:00'],
        criadoEm: dia.subtract(const Duration(days: 1)),
      ),
    ];

    // 08:10 -> ainda dentro da tolerância de 30 min
    var doses = estado.dosesDoDia(dia, agora: dia.add(const Duration(hours: 8, minutes: 10)));
    expect(doses.single.status, StatusDose.pendente);

    // 09:00 -> passou da tolerância
    doses = estado.dosesDoDia(dia, agora: dia.add(const Duration(hours: 9)));
    expect(doses.single.status, StatusDose.atrasada);

    // confirma que tomou
    await estado.registrarDose(doses.single, tomada: true);
    doses = estado.dosesDoDia(dia, agora: dia.add(const Duration(hours: 9)));
    expect(doses.single.status, StatusDose.tomada);
  });

  test('validações dos formulários', () {
    expect(validarTelefone('(71) 99999-8888'), isNull);
    expect(validarTelefone('1234'), isNotNull);
    expect(validarIdade('70'), isNull);
    expect(validarIdade('200'), isNotNull);
    expect(validarObrigatorio('', 'o nome'), isNotNull);
  });
}
