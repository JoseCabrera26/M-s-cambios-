import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_localizations.dart';

/// Bottom Navigation Bar personalizado
/// Maneja navegación entre Calculadora, Tasas y Configuración
/// SOPORTA múltiples idiomas (Español/Mandarín)
class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkSurface : AppColors.primaryWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Tab 1: Calculadora
              _NavBarItem(
                icon: Icons.calculate_outlined,
                selectedIcon: Icons.calculate_rounded,
                label: l10n.calculator,
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
                isDarkMode: isDarkMode,
              ),
              
              // Tab 2: Tasas
              _NavBarItem(
                icon: Icons.show_chart_outlined,
                selectedIcon: Icons.show_chart_rounded,
                label: l10n.rates,
                isSelected: currentIndex == 1,
                onTap: () => onTap(1),
                isDarkMode: isDarkMode,
              ),
              
              // Tab 3: Configuración
              _NavBarItem(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings_rounded,
                label: l10n.more,
                isSelected: currentIndex == 2,
                onTap: () => onTap(2),
                isDarkMode: isDarkMode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Item individual del Bottom Navigation Bar
class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDarkMode;

  const _NavBarItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    // Colores según estado y tema
    final Color iconColor = isSelected
        ? (isDarkMode ? AppColors.primaryYellow : AppColors.primaryBlack)
        : (isDarkMode ? AppColors.darkTextSecondary : AppColors.mediumGrey);
    
    final Color backgroundColor = isSelected
        ? (isDarkMode 
            ? AppColors.primaryYellow.withOpacity(0.1) 
            : AppColors.primaryYellow.withOpacity(0.15))
        : Colors.transparent;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ícono
            Icon(
              isSelected ? selectedIcon : icon,
              color: iconColor,
              size: 26,
            ),
            
            const SizedBox(height: 4),
            
            // Label
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: iconColor,
                fontFamily: 'Roboto',
              ),
            ),
          ],
        ),
      ),
    );
  }
}