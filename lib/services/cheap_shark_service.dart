import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cheap_shark_deal.dart';

class CheapSharkService {
  static const _baseUrl = 'https://www.cheapshark.com/api/1.0/deals';

  static Future<List<CheapSharkDeal>> getDeals({
    required int page,
    required int limit,
  }) async {
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'pageNumber': '$page',
        'pageSize': '$limit',
        'sortBy': 'Deal Rating',
      },
    );

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Error al consumir CheapShark');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => CheapSharkDeal.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
