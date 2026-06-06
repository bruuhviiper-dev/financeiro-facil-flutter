import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

/// Serviço central de notificações locais.
/// - Diária às 20h: lembrete de registro de gastos
/// - Semanal (domingo 10h): resumo da semana
/// - Instantânea: marco de meta (50%/100%) e alerta de gastos (>80% da receita)
class NotificationService {
  NotificationService._();

  static final _plugin = FlutterLocalNotificationsPlugin();

  static const _idDiaria = 1;
  static const _idSemanal = 2;
  static const _idAlertaGastos = 3;
  static const _idMeta = 100; // base para notificações de metas

  static const _canalDiario = 'ff_diario';
  static const _canalSemanal = 'ff_semanal';
  static const _canalAlertas = 'ff_alertas';

  static bool get _suportado =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static Future<void> init() async {
    if (!_suportado) return;

    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));
    } catch (_) {}

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));

    await _requestPermission();
    await _agendarDiaria();
    await _agendarSemanal();
  }

  static Future<void> _requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // ── Diária às 20h ───────────────────────────────────────────────────────────

  static Future<void> _agendarDiaria() async {
    await _plugin.zonedSchedule(
      _idDiaria,
      'Registrou seus gastos hoje? 💰',
      'Abra o FinanceiroFácil e mantenha seu controle em dia!',
      _proximoHorario(hora: 20, minuto: 0),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _canalDiario,
          'Lembrete Diário',
          channelDescription: 'Lembrete diário para registrar gastos',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // ── Semanal: domingo às 10h ──────────────────────────────────────────────────

  static Future<void> _agendarSemanal() async {
    await _plugin.zonedSchedule(
      _idSemanal,
      'Resumo da semana 📊',
      'Veja como foram suas finanças nos últimos 7 dias.',
      _proximoDiaDaSemana(DateTime.sunday, hora: 10, minuto: 0),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _canalSemanal,
          'Resumo Semanal',
          channelDescription: 'Resumo semanal das finanças',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  // ── Alerta: despesas passaram de 80% das receitas no mês ─────────────────────

  static Future<void> verificarAlertaGastos(
      double receitas, double despesas) async {
    if (!_suportado || receitas <= 0) return;
    if (despesas < receitas * 0.8) return;

    // Evita repetir o alerta mais de uma vez por mês
    final prefs = await SharedPreferences.getInstance();
    final chaveMes = '${DateTime.now().year}-${DateTime.now().month}';
    if (prefs.getString('alerta_gastos_mes') == chaveMes) return;
    await prefs.setString('alerta_gastos_mes', chaveMes);

    final pct = (despesas / receitas * 100).toStringAsFixed(0);
    await _plugin.show(
      _idAlertaGastos,
      '⚠️ Atenção aos gastos!',
      'Suas despesas já são $pct% da sua receita do mês.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _canalAlertas,
          'Alertas',
          channelDescription: 'Alertas de gastos e metas',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  // ── Marco de meta atingido ───────────────────────────────────────────────────

  static Future<void> notificarMeta(
      String nomeMeta, int marcoPercentual) async {
    if (!_suportado) return;
    final titulo = marcoPercentual >= 100
        ? '🎉 Meta concluída!'
        : '🚀 Você chegou a $marcoPercentual%!';
    final corpo = marcoPercentual >= 100
        ? 'Parabéns! Você atingiu a meta "$nomeMeta".'
        : 'Sua meta "$nomeMeta" já está em $marcoPercentual%. Continue assim!';
    await _plugin.show(
      _idMeta + marcoPercentual,
      titulo,
      corpo,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _canalAlertas,
          'Alertas',
          channelDescription: 'Alertas de gastos e metas',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  // ── Helpers de agendamento ───────────────────────────────────────────────────

  static tz.TZDateTime _proximoHorario({required int hora, required int minuto}) {
    final now = tz.TZDateTime.now(tz.local);
    var dt = tz.TZDateTime(tz.local, now.year, now.month, now.day, hora, minuto);
    if (dt.isBefore(now)) dt = dt.add(const Duration(days: 1));
    return dt;
  }

  static tz.TZDateTime _proximoDiaDaSemana(int diaSemana,
      {required int hora, required int minuto}) {
    var dt = _proximoHorario(hora: hora, minuto: minuto);
    while (dt.weekday != diaSemana) {
      dt = dt.add(const Duration(days: 1));
    }
    return dt;
  }
}
