/// Cuidador ou familiar vinculado ao paciente.
/// Recebe o alerta (por SMS ou WhatsApp) quando uma dose não é confirmada.
class Cuidador {
  final String id;
  final String nome;
  final String telefone; // somente dígitos, com DDD. Ex.: 71999998888
  final String parentesco;

  const Cuidador({
    required this.id,
    required this.nome,
    required this.telefone,
    required this.parentesco,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'telefone': telefone,
        'parentesco': parentesco,
      };

  factory Cuidador.fromJson(Map<String, dynamic> json) => Cuidador(
        id: json['id'] as String,
        nome: json['nome'] as String,
        telefone: json['telefone'] as String,
        parentesco: (json['parentesco'] ?? '') as String,
      );
}
