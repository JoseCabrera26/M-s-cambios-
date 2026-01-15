import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasas_cambio_ve/features/rates/presentation/widgets/currency_icon.dart';
import '../providers/calculator_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';

/// Widget selector de moneda con dropdown
/// SOPORTA múltiples idiomas (Español/Mandarín)
class CurrencySelector extends StatelessWidget {
  final String selectedCurrency;
  final Function(String) onChanged;
  final bool isDarkMode;

  const CurrencySelector({
    super.key,
    required this.selectedCurrency,
    required this.onChanged,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final calculator = context.watch<CalculatorProvider>();
    final l10n = AppLocalizations.of(context);
    final textPrimaryColor = isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final borderColor = isDarkMode ? AppColors.darkCard : const Color(0xFFE0E0E0);
    
    // Si no hay monedas disponibles aún, mostrar loading
    if (calculator.availableCurrencies.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: isDarkMode ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryYellow,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              l10n.loadingCurrencies,
              style: TextStyle(
                fontSize: 14,
                color: textPrimaryColor,
              ),
            ),
          ],
        ),
      );
    }
    
    // Verificar que la moneda seleccionada existe en la lista
    final validCurrency = calculator.availableCurrencies.contains(selectedCurrency)
        ? selectedCurrency
        : calculator.availableCurrencies.first;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: validCurrency,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: textPrimaryColor,
          ),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: textPrimaryColor,
          ),
          dropdownColor: isDarkMode ? AppColors.darkCard : Colors.white,
          items: calculator.availableCurrencies.map((currency) {
            // Usar nombre traducido
            final translatedName = l10n.getCurrencyName(currency);
            
            return DropdownMenuItem<String>(
              value: currency,
              child: Row(
                children: [
                  // Bandera
                  CurrencyIcon(
                    flagAsset: calculator.getCurrencyFlag(currency),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  // Código y nombre traducido
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          currency,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textPrimaryColor,
                          ),
                        ),
                        Text(
                          translatedName,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDarkMode 
                                ? AppColors.darkTextSecondary 
                                : AppColors.textSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              onChanged(value);
            }
          },
          selectedItemBuilder: (BuildContext context) {
            return calculator.availableCurrencies.map((currency) {
              return Row(
                children: [
                  CurrencyIcon(
                    flagAsset: calculator.getCurrencyFlag(currency),
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    currency,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textPrimaryColor,
                    ),
                  ),
                ],
              );
            }).toList();
          },
        ),
      ),
    );
  }
}