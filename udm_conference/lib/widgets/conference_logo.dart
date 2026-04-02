import 'package:flutter/material.dart';
import '../config/theme.dart';

/// Logo UDM Conférence — affiché sur l'écran de connexion et la barre d'app.
class ConferenceLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const ConferenceLogo({super.key, this.size = 80, this.showText = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LogoIcon(size: size),
        if (showText) ...[
          const SizedBox(height: 14),
          ShaderMask(
            shaderCallback: (bounds) => AppGradients.headerGradient.createShader(bounds),
            child: Text(
              'UDM Conférence',
              style: TextStyle(
                fontSize: size * 0.35,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Gestion des conférences scientifiques',
            style: TextStyle(
              fontSize: size * 0.155,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.2,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _LogoIcon extends StatelessWidget {
  final double size;
  const _LogoIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppGradients.headerGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.35),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Cercle décoratif arrière
          Positioned(
            top: -size * 0.1,
            right: -size * 0.1,
            child: Container(
              width: size * 0.55,
              height: size * 0.55,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Icône principale conférence
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.groups_rounded, size: size * 0.38, color: Colors.white),
              SizedBox(height: size * 0.03),
              Container(
                width: size * 0.55,
                height: 2,
                decoration: BoxDecoration(
                  gradient: AppGradients.goldGradient,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              SizedBox(height: size * 0.04),
              Icon(Icons.school_rounded, size: size * 0.2, color: AppColors.goldLight.withOpacity(0.9)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Version compacte du logo pour l'AppBar
class AppBarLogo extends StatelessWidget {
  const AppBarLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.groups_rounded, size: 20, color: Colors.white),
        ),
        const SizedBox(width: 8),
        const Text(
          'UDM Conférence',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
        ),
      ],
    );
  }
}
