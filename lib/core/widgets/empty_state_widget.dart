import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Widget para mostrar estados vacíos (sin datos)
class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String? message;
  final IconData icon;
  final VoidCallback? onAction;
  final String? actionButtonText;

  const EmptyStateWidget({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_rounded,
    this.onAction,
    this.actionButtonText,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textPrimaryColor = isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondaryColor = isDarkMode ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ícono grande
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: isDarkMode 
                    ? AppColors.darkCard 
                    : AppColors.lightGrey,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: textSecondaryColor.withOpacity(0.5),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Título
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textPrimaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            
            // Mensaje (opcional)
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: TextStyle(
                  fontSize: 14,
                  color: textSecondaryColor,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            
            // Botón de acción (opcional)
            if (onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionButtonText ?? 'Comenzar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryYellow,
                  foregroundColor: AppColors.textOnYellow,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Empty state específico para lista vacía
class EmptyListWidget extends StatelessWidget {
  final String? message;

  const EmptyListWidget({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      title: 'No hay elementos',
      message: message ?? 'Aún no hay nada aquí',
      icon: Icons.list_alt_rounded,
    );
  }
}

/// Empty state para búsqueda sin resultados
class EmptySearchWidget extends StatelessWidget {
  final String? searchQuery;

  const EmptySearchWidget({
    super.key,
    this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      title: 'Sin resultados',
      message: searchQuery != null 
          ? 'No encontramos resultados para "$searchQuery"'
          : 'Intenta con otra búsqueda',
      icon: Icons.search_off_rounded,
    );
  }
}