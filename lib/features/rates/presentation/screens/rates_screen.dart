import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/rates_provider.dart';
import '../widgets/currency_icon.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';

/// Pantalla de Tasas de Cambio
/// Muestra: Fecha BCV + todas las tasas disponibles
class RatesScreen extends StatelessWidget {
  const RatesScreen({super.key});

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
        title: Text(l10n.exchangeRates),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: l10n.refreshRates,
            onPressed: () {
              context.read<RatesProvider>().refreshRates();
            },
          ),
        ],
      ),
      body: Consumer<RatesProvider>(
        builder: (context, ratesProvider, child) {
          // Estado de carga inicial
          if (ratesProvider.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    color: AppColors.primaryYellow,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.loading,
                    style: TextStyle(color: textSecondaryColor),
                  ),
                ],
              ),
            );
          }

          // Estado de error sin tasas
          if (ratesProvider.rates.isEmpty && ratesProvider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 64,
                    color: textSecondaryColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.errorLoadingRates,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      ratesProvider.errorMessage ?? l10n.unknownError,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: textSecondaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<RatesProvider>().initialize();
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          // Lista de tasas con pull-to-refresh
          return RefreshIndicator(
            onRefresh: () => ratesProvider.refreshRates(),
            color: AppColors.primaryYellow,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ═══════════════════════════════════════════════
                // NUEVO: Banner con fecha BCV + 1 USD = X Bs
                // ═══════════════════════════════════════════════
                _buildBcvInfoBanner(
                  ratesProvider,
                  isDarkMode,
                  textPrimaryColor,
                  textSecondaryColor,
                  l10n,
                ),
                
                const SizedBox(height: 16),
                
                // Tarjetas de tasas
                ...ratesProvider.rates.map((rate) {
                  return _buildRateCard(
                    rate: rate,
                    isDarkMode: isDarkMode,
                    textPrimaryColor: textPrimaryColor,
                    textSecondaryColor: textSecondaryColor,
                    l10n: l10n,
                  );
                }).toList(),
                
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }

  /// ═══════════════════════════════════════════════════════════════
  /// NUEVO: Banner con información del BCV
  /// Muestra: "1 USD = X Bs" + Fecha de la tasa + Estado
  /// ═══════════════════════════════════════════════════════════════
  Widget _buildBcvInfoBanner(
    RatesProvider provider,
    bool isDarkMode,
    Color textPrimaryColor,
    Color textSecondaryColor,
    AppLocalizations l10n,
  ) {
    // Obtener la tasa USD del BCV
    final usdRate = provider.getRate('USD');
    final usdValue = usdRate?.sellRate ?? 0.0;
    final bcvDate = usdRate?.timestamp;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryYellow.withOpacity(0.15),
            AppColors.primaryYellow.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryYellow.withOpacity(0.4),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Fila principal: "1 USD = X Bs"
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Bandera USA
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/images/flags/us.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.lightGrey,
                      child: const Center(
                        child: Text('🇺🇸', style: TextStyle(fontSize: 20)),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Texto "1 USD = X Bs"
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.officialRate,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: textSecondaryColor,
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '1 USD = ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: textPrimaryColor,
                        ),
                      ),
                      Text(
                        usdValue > 0 ? usdValue.toStringAsFixed(2) : '--',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryYellow,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Bs',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: textPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Línea divisoria
          Divider(
            color: textSecondaryColor.withOpacity(0.2),
            height: 1,
          ),
          
          const SizedBox(height: 12),
          
          // Fila inferior: Fecha BCV + Estado de actualización
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Fecha del BCV
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: textSecondaryColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${l10n.bcvDate}:',
                    style: TextStyle(
                      fontSize: 13,
                      color: textSecondaryColor,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDarkMode 
                          ? AppColors.darkSurface 
                          : Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      l10n.formatDate(bcvDate),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textPrimaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              
              // Estado de actualización
              Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: textSecondaryColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatRelativeTime(provider, l10n),
                    style: TextStyle(
                      fontSize: 12,
                      color: textSecondaryColor,
                    ),
                  ),
                  const SizedBox(width: 4),
                  if (provider.isRefreshing)
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primaryYellow,
                      ),
                    )
                  else
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: AppColors.successGreen,
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Formatear tiempo relativo según idioma
  String _formatRelativeTime(RatesProvider provider, AppLocalizations l10n) {
    if (provider.lastUpdate == null) return l10n.never;

    final difference = DateTime.now().difference(provider.lastUpdate!);

    if (difference.inSeconds < 60) {
      return l10n.formatRelativeTime(difference.inSeconds, 'seconds');
    } else if (difference.inMinutes < 60) {
      return l10n.formatRelativeTime(difference.inMinutes, 'minutes');
    } else if (difference.inHours < 24) {
      return l10n.formatRelativeTime(difference.inHours, 'hours');
    } else {
      return l10n.formatRelativeTime(difference.inDays, 'days');
    }
  }

  /// Card de tasa individual
  Widget _buildRateCard({
    required rate,
    required bool isDarkMode,
    required Color textPrimaryColor,
    required Color textSecondaryColor,
    required AppLocalizations l10n,
  }) {
    final isPositive = rate.changeAmount >= 0;
    final cardColor = isDarkMode ? AppColors.darkCard : Colors.white;
    final borderColor = isDarkMode ? AppColors.darkCard : const Color(0xFFE0E0E0);
    
    // Obtener nombre traducido de la moneda
    final translatedCurrencyName = l10n.getCurrencyName(rate.currencyCode);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Bandera
          CurrencyIcon(
            flagAsset: rate.flagAsset,
            size: 40,
          ),
          
          const SizedBox(width: 12),
          
          // Información de moneda
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  translatedCurrencyName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textPrimaryColor,
                  ),
                ),
                Text(
                  rate.currencyCode,
                  style: TextStyle(
                    fontSize: 12,
                    color: textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
          
          // Tasa y cambio
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${_formatRate(rate.sellRate)} ${l10n.currencyBs}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textPrimaryColor,
                ),
              ),
              // Indicador de cambio
              if (rate.previousRate != null)
                Row(
                  children: [
                    Icon(
                      isPositive 
                          ? Icons.arrow_drop_up_rounded 
                          : Icons.arrow_drop_down_rounded,
                      color: isPositive 
                          ? AppColors.successGreen
                          : AppColors.errorRed,
                      size: 20,
                    ),
                    Text(
                      '${isPositive ? "+" : ""}${_formatRate(rate.changeAmount)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isPositive 
                            ? AppColors.successGreen
                            : AppColors.errorRed,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Formatear tasa mostrando exactamente 3 decimales
  String _formatRate(double rate) {
    return rate.toStringAsFixed(3);
  }
}