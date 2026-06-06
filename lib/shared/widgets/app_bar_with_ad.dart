import 'package:flutter/material.dart';
import 'banner_ad_widget.dart';

/// Estrutura de tela reutilizável: um [Scaffold] com banner AdMob fixo
/// no rodapé. Centraliza o padrão usado pelas telas do app.
///
/// Exemplo:
/// ```dart
/// TelaComBanner(
///   titulo: 'Minha Tela',
///   adUnitId: AdConstants.dashboardBannerAdUnitId,
///   body: ListView(...),
/// )
/// ```
class TelaComBanner extends StatelessWidget {
  const TelaComBanner({
    super.key,
    required this.titulo,
    required this.body,
    required this.adUnitId,
    this.actions,
    this.floatingActionButton,
  });

  final String titulo;
  final Widget body;
  final String adUnitId;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Scaffold(
            appBar: AppBar(title: Text(titulo), actions: actions),
            body: body,
            floatingActionButton: floatingActionButton,
          ),
        ),
        BannerAdWidget(adUnitId: adUnitId),
      ],
    );
  }
}
