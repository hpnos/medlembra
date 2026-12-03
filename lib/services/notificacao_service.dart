import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/medicamento.dart';
import '../models/registro_dose.dart';
import '../utils/formatos.dart';

/// Cuida das notificações locais agendadas:
///  1) LEMBRETE no horário da dose;
///  2) ALERTA de "dose não confirmada" depois da tolerância (ex.: 30 min),
///     que leva o paciente a avisar o cuidador.
///
/// Estratégia simples: sempre que algo muda (remédio cadastrado, dose
/// confirmada, app aberto) cancelamos tudo e agendamos de novo os próximos
/// [diasAgendados] dias. Assim nunca sobra notificação de dose já confirmada.
class NotificacaoService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const diasAgendados = 7;

  static const _canalLembrete = AndroidNotificationDetails(
    'lembretes',
    'Lembretes de medicamento',
    channelDescription: 'Avisa na hora de tomar cada medicamento',
    importance: Importance.max,
    priority: Priority.high,
  );

  static const _canalAlerta = AndroidNotificationDetails(
    'alertas',
    'Doses não confirmadas',
    channelDescription: 'Avisa quando uma dose passou do horário sem confirmação',
    importance: Importance.max,
    priority: Priority.high,
  );

  /// Chamado uma vez no main(), antes de abrir o app.
  static Future<void> inicializar() async {
    tz.initializeTimeZones();
    try {
      final fuso = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(fuso.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
  }

  /// Pede a permissão de notificação (obrigatória no Android 13+).
  static Future<void> pedirPermissao() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Não foi possível pedir permissão: $e');
    }
  }

  /// Usa alarme exato quando o sistema permite; senão, o modo aproximado.
  static Future<AndroidScheduleMode> _modoAgendamento() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final podeExato = await android?.canScheduleExactNotifications() ?? false;
    return podeExato
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  /// Cancela tudo e agenda novamente lembretes e alertas.
  /// [jaRespondida] diz se uma dose (pela chave) já foi confirmada/negada.
  static Future<void> reagendar({
    required List<Medicamento> medicamentos,
    required bool Function(String chave) jaRespondida,
    required int toleranciaMinutos,
  }) async {
    await _plugin.cancelAll();
    final modo = await _modoAgendamento();
    final agora = tz.TZDateTime.now(tz.local);
    var id = 0;

    for (var d = 0; d < diasAgendados; d++) {
      final dia = DateTime(agora.year, agora.month, agora.day + d);
      for (final med in medicamentos) {
        for (final horario in med.horarios) {
          final chave = chaveDose(med.id, formatarData(dia), horario);
          if (jaRespondida(chave)) continue;

          final dh = juntarDataHora(dia, horario);
          if (!dh.isAfter(med.criadoEm)) continue;

          final hora = tz.TZDateTime(
              tz.local, dh.year, dh.month, dh.day, dh.hour, dh.minute);
          final horaAlerta = hora.add(Duration(minutes: toleranciaMinutos));

          if (hora.isAfter(agora)) {
            await _plugin.zonedSchedule(
              id: id++,
              title: '💊 Hora do remédio: ${med.nome}',
              body: '${med.dosagem} às $horario. Toque para confirmar.',
              scheduledDate: hora,
              notificationDetails:
                  const NotificationDetails(android: _canalLembrete),
              androidScheduleMode: modo,
              payload: chave,
            );
          }
          if (horaAlerta.isAfter(agora)) {
            await _plugin.zonedSchedule(
              id: id++,
              title: '⚠️ Dose não confirmada: ${med.nome}',
              body: 'A dose das $horario ainda não foi confirmada. '
                  'Toque para confirmar ou avisar seu cuidador.',
              scheduledDate: horaAlerta,
              notificationDetails:
                  const NotificationDetails(android: _canalAlerta),
              androidScheduleMode: modo,
              payload: chave,
            );
          }
        }
      }
    }
  }

  /// Mostra uma notificação na hora (usado no botão de teste).
  static Future<void> testar() async {
    await _plugin.show(
      id: 999999,
      title: '💊 MedLembra',
      body: 'As notificações estão funcionando!',
      notificationDetails: const NotificationDetails(android: _canalLembrete),
    );
  }
}
