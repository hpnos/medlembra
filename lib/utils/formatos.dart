import 'package:intl/intl.dart';

/// Funções pequenas de formatação usadas em várias telas.

/// DateTime -> "2026-11-25" (usado como chave no armazenamento).
String formatarData(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// DateTime -> "quarta-feira, 25 de novembro".
String dataPorExtenso(DateTime d) =>
    DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(d);

/// "08:30" -> DateTime do dia informado às 08:30.
DateTime juntarDataHora(DateTime dia, String horario) {
  final partes = horario.split(':');
  return DateTime(
    dia.year,
    dia.month,
    dia.day,
    int.parse(partes[0]),
    int.parse(partes[1]),
  );
}

/// Hora e minuto -> "08:05".
String formatarHora(int hora, int minuto) =>
    '${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';

/// Remove tudo que não for dígito: "(71) 99999-8888" -> "71999998888".
String somenteDigitos(String texto) => texto.replaceAll(RegExp(r'\D'), '');

/// "71999998888" -> "(71) 99999-8888".
String formatarTelefone(String digitos) {
  if (digitos.length == 11) {
    return '(${digitos.substring(0, 2)}) ${digitos.substring(2, 7)}-${digitos.substring(7)}';
  }
  if (digitos.length == 10) {
    return '(${digitos.substring(0, 2)}) ${digitos.substring(2, 6)}-${digitos.substring(6)}';
  }
  return digitos;
}

/// Gera um id simples e único o bastante para dados locais.
String novoId() => DateTime.now().microsecondsSinceEpoch.toString();

bool mesmoDia(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
