import 'formatos.dart';

/// Validações dos formulários. Retornam null quando está tudo certo,
/// ou a mensagem de erro que aparece embaixo do campo.

String? validarObrigatorio(String? valor, String campo, {int minimo = 1}) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return 'Informe $campo';
  if (texto.length < minimo) return 'Mínimo de $minimo caracteres';
  return null;
}

String? validarIdade(String? valor) {
  final idade = int.tryParse(valor?.trim() ?? '');
  if (idade == null) return 'Informe a idade em números';
  if (idade < 0 || idade > 120) return 'Idade inválida';
  return null;
}

String? validarTelefone(String? valor) {
  final digitos = somenteDigitos(valor ?? '');
  if (digitos.isEmpty) return 'Informe o telefone';
  if (digitos.length < 10 || digitos.length > 11) {
    return 'Use DDD + número (10 ou 11 dígitos)';
  }
  return null;
}
