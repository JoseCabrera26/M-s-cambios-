import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasas_cambio_ve/features/rates/presentation/providers/rates_provider.dart';
import '../providers/calculator_provider.dart';
import '../widgets/currency_selector.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';


/// Pantalla de Calculadora con Operaciones Matemáticas
/// Muestra: Fecha BCV + "1 USD = X Bs" + Conversión
class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDarkMode ? AppColors.darkBackground : Colors.white;
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(l10n.calculator),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: l10n.refreshRates,
            onPressed: () {
              context.read<RatesProvider>().refreshRates();
              context.read<CalculatorProvider>().refreshRates();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer2<CalculatorProvider, RatesProvider>(
          builder: (context, calculator, ratesProvider, child) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final availableHeight = constraints.maxHeight;
                
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: availableHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          // ═══════════════════════════════════════════════
                          // NUEVO: Banner con fecha BCV + 1 USD = X Bs
                          // ═══════════════════════════════════════════════
                          _buildBcvInfoBanner(ratesProvider, isDarkMode, l10n),
                          
                          const SizedBox(height: 8),
                          
                          // Selector de moneda origen
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: CurrencySelector(
                              selectedCurrency: calculator.fromCurrency,
                              onChanged: (value) {
                                calculator.setFromCurrency(value);
                              },
                              isDarkMode: isDarkMode,
                            ),
                          ),
                          
                          const SizedBox(height: 8),
                          
                          // Display principal
                          _buildMainDisplay(calculator, isDarkMode, context),
                          
                          const SizedBox(height: 8),
                          
                          // Botón de intercambio
                          _buildSwapButton(calculator),
                          
                          const SizedBox(height: 8),
                          
                          // Selector de moneda destino
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: CurrencySelector(
                              selectedCurrency: calculator.toCurrency,
                              onChanged: (value) {
                                calculator.setToCurrency(value);
                              },
                              isDarkMode: isDarkMode,
                            ),
                          ),
                          
                          const SizedBox(height: 8),
                          
                          // Display de conversión
                          _buildConversionDisplay(calculator, isDarkMode, context),
                          
                          const SizedBox(height: 12),
                          
                          // Teclado (flexible para adaptarse)
                          Flexible(
                            child: _buildKeypad(calculator, isDarkMode, context),
                          ),
                          
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  /// ═══════════════════════════════════════════════════════════════
  /// NUEVO: Banner con información del BCV
  /// Muestra: Fecha de la tasa + "1 USD = X Bs"
  /// ═══════════════════════════════════════════════════════════════
  Widget _buildBcvInfoBanner(RatesProvider provider, bool isDarkMode, AppLocalizations l10n) {
    final textSecondaryColor = isDarkMode ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final textPrimaryColor = isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary;
    
    // Obtener la tasa USD del BCV
    final usdRate = provider.getRate('USD');
    final usdValue = usdRate?.sellRate ?? 0.0;
    final bcvDate = usdRate?.timestamp;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primaryYellow.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Fila 1: "1 USD = X Bs" (destacado)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ícono de dólar
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryYellow.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '💵',
                  style: TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(width: 12),
              // Texto "1 USD = X Bs"
              Text(
                '1 USD = ',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: textPrimaryColor,
                ),
              ),
              Text(
                usdValue > 0 ? '${usdValue.toStringAsFixed(2)} Bs' : '-- Bs',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryYellow,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Línea divisoria
          Divider(
            color: textSecondaryColor.withOpacity(0.2),
            height: 1,
          ),
          
          const SizedBox(height: 8),
          
          // Fila 2: Fecha BCV + Estado de actualización
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Fecha del BCV
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 14,
                    color: textSecondaryColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${l10n.bcvDate}: ',
                    style: TextStyle(
                      fontSize: 12,
                      color: textSecondaryColor,
                    ),
                  ),
                  Text(
                    l10n.formatDate(bcvDate),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: textPrimaryColor,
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
                      fontSize: 11,
                      color: textSecondaryColor,
                    ),
                  ),
                  const SizedBox(width: 4),
                  if (provider.isRefreshing)
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primaryYellow,
                      ),
                    )
                  else
                    Icon(
                      Icons.check_circle_rounded,
                      size: 14,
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

  Widget _buildMainDisplay(CalculatorProvider calculator, bool isDarkMode, BuildContext context) {
    final textColor = isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final bgColor = isDarkMode ? AppColors.darkCard : const Color(0xFFF5F5F5);
    
    final textScale = MediaQuery.textScaleFactorOf(context);
    final adjustedScale = textScale.clamp(0.8, 1.3);
    
    String displayText = calculator.displayValue;
    if (calculator.operation.isNotEmpty) {
      displayText = '${calculator.displayValue} ${calculator.operation}';
    }
    
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        displayText,
        style: TextStyle(
          fontSize: 32 * adjustedScale,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
        textAlign: TextAlign.right,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildSwapButton(CalculatorProvider calculator) {
    return Center(
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.primaryYellow,
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(
            Icons.swap_vert_rounded,
            color: AppColors.primaryBlack,
            size: 24,
          ),
          onPressed: () {
            calculator.swapCurrencies();
          },
        ),
      ),
    );
  }

  Widget _buildConversionDisplay(CalculatorProvider calculator, bool isDarkMode, BuildContext context) {
    final textSecondaryColor = isDarkMode ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final bgColor = isDarkMode ? AppColors.darkCard : const Color(0xFFF5F5F5);
    
    final textScale = MediaQuery.textScaleFactorOf(context);
    final adjustedScale = textScale.clamp(0.8, 1.3);
    
    String formattedResult = '0';
    if (calculator.conversionResult != 0) {
      if (calculator.conversionResult >= 1000) {
        formattedResult = calculator.conversionResult.toStringAsFixed(2).replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
      } else {
        formattedResult = calculator.conversionResult.toStringAsFixed(2);
      }
    }
    
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            calculator.toCurrency,
            style: TextStyle(
              fontSize: 11 * adjustedScale,
              fontWeight: FontWeight.w500,
              color: textSecondaryColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formattedResult,
            style: TextStyle(
              fontSize: 28 * adjustedScale,
              fontWeight: FontWeight.bold,
              color: AppColors.successGreen,
            ),
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad(CalculatorProvider calculator, bool isDarkMode, BuildContext context) {
    final buttonBgColor = isDarkMode ? AppColors.darkCard : const Color(0xFF2C2C2C);
    final buttonTextColor = isDarkMode ? AppColors.darkTextPrimary : AppColors.primaryWhite;
    final operationBgColor = AppColors.primaryYellow;
    final operationTextColor = AppColors.primaryBlack;
    
    final deleteBgColor = AppColors.errorRed;
    final deleteTextColor = AppColors.primaryWhite;
    
    final textScale = MediaQuery.textScaleFactorOf(context);
    final adjustedScale = textScale.clamp(0.8, 1.2);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Fila 1
          Flexible(
            child: Row(
              children: [
                _buildButton('1', calculator.pressNumber, buttonBgColor, buttonTextColor, adjustedScale),
                _buildButton('2', calculator.pressNumber, buttonBgColor, buttonTextColor, adjustedScale),
                _buildButton('3', calculator.pressNumber, buttonBgColor, buttonTextColor, adjustedScale),
                _buildButton('÷', calculator.pressOperation, operationBgColor, operationTextColor, adjustedScale),
              ],
            ),
          ),
          const SizedBox(height: 6),
          
          // Fila 2
          Flexible(
            child: Row(
              children: [
                _buildButton('4', calculator.pressNumber, buttonBgColor, buttonTextColor, adjustedScale),
                _buildButton('5', calculator.pressNumber, buttonBgColor, buttonTextColor, adjustedScale),
                _buildButton('6', calculator.pressNumber, buttonBgColor, buttonTextColor, adjustedScale),
                _buildButton('×', calculator.pressOperation, operationBgColor, operationTextColor, adjustedScale),
              ],
            ),
          ),
          const SizedBox(height: 6),
          
          // Fila 3
          Flexible(
            child: Row(
              children: [
                _buildButton('7', calculator.pressNumber, buttonBgColor, buttonTextColor, adjustedScale),
                _buildButton('8', calculator.pressNumber, buttonBgColor, buttonTextColor, adjustedScale),
                _buildButton('9', calculator.pressNumber, buttonBgColor, buttonTextColor, adjustedScale),
                _buildButton('-', calculator.pressOperation, operationBgColor, operationTextColor, adjustedScale),
              ],
            ),
          ),
          const SizedBox(height: 6),
          
          // Fila 4
          Flexible(
            child: Row(
              children: [
                _buildButton('.', calculator.pressNumber, buttonBgColor, buttonTextColor, adjustedScale),
                _buildButton('0', calculator.pressNumber, buttonBgColor, buttonTextColor, adjustedScale),
                _buildSpecialButton('⌫', calculator.backspace, deleteBgColor, deleteTextColor, adjustedScale),
                _buildButton('+', calculator.pressOperation, operationBgColor, operationTextColor, adjustedScale),
              ],
            ),
          ),
          const SizedBox(height: 6),
          
          // Fila 5
          Flexible(
            child: Row(
              children: [
                _buildSpecialButton('C', calculator.clearAll, deleteBgColor, deleteTextColor, adjustedScale),
                _buildSpecialButton('CE', calculator.clearEntry, deleteBgColor, deleteTextColor, adjustedScale),
                _buildEqualsButton('=', calculator.pressEquals, operationBgColor, operationTextColor, adjustedScale),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(String text, Function(String) onPressed, Color bgColor, Color textColor, double scale) {
    return Expanded(
      child: AspectRatio(
        aspectRatio: 1.8,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          child: ElevatedButton(
            onPressed: () => onPressed(text),
            style: ElevatedButton.styleFrom(
              backgroundColor: bgColor,
              foregroundColor: textColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.zero,
              elevation: 0,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 22 * scale,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialButton(String text, VoidCallback onPressed, Color bgColor, Color textColor, double scale) {
    return Expanded(
      child: AspectRatio(
        aspectRatio: 1.8,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: bgColor,
              foregroundColor: textColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.zero,
              elevation: 0,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: TextStyle(
                  fontSize: (text == '⌫' ? 20 : 18) * scale,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEqualsButton(String text, VoidCallback onPressed, Color bgColor, Color textColor, double scale) {
    return Expanded(
      flex: 2,
      child: AspectRatio(
        aspectRatio: 3.6,
        child: Container(
          margin: const EdgeInsets.only(left: 4),
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: bgColor,
              foregroundColor: textColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.zero,
              elevation: 0,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 26 * scale,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}