import 'package:url_launcher/url_launcher.dart';

import '../models/cuidador.dart';
import '../models/registro_dose.dart';

/// Envia o alerta ao cuidador usando recursos do próprio celular:
/// abre o app de SMS ou o WhatsApp com a mensagem já escrita.
class AlertaService {
  static String montarMensagem({
    required String nomePaciente,
    required DoseDoDia dose,
    required bool negada,
  }) {
    final situacao = negada
        ? 'informou que NÃO tomou'
        : 'ainda não confirmou';
    return 'MedLembra: $nomePaciente $situacao a dose de '
        '${dose.nome} (${dose.dosagem}) das ${dose.horario}. '
        'Por favor, entre em contato.';
  }

  static Future<bool> enviarSms(Cuidador c, String mensagem) {
    final uri = Uri.parse(
        'sms:${c.telefone}?body=${Uri.encodeComponent(mensagem)}');
    return launchUrl(uri);
  }

  static Future<bool> enviarWhatsApp(Cuidador c, String mensagem) {
    // O WhatsApp precisa do código do país (55 = Brasil).
    final numero = c.telefone.startsWith('55') && c.telefone.length > 11
        ? c.telefone
        : '55${c.telefone}';
    final uri = Uri.parse(
        'https://wa.me/$numero?text=${Uri.encodeComponent(mensagem)}');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> ligar(Cuidador c) =>
      launchUrl(Uri.parse('tel:${c.telefone}'));
}
