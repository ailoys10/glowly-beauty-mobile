// lib/widgets/glowly_logo.dart
import 'package:flutter/material.dart';
import '../config/app_theme.dart';

class GlowlyLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool darkBg;
  const GlowlyLogo(
      {super.key, this.size = 80, this.showText = true, this.darkBg = true});

  @override
  Widget build(BuildContext context) {
    final c = darkBg ? Colors.white : AppTheme.primary;
    final s = darkBg ? Colors.white.withOpacity(0.75) : AppTheme.textSecond;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color:
              darkBg ? Colors.white.withOpacity(0.18) : AppTheme.primaryLight,
          border: Border.all(
            color: darkBg
                ? Colors.white.withOpacity(0.35)
                : AppTheme.primary.withOpacity(0.25),
            width: 1.5,
          ),
          boxShadow: darkBg
              ? [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.15), blurRadius: 20)
                ]
              : AppTheme.cardShadow,
        ),
        child: Stack(alignment: Alignment.center, children: [
          Icon(Icons.diamond_rounded, size: size * 0.46, color: c),
          Positioned(
              top: size * 0.14,
              right: size * 0.14,
              child: Icon(Icons.auto_awesome_rounded,
                  size: size * 0.2, color: c.withOpacity(0.8))),
        ]),
      ),
      if (showText) ...[
        SizedBox(height: size * 0.2),
        Text('Glowly Beauty',
            style: TextStyle(
                color: c,
                fontSize: size * 0.31,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0)),
        SizedBox(height: size * 0.06),
        Text('Your Beauty, Our Priority',
            style: TextStyle(
                color: s, fontSize: size * 0.135, letterSpacing: 0.3)),
      ],
    ]);
  }
}

class GlowlyLogoSmall extends StatelessWidget {
  final bool darkBg;
  const GlowlyLogoSmall({super.key, this.darkBg = true});
  @override
  Widget build(BuildContext context) {
    final c = darkBg ? Colors.white : AppTheme.primary;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.diamond_rounded, color: c, size: 20),
      const SizedBox(width: 6),
      Text('Glowly Beauty',
          style: TextStyle(
              color: c,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3)),
    ]);
  }
}
