/// Situação de uma dose.
enum StatusDose {
  tomada, // paciente confirmou que tomou
  naoTomada, // paciente informou que NÃO tomou
  atrasada, // passou do horário + tolerância e ninguém confirmou
  pendente, // ainda está dentro do prazo
}

/// Registro gravado quando o paciente confirma (ou nega) uma dose.
/// É a base do histórico de adesão.
class RegistroDose {
  final String medicamentoId;
  final String nomeMedicamento;
  final String dosagem;
  final String data; // "yyyy-MM-dd"
  final String horario; // "HH:mm"
  final bool tomada;
  final DateTime registradoEm;

  const RegistroDose({
    required this.medicamentoId,
    required this.nomeMedicamento,
    required this.dosagem,
    required this.data,
    required this.horario,
    required this.tomada,
    required this.registradoEm,
  });

  /// Identifica uma dose de forma única: remédio + dia + horário.
  String get chave => chaveDose(medicamentoId, data, horario);

  Map<String, dynamic> toJson() => {
        'medicamentoId': medicamentoId,
        'nomeMedicamento': nomeMedicamento,
        'dosagem': dosagem,
        'data': data,
        'horario': horario,
        'tomada': tomada,
        'registradoEm': registradoEm.toIso8601String(),
      };

  factory RegistroDose.fromJson(Map<String, dynamic> json) => RegistroDose(
        medicamentoId: json['medicamentoId'] as String,
        nomeMedicamento: json['nomeMedicamento'] as String,
        dosagem: json['dosagem'] as String,
        data: json['data'] as String,
        horario: json['horario'] as String,
        tomada: json['tomada'] as bool,
        registradoEm: DateTime.parse(json['registradoEm'] as String),
      );
}

String chaveDose(String medicamentoId, String data, String horario) =>
    '$medicamentoId|$data|$horario';

/// Uma dose "programada" para um dia (calculada a partir dos medicamentos),
/// junto com seu status atual. Usada nas telas Hoje e Histórico.
class DoseDoDia {
  final String medicamentoId;
  final String nome;
  final String dosagem;
  final String horario;
  final DateTime dataHora;
  final StatusDose status;

  const DoseDoDia({
    required this.medicamentoId,
    required this.nome,
    required this.dosagem,
    required this.horario,
    required this.dataHora,
    required this.status,
  });
}
