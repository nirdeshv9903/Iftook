import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class CurrencyService {
  static const String _defaultCurrency = 'USD';
  static const String _indianCurrency = 'INR';
  
  // Cache for exchange rates to avoid too many API calls
  static double _cachedRate = 0.012; // Default fallback rate
  static DateTime? _lastUpdated;
  static const Duration _cacheDuration = Duration(hours: 1);
  
  // Exchange rate from INR to USD (fallback)
  static const double _fallbackRate = 0.012; // 1 INR = 0.012 USD (approximate)
  
  // Get currency symbol based on country
  static String getCurrencySymbol(String? country) {
    if (country == null) return '\$';
    
    switch (country.toLowerCase()) {
      case 'india':
        return '₹';
      default:
        return '\$';
    }
  }
  
  // Get currency code based on country
  static String getCurrencyCode(String? country) {
    if (country == null) return _defaultCurrency;
    
    switch (country.toLowerCase()) {
      case 'india':
        return _indianCurrency;
      default:
        return _defaultCurrency;
    }
  }
  
  // Check if user is from India
  static bool isIndianUser(String? country) {
    final isIndian = country?.toLowerCase() == 'india';
    print('CurrencyService: Country="$country", isIndianUser=$isIndian');
    return isIndian;
  }
  
  // Fetch real-time exchange rate from API
  static Future<double> _fetchExchangeRate() async {
    try {
      // Check if we have a valid cached rate
      if (_lastUpdated != null && 
          DateTime.now().difference(_lastUpdated!) < _cacheDuration) {
        print('Using cached exchange rate: $_cachedRate');
        return _cachedRate;
      }

      // Fetch from our backend API (which uses external API)
      final response = await ApiService.getExchangeRate();
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data['success'] && data['data'] != null && data['data']['rate'] != null) {
          final rate = (data['data']['rate'] as num).toDouble();
          if (rate > 0) { // Validate the rate is positive
            _cachedRate = rate;
            _lastUpdated = DateTime.now();
            print('Fetched new exchange rate from backend: $rate');
            return rate;
          }
        }
      }
      
      print('Failed to fetch exchange rate from backend, using cached/fallback rate');
      return _cachedRate;
    } catch (e) {
      print('Error fetching exchange rate: $e');
      return _cachedRate; // Return cached or fallback rate
    }
  }

  // Get current exchange rate (async)
  static Future<double> getCurrentExchangeRate() async {
    return await _fetchExchangeRate();
  }

  // Convert amount from INR to USD
  static Future<double> convertInrToUsd(double inrAmount) async {
    final rate = await _fetchExchangeRate();
    return inrAmount * rate;
  }
  
  // Convert amount from USD to INR
  static Future<double> convertUsdToInr(double usdAmount) async {
    final rate = await _fetchExchangeRate();
    return usdAmount / rate;
  }
  
  // Format amount based on country
  static String formatAmount(double amount, String? country) {
    try {
      if (isIndianUser(country)) {
        // Format as INR
        return NumberFormat.currency(
          locale: 'en_IN',
          symbol: '₹',
          decimalDigits: 0,
        ).format(amount);
      } else {
        // Format as USD
        return NumberFormat.currency(
          locale: 'en_US',
          symbol: '\$',
          decimalDigits: 2,
        ).format(amount);
      }
    } catch (e) {
      print('Error formatting amount: $e');
      // Fallback formatting
      if (isIndianUser(country)) {
        return '₹${amount.toStringAsFixed(0)}';
      } else {
        return '\$${amount.toStringAsFixed(2)}';
      }
    }
  }
  
  // Format amount without symbol (just the number)
  static String formatAmountWithoutSymbol(double amount, String? country) {
    if (isIndianUser(country)) {
      // Format as INR without symbol
      return NumberFormat('#,##0', 'en_IN').format(amount);
    } else {
      // Format as USD without symbol
      return NumberFormat('#,##0.00', 'en_US').format(amount);
    }
  }
  
  // Format amount with currency code
  static String formatAmountWithCode(double amount, String? country) {
    if (isIndianUser(country)) {
      return '₹${NumberFormat('#,##0', 'en_IN').format(amount)}';
    } else {
      return '\$${NumberFormat('#,##0.00', 'en_US').format(amount)}';
    }
  }
  
  // Get appropriate amount based on country (convert if needed)
  static Future<double> getAppropriateAmount(double amount, String? country) async {
    if (isIndianUser(country)) {
      // If amount is in USD, convert to INR
      // Assuming the amount passed is in USD for international users
      return await convertUsdToInr(amount);
    } else {
      // If amount is in INR, convert to USD
      // Assuming the amount passed is in INR for Indian users
      return await convertInrToUsd(amount);
    }
  }
  
  // Format wallet balance
  static String formatWalletBalance(double balance, String? country) {
    return formatAmount(balance, country);
  }
  
  // Format earnings
  static String formatEarnings(double earnings, String? country) {
    return formatAmount(earnings, country);
  }
  
  // Format meeting/instatalk rates
  static String formatRate(double rate, String? country) {
    return formatAmount(rate, country);
  }
  
  // Format rate with currency conversion (for rates stored in INR)
  static Future<String> formatRateWithConversion(double inrRate, String? country) async {
    if (isIndianUser(country)) {
      // For Indian users, show INR rate as is
      return formatAmount(inrRate, country);
    } else {
      // For international users, convert INR to USD
      final usdRate = await convertInrToUsd(inrRate);
      return formatAmount(usdRate, country);
    }
  }
  
  // Format promotion prices
  static String formatPromotionPrice(double price, String? country) {
    return formatAmount(price, country);
  }
  
  // Format tip amounts
  static String formatTipAmount(double tip, String? country) {
    return formatAmount(tip, country);
  }
  
  // Get currency display text for UI
  static String getCurrencyDisplayText(String? country) {
    if (isIndianUser(country)) {
      return 'INR';
    } else {
      return 'USD';
    }
  }
  
  // Format amount for display in lists/cards
  static String formatAmountForDisplay(double amount, String? country) {
    if (isIndianUser(country)) {
      return '₹${NumberFormat('#,##0', 'en_IN').format(amount)}';
    } else {
      return '\$${NumberFormat('#,##0.00', 'en_US').format(amount)}';
    }
  }
  
  // Format amount for input fields
  static String formatAmountForInput(double amount, String? country) {
    if (isIndianUser(country)) {
      return NumberFormat('#,##0', 'en_IN').format(amount);
    } else {
      return NumberFormat('#,##0.00', 'en_US').format(amount);
    }
  }
  
  // Parse amount from string
  static double parseAmount(String amountString, String? country) {
    try {
      // Remove currency symbols and commas
      String cleanAmount = amountString
          .replaceAll(RegExp(r'[₹$,]'), '')
          .trim();
      
      return double.parse(cleanAmount);
    } catch (e) {
      return 0.0;
    }
  }
  
  // Format wallet balance with currency conversion (for balances stored in INR)
  static Future<String> formatWalletBalanceWithConversion(double inrBalance, String? country) async {
    try {
      if (isIndianUser(country)) {
        // For Indian users, show INR balance as is
        return formatAmount(inrBalance, country);
      } else {
        // For international users, convert INR to USD
        final usdBalance = await convertInrToUsd(inrBalance);
        return formatAmount(usdBalance, country);
      }
    } catch (e) {
      print('Error in formatWalletBalanceWithConversion: $e');
      // Fallback to simple formatting without conversion
      return formatAmount(inrBalance, country);
    }
  }
} 