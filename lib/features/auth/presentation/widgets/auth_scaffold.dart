import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/wordmark.dart';

/// Diseño compartido por las pantallas de inicio de sesión y registro.
///
/// En pantallas anchas muestra un panel de marca junto al formulario; en las
/// estrechas, una cabecera de marca sobre un formulario desplazable.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    required this.footer,
  });

  final String title;
  final String subtitle;
  final Widget form;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;

          if (!isWide) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _MobileHero(),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: _AuthFormColumn(
                            title: title,
                            subtitle: subtitle,
                            form: form,
                            footer: footer,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return Row(
            children: [
              const Expanded(flex: 11, child: _BrandPanel()),
              Expanded(
                flex: 9,
                child: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(48),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: _AuthFormColumn(
                          title: title,
                          subtitle: subtitle,
                          form: form,
                          footer: footer,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

const _brandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.inkSoft, AppColors.ink, AppColors.inkDeep],
  stops: [0.0, 0.45, 1.0],
);

class _AuthFormColumn extends StatelessWidget {
  const _AuthFormColumn({
    required this.title,
    required this.subtitle,
    required this.form,
    required this.footer,
  });

  final String title;
  final String subtitle;
  final Widget form;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: theme.textTheme.displaySmall),
        const SizedBox(height: 10),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.slateSoft,
          ),
        ),
        const SizedBox(height: 32),
        form,
        const SizedBox(height: 24),
        footer,
      ],
    );
  }
}

/// Cabecera de marca para pantallas estrechas.
class _MobileHero extends StatelessWidget {
  const _MobileHero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final topInset = MediaQuery.paddingOf(context).top;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: _brandGradient),
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -50,
              child: _Ring(
                size: 220,
                color: AppColors.brass.withValues(alpha: 0.5),
              ),
            ),
            Positioned(
              top: 30,
              right: 20,
              child: _Ring(
                size: 90,
                color: AppColors.white.withValues(alpha: 0.14),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(28, topInset + 28, 28, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Wordmark(onDark: true),
                  const SizedBox(height: 40),
                  Text(
                    'Tu biblioteca,\nsiempre a mano.',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: AppColors.white,
                      height: 1.08,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Catálogo, préstamos y socios en un solo lugar.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.74),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Panel de marca para pantallas anchas.
class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRect(
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: _brandGradient),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: -110,
              right: -90,
              child: _Ring(
                size: 380,
                color: AppColors.brass.withValues(alpha: 0.45),
              ),
            ),
            Positioned(
              top: 40,
              right: 30,
              child: _Ring(
                size: 150,
                color: AppColors.white.withValues(alpha: 0.12),
              ),
            ),
            Positioned(
              bottom: -160,
              left: -120,
              child: _Ring(
                size: 420,
                color: AppColors.white.withValues(alpha: 0.08),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final minHeight = constraints.maxHeight > 120
                      ? constraints.maxHeight - 112
                      : 0.0;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(56),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minHeight),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Wordmark(onDark: true),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 44),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Una biblioteca\nmás serena.',
                                  style: theme.textTheme.displayMedium
                                      ?.copyWith(
                                        color: AppColors.white,
                                        height: 1.04,
                                      ),
                                ),
                                const SizedBox(height: 20),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 430,
                                  ),
                                  child: Text(
                                    'Catálogo, préstamos y socios reunidos en '
                                    'un único espacio de trabajo.',
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: AppColors.white.withValues(
                                        alpha: 0.76,
                                      ),
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 40),
                                const _FeatureLine(
                                  icon: Icons.menu_book_rounded,
                                  text: 'Un catálogo que da gusto recorrer',
                                ),
                                const SizedBox(height: 16),
                                const _FeatureLine(
                                  icon: Icons.swap_horiz_rounded,
                                  text: 'Préstamos sin papeleo',
                                ),
                                const SizedBox(height: 16),
                                const _FeatureLine(
                                  icon: Icons.people_alt_rounded,
                                  text: 'Socios, roles y políticas en un solo lugar',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox.shrink(),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, size: 19, color: AppColors.brass),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.white.withValues(alpha: 0.86)),
          ),
        ),
      ],
    );
  }
}

/// Anillo decorativo: evoca el sello de un carné de biblioteca.
class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.5),
      ),
    );
  }
}
