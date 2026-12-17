import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://qadam-backend-iobo.onrender.com';
  static const Duration _requestTimeout = Duration(seconds: 12);

  static Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Map<String, String> _adminHeaders(String password) => {
        'Content-Type': 'application/json',
        'X-Admin-Password': password,
      };

  static Future<Map<String, dynamic>> register(
      String email, String password, String fullName) async {
    final res = await http
        .post(Uri.parse('$baseUrl/api/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(
                {'email': email, 'password': password, 'full_name': fullName}))
        .timeout(_requestTimeout);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['access_token']);
      return data;
    }
    throw Exception(jsonDecode(res.body)['detail'] ?? 'Қате');
  }

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final res = await http
        .post(Uri.parse('$baseUrl/api/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}))
        .timeout(_requestTimeout);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['access_token']);
      return data;
    }
    throw Exception('Email немесе құпиясөз қате');
  }

  static Future<Map<String, dynamic>> getMe() async {
    final res = await http
        .get(Uri.parse('$baseUrl/api/me'), headers: await _authHeaders())
        .timeout(_requestTimeout);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Деректерді алу мүмкін болмады');
  }

  static Future<List<dynamic>> getBags(
      {String q = '', String category = ''}) async {
    final uri = Uri.parse('$baseUrl/api/bags').replace(queryParameters: {
      if (q.isNotEmpty) 'q': q,
      if (category.isNotEmpty) 'category': category,
    });
    final res = await http.get(uri).timeout(_requestTimeout);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Пакеттерді жүктеу мүмкін болмады');
  }

  static Future<List<dynamic>> getStores() async {
    final res = await http
        .get(Uri.parse('$baseUrl/api/stores'))
        .timeout(_requestTimeout);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Кафелерді жүктеу мүмкін болмады');
  }

  static Future<Map<String, dynamic>> getMerchantStore(int storeId) async {
    final res = await http
        .get(Uri.parse('$baseUrl/api/merchant/stores/$storeId'),
            headers: await _authHeaders())
        .timeout(_requestTimeout);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Кафе кабинетіне кіруге рұқсат жоқ');
  }

  static Future<List<dynamic>> getAnnouncements(int storeId) async {
    final res = await http
        .get(Uri.parse('$baseUrl/api/stores/$storeId/announcements'))
        .timeout(_requestTimeout);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Хабарландыруларды алу мүмкін болмады');
  }

  static Future<List<dynamic>> getAllAnnouncements() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/api/announcements'))
          .timeout(_requestTimeout);
      if (res.statusCode == 200) return jsonDecode(res.body);
    } catch (_) {}
    return [];
  }

  static Future<void> createAnnouncement(
      int storeId, String title, String body) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/api/merchant/stores/$storeId/announcements'),
          headers: await _authHeaders(),
          body: jsonEncode({'title': title, 'body': body}),
        )
        .timeout(_requestTimeout);
    if (res.statusCode != 200) {
      final data = jsonDecode(res.body);
      throw Exception(data['detail'] ?? 'Хабарландыру жарияланбады');
    }
  }

  static Future<Map<String, dynamic>> getStats() async {
    final res = await http
        .get(Uri.parse('$baseUrl/api/stats'))
        .timeout(_requestTimeout);
    if (res.statusCode == 200) return jsonDecode(res.body);
    return {
      'meals_saved': 0,
      'kg_saved': 0,
      'co2_prevented': 0,
      'users': 0,
      'stores': 0,
    };
  }

  static Future<void> createStore(Map<String, dynamic> data) async {
    await http.post(Uri.parse('$baseUrl/api/stores'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(data));
  }

  static Future<void> deleteStore(int id) async {
    await http.delete(Uri.parse('$baseUrl/api/stores/$id'));
  }

  static Future<void> createBag(Map<String, dynamic> data) async {
    await http.post(Uri.parse('$baseUrl/api/bags'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(data));
  }

  static Future<void> deleteBag(int id) async {
    await http.delete(Uri.parse('$baseUrl/api/bags/$id'));
  }

  static Future<Map<String, dynamic>> getBookingConfig() async {
    final res = await http
        .get(Uri.parse('$baseUrl/api/config/booking'))
        .timeout(_requestTimeout);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Брондау параметрлерін алу мүмкін болмады');
  }

  static Future<Map<String, dynamic>> reserveOrder(int bagId) async {
    final headers = await _authHeaders();
    final body = jsonEncode({'bag_id': bagId});
    Object? lastError;

    // The backend returns the user's existing open booking for this bag,
    // making a retry safe even if the first response was lost.
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final res = await http
            .post(Uri.parse('$baseUrl/api/orders/reserve'),
                headers: headers, body: body)
            .timeout(_requestTimeout);
        if (res.statusCode == 200) return jsonDecode(res.body);
        final detail = _responseDetail(res.body);
        if (res.statusCode == 401) {
          throw Exception('Жүйеге кіріңіз: ${detail ?? 'авторизация қажет'}');
        }
        throw Exception(detail ?? 'Брондау мүмкін болмады (${res.statusCode})');
      } on http.ClientException catch (error) {
        lastError = error;
      } on TimeoutException catch (error) {
        lastError = error;
      }
      if (attempt == 0) await Future<void>.delayed(const Duration(seconds: 1));
    }
    throw Exception(
        'Байланыс үзілді. Тапсырыстың қайталанбауы үшін оны тексеріп, қайта көріңіз. ($lastError)');
  }

  static String? _responseDetail(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic>
          ? decoded['detail']?.toString()
          : null;
    } catch (_) {
      return null;
    }
  }

  static Future<List<dynamic>> getOrders() async {
    final res = await http
        .get(Uri.parse('$baseUrl/api/orders/me'), headers: await _authHeaders())
        .timeout(_requestTimeout);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Заказдарды алу мүмкін болмады');
  }

  static Future<List<dynamic>> getAdminOrders(String password,
      {String? status}) async {
    final uri = Uri.parse('$baseUrl/api/admin/orders').replace(
      queryParameters: {
        if (status != null && status.isNotEmpty) 'status': status
      },
    );
    final res = await http
        .get(uri, headers: _adminHeaders(password))
        .timeout(_requestTimeout);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception(
        _responseDetail(res.body) ?? 'Брондарды алу мүмкін болмады');
  }

  static Future<Map<String, dynamic>> confirmBooking(
      int id, String password) async {
    final res = await http
        .post(Uri.parse('$baseUrl/api/admin/orders/$id/confirm'),
            headers: _adminHeaders(password))
        .timeout(_requestTimeout);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception(
        _responseDetail(res.body) ?? 'Төлемді растау мүмкін болмады');
  }

  static Future<void> cancelBooking(int id, String password) async {
    final res = await http
        .post(Uri.parse('$baseUrl/api/admin/orders/$id/cancel'),
            headers: _adminHeaders(password))
        .timeout(_requestTimeout);
    if (res.statusCode != 200) {
      throw Exception(
          _responseDetail(res.body) ?? 'Броннан бас тарту мүмкін болмады');
    }
  }

  static Future<void> redeemPickupCode(String code, String password) async {
    final res = await http
        .post(Uri.parse('$baseUrl/api/admin/redeem'),
            headers: _adminHeaders(password), body: jsonEncode({'code': code}))
        .timeout(_requestTimeout);
    if (res.statusCode != 200) {
      throw Exception(
          _responseDetail(res.body) ?? 'Кодты растау мүмкін болмады');
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Future<List<dynamic>> getUsers() async {
    final res = await http
        .get(Uri.parse('$baseUrl/api/users'))
        .timeout(_requestTimeout);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Қолданушыларды жүктеу мүмкін болмады');
  }
}
