import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cuidador.dart';
import '../models/medicamento.dart';
import '../models/paciente.dart';
import '../models/registro_dose.dart';

/// Armazenamento LOCAL dos dados (no próprio celular), usando
/// shared_preferences. Cada lista é salva como um texto JSON.
///
/// A sincronização com a nuvem ficou como trabalho futuro: bastaria trocar
/// esta classe por uma que também envie os dados para um servidor/Firebase.
class StorageService {
  static const _kPaciente = 'paciente';
  static const _kMedicamentos = 'medicamentos';
  static const _kCuidadores = 'cuidadores';
  static const _kRegistros = 'registros';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // ---------- Paciente ----------
  Future<Paciente?> carregarPaciente() async {
    final texto = (await _prefs).getString(_kPaciente);
    if (texto == null) return null;
    return Paciente.fromJson(jsonDecode(texto) as Map<String, dynamic>);
  }

  Future<void> salvarPaciente(Paciente p) async {
    await (await _prefs).setString(_kPaciente, jsonEncode(p.toJson()));
  }

  // ---------- Listas genéricas ----------
  Future<List<T>> _carregarLista<T>(
    String chave,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final texto = (await _prefs).getString(chave);
    if (texto == null) return [];
    final lista = jsonDecode(texto) as List;
    return lista.map((e) => fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _salvarLista(String chave, List<Map<String, dynamic>> itens) async {
    await (await _prefs).setString(chave, jsonEncode(itens));
  }

  // ---------- Medicamentos ----------
  Future<List<Medicamento>> carregarMedicamentos() =>
      _carregarLista(_kMedicamentos, Medicamento.fromJson);

  Future<void> salvarMedicamentos(List<Medicamento> lista) =>
      _salvarLista(_kMedicamentos, lista.map((m) => m.toJson()).toList());

  // ---------- Cuidadores ----------
  Future<List<Cuidador>> carregarCuidadores() =>
      _carregarLista(_kCuidadores, Cuidador.fromJson);

  Future<void> salvarCuidadores(List<Cuidador> lista) =>
      _salvarLista(_kCuidadores, lista.map((c) => c.toJson()).toList());

  // ---------- Registros de dose (histórico) ----------
  Future<List<RegistroDose>> carregarRegistros() =>
      _carregarLista(_kRegistros, RegistroDose.fromJson);

  Future<void> salvarRegistros(List<RegistroDose> lista) =>
      _salvarLista(_kRegistros, lista.map((r) => r.toJson()).toList());
}
