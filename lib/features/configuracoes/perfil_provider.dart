import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

/// Perfil do usuário: nome, salário mensal e estado do onboarding.
class PerfilProvider extends ChangeNotifier {
  String _nome = '';
  double _salarioMensal = 0;
  bool _onboardingDone = false;
  bool _inicializado = false;

  String get nome => _nome;
  double get salarioMensal => _salarioMensal;
  bool get onboardingDone => _onboardingDone;

  /// true após carregar as preferências (evita flicker no gate de onboarding).
  bool get inicializado => _inicializado;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _nome = prefs.getString(PrefKeys.userName) ?? '';
    _salarioMensal = prefs.getDouble(PrefKeys.salarioMensal) ?? 0;
    _onboardingDone = prefs.getBool(PrefKeys.onboardingDone) ?? false;
    _inicializado = true;
    notifyListeners();
  }

  Future<void> setNome(String nome) async {
    _nome = nome.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PrefKeys.userName, _nome);
    notifyListeners();
  }

  Future<void> setSalario(double valor) async {
    _salarioMensal = valor;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(PrefKeys.salarioMensal, valor);
    notifyListeners();
  }

  Future<void> concluirOnboarding() async {
    _onboardingDone = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PrefKeys.onboardingDone, true);
    notifyListeners();
  }
}
