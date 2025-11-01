
import 'dart:convert';
import 'dart:io';
import 'dart:async';
import '../models/exchange_rates.dart';

class CurrencyService {
  // Free no-key API
  static const String base = 'https://api.exchangerate.host/latest?base=IDR&symbols=USD,JPY,INR';
  
  // Cache the rates and timestamp
  ExchangeRates? _cachedRates;
  DateTime? _lastFetch;
  
  // Fallback rates if API fails (approximate as of 2024)
  static final _fallbackRates = ExchangeRates(
    usd: 0.000064, // 1 IDR ≈ 0.000064 USD
    jpy: 0.0096,   // 1 IDR ≈ 0.0096 JPY
    inr: 0.0053,   // 1 IDR ≈ 0.0053 INR
  );

  Future<ExchangeRates> fetchRates() async {
    // Check cache first - valid for 1 hour
    if (_cachedRates != null && _lastFetch != null) {
      final age = DateTime.now().difference(_lastFetch!);
      if (age.inHours < 1) {
        return _cachedRates!;
      }
    }

    try {
      final uri = Uri.parse(base);
      final client = HttpClient();
      
      // Set timeouts
      client.connectionTimeout = const Duration(seconds: 5);
      
      final req = await client.getUrl(uri);
      final resp = await req.close().timeout(
        const Duration(seconds: 5),
        onTimeout: () => throw TimeoutException('Koneksi timeout'),
      );
      
      if (resp.statusCode == HttpStatus.ok) {
        final body = await resp.transform(utf8.decoder).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final rates = data['rates'] as Map<String, dynamic>;
        
        _cachedRates = ExchangeRates(
          usd: (rates['USD'] as num).toDouble(),
          jpy: (rates['JPY'] as num).toDouble(),
          inr: (rates['INR'] as num).toDouble(),
        );
        _lastFetch = DateTime.now();
        
        return _cachedRates!;
      }
      
      throw Exception('Server error: ${resp.statusCode}');
    } catch (e) {
      // If we have cached rates, use them even if expired
      if (_cachedRates != null) {
        return _cachedRates!;
      }
      // Otherwise use fallback rates
      return _fallbackRates;
    } finally {
      // Ensure we always have some rates
      _cachedRates ??= _fallbackRates;
    }
  }

  double convertToTarget(double idrAmount, String targetCurrency, ExchangeRates rates) {
    switch (targetCurrency) {
      case 'USD':
        return idrAmount * rates.usd;
      case 'JPY':
        return idrAmount * rates.jpy;
      case 'INR':
        return idrAmount * rates.inr;
      case 'IDR':
      default:
        return idrAmount;
    }
  }

  String formatCurrency(double amount, String currencyCode) {
    switch (currencyCode) {
      case 'USD':
        return '\$${amount.toStringAsFixed(2)}';
      case 'JPY':
        return '¥${amount.toStringAsFixed(0)}';
      case 'INR':
        return '₹${amount.toStringAsFixed(2)}';
      case 'IDR':
      default:
        return 'Rp${amount.toStringAsFixed(0)}';
    }
  }

  List<Map<String, String>> getAvailableCurrencies() {
    return [
      {'code': 'IDR', 'name': 'Indonesian Rupiah', 'symbol': 'Rp'},
      {'code': 'USD', 'name': 'US Dollar', 'symbol': '\$'},
      {'code': 'JPY', 'name': 'Japanese Yen', 'symbol': '¥'},
      {'code': 'INR', 'name': 'Indian Rupee', 'symbol': '₹'},
    ];
  }
}
