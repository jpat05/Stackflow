import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/wordmark.dart';

/// Shared editorial layout for the sign in and sign up screens.
///
/// Wide layouts show a forest brand panel beside the form; narrow layouts
/// collapse to a single, scrollable column.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.form,
    required this.footer,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget form;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;

          if (!isWide) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: _AuthFormColumn(
                      eyebrow: eyebrow,
                      title: title,
                      subtitle: subtitle,
                      form: form,
                      footer: footer,
                      showWordmark: true,
                    ),
                  ),
                ),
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
                          eyebrow: eyebrow,
                          title: title,
                          subtitle: subtitle,
                          form: form,
                          footer: footer,
                          showWordmark: false,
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

class _AuthFormColumn extends StatelessWidget {
  const _AuthFormColumn({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.form,
    required this.footer,
    required this.showWordmark,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget form;
  final Widget footer;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showWordmark) ...[
          const Align(alignment: Alignment.centerLeft, child: Wordmark()),
          const SizedBox(height: 44),
        ],
        Text(
          eyebrow.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.ochre,
            letterSpacing: 2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(title, style: theme.textTheme.displaySmall),
        const SizedBox(height: 10),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.charcoalSoft,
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

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRect(
      child: ColoredBox(
        color: AppColors.forest,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: -90,
              right: -70,
              child: _Orb(
                size: 300,
                color: AppColors.ochre.withValues(alpha: 0.18),
              ),
            ),
            Positioned(
              bottom: -140,
              left: -100,
              child: _Orb(
                size: 360,
                color: AppColors.ivory.withValues(alpha: 0.06),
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
                                  'Una forma más tranquila\nde gestionar una biblioteca.',
                                  style: theme.textTheme.displayMedium
                                      ?.copyWith(
                                        color: AppColors.ivory,
                                        height: 1.04,
                                      ),
                                ),
                                const SizedBox(height: 20),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 430,
                                  ),
                                  child: Text(
                                    'Catálogo, circulación y miembros, '
                                    'reunidos en un solo espacio.',
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: AppColors.ivory.withValues(
                                        alpha: 0.76,
                                      ),
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 40),
                                const _FeatureLine(
                                  icon: Icons.menu_book_rounded,
                                  text: 'Un catálogo que se lee como una revista',
                                ),
                                const SizedBox(height: 16),
                                const _FeatureLine(
                                  icon: Icons.swap_horiz_rounded,
                                  text: 'Circulación sin papeleo',
                                ),
                                const SizedBox(height: 16),
                                const _FeatureLine(
                                  icon: Icons.people_alt_rounded,
                                  text:
                                      'Miembros, roles y políticas en un solo lugar',
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'EDITORIAL MODERNA · STACKFLOW',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.ivory.withValues(alpha: 0.5),
                              letterSpacing: 2,
                            ),
                          ),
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
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.ivory.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: AppColors.ochre),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.ivory.withValues(alpha: 0.82)),
          ),
        ),
      ],
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
