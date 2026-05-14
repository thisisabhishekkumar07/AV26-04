import 'dart:convert';
import 'package:http/http.dart' as http;

class MarketPrice {
  final String state;
  final String district;
  final String market;
  final String commodity;
  final String variety;
  final String grade;
  final String arrivalDate;
  final double minPrice;
  final double maxPrice;
  final double modalPrice;

  MarketPrice({
    required this.state,
    required this.district,
    required this.market,
    required this.commodity,
    required this.variety,
    required this.grade,
    required this.arrivalDate,
    required this.minPrice,
    required this.maxPrice,
    required this.modalPrice,
  });

  static String _toStringValue(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static double _toDoubleValue(dynamic value) {
    if (value == null) return 0.0;

    if (value is int) return value.toDouble();
    if (value is double) return value;

    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }

    return 0.0;
  }

  factory MarketPrice.fromJson(Map<String, dynamic> json) {
    return MarketPrice(
      state: _toStringValue(json['state']),
      district: _toStringValue(json['district']),
      market: _toStringValue(json['market']),
      commodity: _toStringValue(json['commodity']),
      variety: _toStringValue(json['variety']),
      grade: _toStringValue(json['grade']),
      arrivalDate: _toStringValue(json['arrivalDate'] ?? json['arrival_date']),
      minPrice: _toDoubleValue(json['minPrice'] ?? json['min_price']),
      maxPrice: _toDoubleValue(json['maxPrice'] ?? json['max_price']),
      modalPrice: _toDoubleValue(json['modalPrice'] ?? json['modal_price']),
    );
  }
}

class MarketPriceService {
  static const String baseUrl = "https://hackathon-mcdz.onrender.com";

  static Future<List<MarketPrice>> fetchPrices({
    String commodity = "Tomato",
    String state = "Uttar Pradesh",
  }) async {
    final uri = Uri.parse('$baseUrl/api/market-prices').replace(
      queryParameters: {
        'commodity': commodity,
        'state': state,
        'limit': '20',
      },
    );

    print('Market API URL: $uri');

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 25));

    print('Market API status: ${response.statusCode}');
    print('Market API body: ${response.body.substring(0, response.body.length < 200 ? response.body.length : 200)}');

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch market prices: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    List records = [];

    if (decoded is Map<String, dynamic>) {
      if (decoded.containsKey('success') && decoded['success'] != true) {
        throw Exception(decoded['message'] ?? 'API returned failure');
      }
      final data = decoded['data'] ?? decoded['prices'];
      if (data is List) {
        records = data;
      }
    } else if (decoded is List) {
      records = decoded;
    }

    return records.map((item) {
      if (item is Map<String, dynamic>) {
        return MarketPrice.fromJson(item);
      }
      return MarketPrice.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();
  }
}