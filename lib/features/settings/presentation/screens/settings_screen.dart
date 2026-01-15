import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';

/// Pantalla de Configuración
/// Permite al usuario cambiar tema, auto-actualización, idioma, etc.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    
    final backgroundColor = isDarkMode ? AppColors.darkBackground : Colors.white;
    final textPrimaryColor = isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondaryColor = isDarkMode ? AppColors.darkTextSecondary : AppColors.textSecondary;
    
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(l10n.settings),
        
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Sección: General
          _SectionHeader(
            title: l10n.general,
            textColor: textSecondaryColor,
          ),
          
          // Auto-actualización
          Consumer<SettingsProvider>(
            builder: (context, settingsProvider, child) {
              return _SettingTile(
                icon: Icons.autorenew_rounded,
                title: l10n.autoUpdate,
                subtitle: l10n.autoUpdateDesc,
                trailing: Switch(
                  value: settingsProvider.autoUpdateEnabled,
                  onChanged: (value) {
                    settingsProvider.toggleAutoUpdate();
                  },
                  activeColor: AppColors.primaryYellow,
                ),
                isDarkMode: isDarkMode,
                textPrimaryColor: textPrimaryColor,
                textSecondaryColor: textSecondaryColor,
              );
            },
          ),
          
          // Modo ahorro de datos
          Consumer<SettingsProvider>(
            builder: (context, settingsProvider, child) {
              return _SettingTile(
                icon: Icons.data_saver_on_rounded,
                title: l10n.dataSaver,
                subtitle: l10n.dataSaverDesc,
                trailing: Switch(
                  value: settingsProvider.dataSaverMode,
                  onChanged: (value) {
                    settingsProvider.toggleDataSaver();
                  },
                  activeColor: AppColors.primaryYellow,
                ),
                isDarkMode: isDarkMode,
                textPrimaryColor: textPrimaryColor,
                textSecondaryColor: textSecondaryColor,
              );
            },
          ),
          
          // Modo oscuro
          Consumer<SettingsProvider>(
            builder: (context, settingsProvider, child) {
              return _SettingTile(
                icon: Icons.brightness_6_rounded,
                title: l10n.darkMode,
                subtitle: l10n.darkModeDesc,
                trailing: Switch(
                  value: settingsProvider.isDarkMode,
                  onChanged: (value) {
                    settingsProvider.toggleTheme();
                  },
                  activeColor: AppColors.primaryYellow,
                ),
                isDarkMode: isDarkMode,
                textPrimaryColor: textPrimaryColor,
                textSecondaryColor: textSecondaryColor,
              );
            },
          ),
          
          // NUEVO: Selector de idioma
          Consumer<SettingsProvider>(
            builder: (context, settingsProvider, child) {
              return _SettingTile(
                icon: Icons.language_rounded,
                title: l10n.language,
                subtitle: settingsProvider.currentLanguageName,
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: textSecondaryColor,
                ),
                onTap: () => _showLanguageDialog(context, settingsProvider, l10n),
                isDarkMode: isDarkMode,
                textPrimaryColor: textPrimaryColor,
                textSecondaryColor: textSecondaryColor,
              );
            },
          ),
          
          const SizedBox(height: 24),
          
          // Sección: Información
          _SectionHeader(
            title: l10n.information,
            textColor: textSecondaryColor,
          ),
          
          _SettingTile(
            icon: Icons.info_outline_rounded,
            title: l10n.appVersion,
            subtitle: '1.0.2',
            isDarkMode: isDarkMode,
            textPrimaryColor: textPrimaryColor,
            textSecondaryColor: textSecondaryColor,
          ),
          
          _SettingTile(
            icon: Icons.source_rounded,
            title: l10n.dataSource,
            subtitle: l10n.dataSourceValue,
            isDarkMode: isDarkMode,
            textPrimaryColor: textPrimaryColor,
            textSecondaryColor: textSecondaryColor,
          ),
          
          const SizedBox(height: 24),
          
          // Sección: Legal
          _SectionHeader(
            title: l10n.legal,
            textColor: textSecondaryColor,
          ),
          
          _SettingTile(
            icon: Icons.privacy_tip_outlined,
            title: l10n.privacyPolicy,
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: textSecondaryColor,
            ),
            onTap: () {
              // TODO: Abrir política de privacidad
            },
            isDarkMode: isDarkMode,
            textPrimaryColor: textPrimaryColor,
            textSecondaryColor: textSecondaryColor,
          ),
          
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  /// Mostrar diálogo de selección de idioma
  void _showLanguageDialog(
    BuildContext context,
    SettingsProvider settingsProvider,
    AppLocalizations l10n,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDarkMode ? AppColors.darkCard : Colors.white,
          title: Text(
            l10n.selectLanguage,
            style: TextStyle(
              color: isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Español
              _LanguageOption(
                flag: '🇪🇸',
                name: 'Español',
                isSelected: settingsProvider.locale.languageCode == 'es',
                onTap: () {
                  settingsProvider.setLanguageCode('es');
                  Navigator.pop(context);
                },
                isDarkMode: isDarkMode,
              ),
              
              const SizedBox(height: 8),
              
              // Mandarín
              _LanguageOption(
                flag: '🇨🇳',
                name: '中文 (Mandarín)',
                isSelected: settingsProvider.locale.languageCode == 'zh',
                onTap: () {
                  settingsProvider.setLanguageCode('zh');
                  Navigator.pop(context);
                },
                isDarkMode: isDarkMode,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                l10n.cancel,
                style: TextStyle(
                  color: isDarkMode ? AppColors.primaryYellow : AppColors.primaryBlack,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Widget para opción de idioma en el diálogo
class _LanguageOption extends StatelessWidget {
  final String flag;
  final String name;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDarkMode;

  const _LanguageOption({
    required this.flag,
    required this.name,
    required this.isSelected,
    required this.onTap,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? AppColors.primaryYellow.withOpacity(0.2)
        : (isDarkMode ? AppColors.darkSurface : AppColors.lightGrey);
    final borderColor = isSelected
        ? AppColors.primaryYellow
        : Colors.transparent;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Row(
          children: [
            Text(
              flag,
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(width: 12),
            Text(
              name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primaryYellow,
              ),
          ],
        ),
      ),
    );
  }
}

/// Header de sección
class _SectionHeader extends StatelessWidget {
  final String title;
  final Color textColor;

  const _SectionHeader({
    required this.title,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Tile de configuración individual
class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDarkMode;
  final Color textPrimaryColor;
  final Color textSecondaryColor;

  const _SettingTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    required this.isDarkMode,
    required this.textPrimaryColor,
    required this.textSecondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = isDarkMode ? AppColors.darkCard : Colors.white;
    final borderColor = isDarkMode ? AppColors.darkCard : const Color(0xFFE0E0E0);
    final iconBgColor = isDarkMode ? AppColors.darkSurface : const Color(0xFFF5F5F5);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: textPrimaryColor,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: textPrimaryColor,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 12,
                  color: textSecondaryColor,
                ),
              )
            : null,
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}