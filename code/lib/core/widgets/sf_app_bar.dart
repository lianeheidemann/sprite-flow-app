import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/app_localizations.dart';
import '../l10n/locale_controller.dart';
import '../router/app_router.dart';
import '../theme/app_dimens.dart';
import '../theme/theme_controller.dart';

/// Ações da AppBar. O Figma varia o conjunto por tela: importar e grade mostram
/// as quatro primeiras; o editor mostra configurações e download; exportar e
/// pré-visualização mostram só configurações.
enum SfAppBarAction { settings, language, share, theme, download }

/// AppBar do SpriteFlow: logo + "SpriteFlow" à esquerda; à direita, as ações e,
/// no canto, as setas de voltar e avançar no fluxo.
///
/// Cada seta só aparece nas telas em que há para onde ir.
class SfAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const SfAppBar({
    super.key,
    this.actions = const [
      SfAppBarAction.settings,
      SfAppBarAction.language,
      SfAppBarAction.share,
      SfAppBarAction.theme,
    ],
    this.showForward = false,
    this.onForward,
  });

  final List<SfAppBarAction> actions;

  /// Mostra a seta de avançar.
  final bool showForward;

  /// Leva à próxima etapa. `null` deixa a seta visível, mas desabilitada.
  final VoidCallback? onForward;

  @override
  Size get preferredSize => const Size.fromHeight(AppDimens.appBarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.only(left: 18),
        // Em telas estreitas, o título encolhe para dar lugar às setas.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/spriteflow_logo.png',
                width: AppDimens.logoWidth,
                height: AppDimens.logoHeight,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 6),
              Text(l10n.appTitle),
            ],
          ),
        ),
      ),
      // As ações vão em um único widget: se forem itens separados de `actions`,
      // a AppBar insere espaço entre eles e o passo deixa de ser os 34 px do
      // Figma.
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final action in actions)
                _SfAppBarButton(
                  action: action,
                  onPressed: () => _run(context, ref, action),
                ),
              if (canGoBack(context))
                IconButton(
                  onPressed: () => goBack(context),
                  tooltip: l10n.a11yBack,
                  icon: const Icon(
                    LucideIcons.chevronLeft,
                    size: AppDimens.appBarIconSize,
                  ),
                  style: _actionStyle,
                ),
              if (showForward)
                IconButton(
                  onPressed: onForward,
                  tooltip: l10n.a11yForward,
                  icon: const Icon(
                    LucideIcons.chevronRight,
                    size: AppDimens.appBarIconSize,
                  ),
                  style: _actionStyle,
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _run(BuildContext context, WidgetRef ref, SfAppBarAction action) {
    switch (action) {
      case SfAppBarAction.settings:
        // Empilhada, para que voltar devolva à tela de onde se veio.
        context.pushNamed(AppRoute.settings.routeName);
      case SfAppBarAction.language:
        ref.read(localeControllerProvider.notifier).next();
      case SfAppBarAction.theme:
        ref.read(themeControllerProvider.notifier).toggle();
      case SfAppBarAction.share:
      case SfAppBarAction.download:
        // Ligadas nas ETAPAS 5 e 6.
        break;
    }
  }
}

const _actionSize = Size(
  AppDimens.appBarActionSize,
  AppDimens.appBarActionSize,
);

// No Material 3 o IconButton ignora `constraints` e o tamanho final sai de
// `max(minimumSize, fixedSize)` — o default de minimumSize é 40 x 40, o que
// abriria o passo entre os ícones para 40 px. O Figma usa 34, então os três
// eixos precisam ser fixados.
final _actionStyle = IconButton.styleFrom(
  minimumSize: _actionSize,
  fixedSize: _actionSize,
  maximumSize: _actionSize,
  padding: EdgeInsets.zero,
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
);

class _SfAppBarButton extends ConsumerWidget {
  const _SfAppBarButton({required this.action, required this.onPressed});

  final SfAppBarAction action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final isDark = ref.watch(themeControllerProvider) == ThemeMode.dark;

    final (IconData icon, String tooltip) = switch (action) {
      SfAppBarAction.settings => (LucideIcons.settings, l10n.a11ySettings),
      SfAppBarAction.language => (LucideIcons.globe, l10n.a11yLanguage),
      SfAppBarAction.share => (LucideIcons.share2, l10n.a11yShare),
      SfAppBarAction.download => (
        LucideIcons.arrowDownToLine,
        l10n.a11yDownload,
      ),
      SfAppBarAction.theme =>
        isDark
            ? (LucideIcons.sun, l10n.a11yThemeToLight)
            : (LucideIcons.moon, l10n.a11yThemeToDark),
    };

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: AppDimens.appBarIconSize),
      style: _actionStyle,
    );
  }
}
