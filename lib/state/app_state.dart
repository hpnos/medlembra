import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/cuidador.dart';
import '../models/medicamento.dart';
import '../models/paciente.dart';
import '../models/registro_dose.dart';
import '../services/notificacao_service.dart';
import '../services/storage_service.dart';
import '../utils/formatos.dart';

/// Resumo de um dia para pintar o calendário do histórico.
class ResumoDia {
  final int total;
  final int tomadas;
  final int perdidas; // não tomadas + atrasadas
  final int pendentes;

  const ResumoDia(this.total, this.tomadas, this.perdidas, this.pendentes);
}

/// GERENCIAMENTO DE ESTADO (Provider + ChangeNotifier).
///
/// Guarda todos os dados do app em memória, salva no armazenamento local
/// e avisa as telas (notifyListeners) quando algo muda.
class AppState extends ChangeNotifier {
  AppState(this._storage);

  final StorageService _storage;

  /// Minutos após o horário para considerar a dose "não confirmada".
  static const toleranciaMinutos = 30;

  Paciente? paciente;
  List<Medicamento> medicamentos = [];
  List<Cuidador> cuidadores = [];
  final Map<String, RegistroDose> _registros = {};

  bool get temPaciente => paciente != null;

  // ======================= Carregar =======================
  Future<void> carregar() async {
    paciente = await _storage.carregarPaciente();
    medicamentos = await _storage.carregarMedicamentos();
    cuidadores = await _storage.carregarCuidadores();
    _registros
      ..clear()
      ..addEntries(
          (await _storage.carregarRegistros()).map((r) => MapEntry(r.chave, r)));
    notifyListeners();
  }

  // ======================= Paciente =======================
  Future<void> salvarPaciente(Paciente p) async {
    paciente = p;
    await _storage.salvarPaciente(p);
    notifyListeners();
  }

  // ======================= Medicamentos =======================
  Future<void> salvarMedicamento(Medicamento m) async {
    final i = medicamentos.indexWhere((x) => x.id == m.id);
    if (i >= 0) {
      medicamentos[i] = m;
    } else {
      medicamentos.add(m);
    }
    medicamentos.sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
    await _storage.salvarMedicamentos(medicamentos);
    notifyListeners();
    await reagendarNotificacoes();
  }

  Future<void> removerMedicamento(String id) async {
    medicamentos.removeWhere((m) => m.id == id);
    await _storage.salvarMedicamentos(medicamentos);
    notifyListeners();
    await reagendarNotificacoes();
  }

  // ======================= Cuidadores =======================
  Future<void> salvarCuidador(Cuidador c) async {
    final i = cuidadores.indexWhere((x) => x.id == c.id);
    if (i >= 0) {
      cuidadores[i] = c;
    } else {
      cuidadores.add(c);
    }
    await _storage.salvarCuidadores(cuidadores);
    notifyListeners();
  }

  Future<void> removerCuidador(String id) async {
    cuidadores.removeWhere((c) => c.id == id);
    await _storage.salvarCuidadores(cuidadores);
    notifyListeners();
  }

  // ======================= Doses =======================

  /// Confirma (tomada = true) ou nega (tomada = false) uma dose.
  Future<void> registrarDose(DoseDoDia dose, {required bool tomada}) async {
    final r = RegistroDose(
      medicamentoId: dose.medicamentoId,
      nomeMedicamento: dose.nome,
      dosagem: dose.dosagem,
      data: formatarData(dose.dataHora),
      horario: dose.horario,
      tomada: tomada,
      registradoEm: DateTime.now(),
    );
    _registros[r.chave] = r;
    await _salvarRegistros();
    notifyListeners();
    await reagendarNotificacoes(); // cancela o alerta dessa dose
  }

  /// Desfaz uma confirmação feita por engano.
  Future<void> desfazerRegistro(DoseDoDia dose) async {
    _registros.remove(
        chaveDose(dose.medicamentoId, formatarData(dose.dataHora), dose.horario));
    await _salvarRegistros();
    notifyListeners();
    await reagendarNotificacoes();
  }

  Future<void> _salvarRegistros() =>
      _storage.salvarRegistros(_registros.values.toList());

  /// Monta a lista de doses de um dia, com o status de cada uma.
  List<DoseDoDia> dosesDoDia(DateTime dia, {DateTime? agora}) {
    agora ??= DateTime.now();
    final data = formatarData(dia);
    final doses = <DoseDoDia>[];
    final chavesUsadas = <String>{};

    for (final med in medicamentos) {
      for (final horario in med.horarios) {
        final dataHora = juntarDataHora(dia, horario);
        // Não cobra doses de antes do remédio ser cadastrado.
        if (!dataHora.isAfter(med.criadoEm)) continue;

        final chave = chaveDose(med.id, data, horario);
        chavesUsadas.add(chave);
        doses.add(DoseDoDia(
          medicamentoId: med.id,
          nome: med.nome,
          dosagem: med.dosagem,
          horario: horario,
          dataHora: dataHora,
          status: _status(chave, dataHora, agora),
        ));
      }
    }

    // Registros de remédios que já foram excluídos continuam no histórico.
    for (final r in _registros.values) {
      if (r.data == data && !chavesUsadas.contains(r.chave)) {
        doses.add(DoseDoDia(
          medicamentoId: r.medicamentoId,
          nome: r.nomeMedicamento,
          dosagem: r.dosagem,
          horario: r.horario,
          dataHora: juntarDataHora(dia, r.horario),
          status: r.tomada ? StatusDose.tomada : StatusDose.naoTomada,
        ));
      }
    }

    doses.sort((a, b) => a.dataHora.compareTo(b.dataHora));
    return doses;
  }

  StatusDose _status(String chave, DateTime dataHora, DateTime agora) {
    final registro = _registros[chave];
    if (registro != null) {
      return registro.tomada ? StatusDose.tomada : StatusDose.naoTomada;
    }
    final limite = dataHora.add(const Duration(minutes: toleranciaMinutos));
    return agora.isAfter(limite) ? StatusDose.atrasada : StatusDose.pendente;
  }

  ResumoDia resumoDoDia(DateTime dia) {
    final doses = dosesDoDia(dia);
    final tomadas = doses.where((d) => d.status == StatusDose.tomada).length;
    final pendentes = doses.where((d) => d.status == StatusDose.pendente).length;
    return ResumoDia(
        doses.length, tomadas, doses.length - tomadas - pendentes, pendentes);
  }

  // ======================= Notificações =======================
  Future<void> reagendarNotificacoes() async {
    try {
      await NotificacaoService.reagendar(
        medicamentos: medicamentos,
        jaRespondida: _registros.containsKey,
        toleranciaMinutos: toleranciaMinutos,
      );
    } catch (e) {
      debugPrint('Erro ao agendar notificações: $e');
    }
  }

  // ======================= Demonstração =======================

  /// Cria remédios e 30 dias de histórico fictício, para a apresentação.
  Future<void> gerarDadosDemonstracao() async {
    final rnd = Random(42);
    final inicio = DateTime.now().subtract(const Duration(days: 30));
    final exemplos = [
      Medicamento(
          id: 'demo1',
          nome: 'Losartana',
          dosagem: '1 comprimido 50mg',
          horarios: ['08:00', '20:00'],
          observacao: 'Pressão alta',
          criadoEm: inicio),
      Medicamento(
          id: 'demo2',
          nome: 'Metformina',
          dosagem: '1 comprimido 850mg',
          horarios: ['12:00'],
          observacao: 'Tomar após o almoço',
          criadoEm: inicio),
    ];
    for (final m in exemplos) {
      medicamentos.removeWhere((x) => x.id == m.id);
      medicamentos.add(m);
    }

    final hoje = DateTime.now();
    for (var d = 30; d >= 1; d--) {
      final dia = DateTime(hoje.year, hoje.month, hoje.day - d);
      for (final m in exemplos) {
        for (final h in m.horarios) {
          final sorteio = rnd.nextDouble();
          if (sorteio < 0.08) continue; // esqueceu (fica como atrasada)
          final r = RegistroDose(
            medicamentoId: m.id,
            nomeMedicamento: m.nome,
            dosagem: m.dosagem,
            data: formatarData(dia),
            horario: h,
            tomada: sorteio > 0.15,
            registradoEm: juntarDataHora(dia, h).add(const Duration(minutes: 5)),
          );
          _registros[r.chave] = r;
        }
      }
    }

    if (cuidadores.isEmpty) {
      cuidadores.add(const Cuidador(
          id: 'demo-cuidador',
          nome: 'Maria (filha)',
          telefone: '71999998888',
          parentesco: 'Filha'));
      await _storage.salvarCuidadores(cuidadores);
    }

    await _storage.salvarMedicamentos(medicamentos);
    await _salvarRegistros();
    notifyListeners();
    await reagendarNotificacoes();
  }
}
