import 'package:flutter/material.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';

/// Cards que rolam, com os botões presos ao fundo e sempre visíveis.
class SfPageBody extends StatelessWidget {
  const SfPageBody({super.key, required this.cards, required this.actions});

  final List<Widget> cards;
  final List<Widget> actions;

  static const _padding = EdgeInsets.fromLTRB(
    AppDimens.gutter,
    AppDimens.gapSm,
    AppDimens.gutter,
    AppDimens.gapMd,
  );

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          padding: _padding,
          child: Column(spacing: AppDimens.gapMd, children: cards),
        ),
      ),
      Padding(
        padding: _padding,
        child: Column(spacing: AppDimens.gapMd, children: actions),
      ),
    ],
  );
}
