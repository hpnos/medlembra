/// Medicamento cadastrado, com sua dosagem e os horários do dia em que
/// deve ser tomado (ex.: ["08:00", "20:00"]).
class Medicamento {
  final String id;
  final String nome;
  final String dosagem; // ex.: "1 comprimido de 50mg"
  final List<String> horarios; // formato "HH:mm", em ordem
  final String observacao;
  final DateTime criadoEm;

  const Medicamento({
    required this.id,
    required this.nome,
    required this.dosagem,
    required this.horarios,
    this.observacao = '',
    required this.criadoEm,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'dosagem': dosagem,
        'horarios': horarios,
        'observacao': observacao,
        'criadoEm': criadoEm.toIso8601String(),
      };

  factory Medicamento.fromJson(Map<String, dynamic> json) => Medicamento(
        id: json['id'] as String,
        nome: json['nome'] as String,
        dosagem: json['dosagem'] as String,
        horarios: List<String>.from(json['horarios'] as List),
        observacao: (json['observacao'] ?? '') as String,
        criadoEm: DateTime.parse(json['criadoEm'] as String),
      );
}
