/// Dados do paciente (usuário principal do app).
class Paciente {
  final String nome;
  final int idade;
  final String telefone;

  const Paciente({
    required this.nome,
    required this.idade,
    required this.telefone,
  });

  Map<String, dynamic> toJson() => {
        'nome': nome,
        'idade': idade,
        'telefone': telefone,
      };

  factory Paciente.fromJson(Map<String, dynamic> json) => Paciente(
        nome: json['nome'] as String,
        idade: json['idade'] as int,
        telefone: json['telefone'] as String,
      );
}
