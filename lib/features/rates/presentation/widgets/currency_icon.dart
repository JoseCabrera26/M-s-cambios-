import 'package:flutter/material.dart';

/// Widget para mostrar ícono/bandera de moneda
/// Muestra bandera desde assets o ícono placeholder
class CurrencyIcon extends StatelessWidget {
  final String? flagAsset;
  final double size;
  final IconData fallbackIcon;

  const CurrencyIcon({
    super.key,
    required this.flagAsset,
    this.size = 40,
    this.fallbackIcon = Icons.monetization_on_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E1E1E)
            : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(size / 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    // Si hay asset de bandera, intentar mostrarlo
    if (flagAsset != null && flagAsset!.isNotEmpty) {
      return Image.asset(
        flagAsset!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          // Si falla cargar imagen, mostrar ícono
          return _buildFallbackIcon();
        },
      );
    }

    // Si no hay asset, mostrar ícono
    return _buildFallbackIcon();
  }

  Widget _buildFallbackIcon() {
    return Center(
      child: Icon(
        fallbackIcon,
        size: size * 0.6,
        color: const Color(0xFF9E9E9E),
      ),
    );
  }
}