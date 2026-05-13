import 'package:flutter/material.dart';

import '../themes/app_colors.dart';

enum NoteiLogoLayout { stacked, inline }

class NoteiLogo extends StatelessWidget {
  const NoteiLogo({
    super.key,
    this.layout = NoteiLogoLayout.stacked,
    this.markSize = 72,
    this.titleSize = 40,
    this.showTagline = true,
  });

  final NoteiLogoLayout layout;
  final double markSize;
  final double titleSize;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final mark = _LogoMark(size: markSize);
    final title = ShaderMask(
      shaderCallback: (bounds) => AppColors.primaryGradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: Text(
        'Notei',
        style: TextStyle(
          color: Colors.white,
          fontSize: titleSize,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.2,
          height: 1,
        ),
      ),
    );

    final tagline = Text(
      'Escaneie. Organize. Decida.',
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: titleSize * 0.32,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
      ),
    );

    if (layout == NoteiLogoLayout.inline) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          const SizedBox(width: 12),
          title,
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(height: 16),
        title,
        if (showTagline) ...[
          const SizedBox(height: 8),
          tagline,
        ],
      ],
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 24,
            spreadRadius: -2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(
        Icons.qr_code_scanner_rounded,
        size: size * 0.55,
        color: AppColors.onPrimary,
      ),
    );
  }
}
