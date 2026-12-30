import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/l10n/locale_controller.dart';
import 'package:spriteflow/core/router/app_router.dart';
import 'package:spriteflow/core/theme/app_theme.dart';
import 'package:spriteflow/core/theme/interface_scale.dart';

class SpriteFlowApp extends ConsumerWidget {
  const SpriteFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppL10n.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      locale: ref.watch(localeControllerProvider),
      localizationsDelegates: AppL10n.localizationsDelegates,
      supportedLocales: AppL10n.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      builder: (_, child) => InterfaceScale(
        scale: ref.watch(interfaceScaleProvider),
        child: child!,
      ),
    );
  }
}
