import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constant.dart';
import '../models/seafood_model.dart';

typedef HeaderMap = Map<String, String>;
typedef JsonMap = Map<String, dynamic>;

class ApiService {
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name') ?? '';
  }

  static Future<HeaderMap> _authHeaders({bool withAuth = true}) async {
    final HeaderMap headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (withAuth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // LOGIN
  static Future<JsonMap> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstant.loginEndpoint),
        headers: await _authHeaders(withAuth: false),
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      );
      final data = jsonDecode(response.body);
      final token = data['access_token'] ??
          data['token'] ??
          data['data']?['access_token'] ??
          data['data']?['token'];

      if (response.statusCode == 200 &&
          token != null &&
          token.toString().isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        await prefs.setString('access_token', token.toString());

        final userName =
            data['user']?['name'] ?? data['data']?['user']?['name'] ?? '';
        if (userName.toString().isNotEmpty) {
          await prefs.setString('user_name', userName.toString());
        }
        return {
          'success': true,
          'message': data['message'] ?? 'Login berhasil',
        };
      }
      return {
        'success': false,
        'message': data['message'] ??
            'Email atau password salah (${response.statusCode})',
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  // REGISTER
  static Future<JsonMap> register(
      String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstant.registerEndpoint),
        headers: await _authHeaders(withAuth: false),
        body: jsonEncode({
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'password_confirmation': password,
        }),
      );
      final data = jsonDecode(response.body);
      final token = data['access_token'] ??
          data['token'] ??
          data['data']?['access_token'] ??
          data['data']?['token'];

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          token != null &&
          token.toString().isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        await prefs.setString('access_token', token.toString());
        await prefs.setString(
            'user_name', data['user']?['name'] ?? name.trim());
        return {
          'success': true,
          'message': data['message'] ?? 'Registrasi berhasil',
        };
      }

      String errorMsg = data['message'] ?? 'Registrasi gagal';
      if (data['errors'] != null && data['errors'] is Map) {
        final firstErrorList = (data['errors'] as Map).values.first;
        if (firstErrorList is List && firstErrorList.isNotEmpty) {
          errorMsg = firstErrorList.first.toString();
        }
      }
      return {'success': false, 'message': errorMsg};
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  // LOGOUT
  static Future<void> logout() async {
    try {
      await http.post(
        Uri.parse(ApiConstant.logoutEndpoint),
        headers: await _authHeaders(),
      );
    } catch (_) {
      // Tetap lanjut hapus token lokal jika token di server sudah tidak aktif
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    }
  }

  // GET EXTERNAL SEAFOOD
  static Future<List<MealItem>> fetchExternalMeals(
      {String keyword = 'fish'}) async {
    final uri = Uri.parse(ApiConstant.externalSeafoodEndpoint)
        .replace(queryParameters: {'s': keyword});
    final response = await http.get(
      uri,
      headers: await _authHeaders(withAuth: false),
    );
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List list = body['data'] ?? [];
      return list.map((e) => MealItem.fromJson(e)).toList();
    }
    return [];
  }

  // GET RESTAURANTS
  static Future<List<RestaurantModel>> fetchRestaurants() async {
    final response = await http.get(
      Uri.parse(ApiConstant.restaurantsEndpoint),
      headers: await _authHeaders(),
    );
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List list = body['data'] ?? [];
      return list.map((e) => RestaurantModel.fromJson(e)).toList();
    }
    return [];
  }

  // POST RESTAURANT
  static Future<bool> createRestaurant(
      String namaTempat, String kategori, String alamat) async {
    final response = await http.post(
      Uri.parse(ApiConstant.restaurantsEndpoint),
      headers: await _authHeaders(),
      body: jsonEncode({
        'nama_tempat': namaTempat,
        'kategori': kategori,
        'alamat': alamat,
      }),
    );
    return response.statusCode == 201;
  }

  // PUT RESTAURANT
  static Future<bool> updateRestaurant(
      int id, String namaTempat, String kategori, String alamat) async {
    final response = await http.put(
      Uri.parse(ApiConstant.restaurantById(id)),
      headers: await _authHeaders(),
      body: jsonEncode({
        'nama_tempat': namaTempat,
        'kategori': kategori,
        'alamat': alamat,
      }),
    );
    return response.statusCode == 200;
  }

  // DELETE RESTAURANT
  static Future<bool> deleteRestaurant(int id) async {
    final response = await http.delete(
      Uri.parse(ApiConstant.restaurantById(id)),
      headers: await _authHeaders(),
    );
    return response.statusCode == 200;
  }

  // GET PLANNERS
  static Future<List<SeafoodPlannerModel>> fetchPlanners() async {
    final response = await http.get(
      Uri.parse(ApiConstant.plannersEndpoint),
      headers: await _authHeaders(),
    );
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List list = body['data'] ?? [];
      return list.map((e) => SeafoodPlannerModel.fromJson(e)).toList();
    }
    return [];
  }

  // POST PLANNER
  static Future<bool> addPlanner({
    required int restaurantId,
    required String namaMenu,
    required String foto,
    required String bahanUtama,
    required String caraMemasak,
    required String catatan,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConstant.plannersEndpoint),
      headers: await _authHeaders(),
      body: jsonEncode({
        'restaurant_id': restaurantId,
        'nama_menu': namaMenu,
        'foto': foto,
        'bahan_utama': bahanUtama,
        'cara_memasak': caraMemasak,
        'catatan': catatan,
      }),
    );
    return response.statusCode == 201;
  }

  // PUT PLANNER
  static Future<bool> updatePlanner(int id, String catatan) async {
    final response = await http.put(
      Uri.parse(ApiConstant.plannerById(id)),
      headers: await _authHeaders(),
      body: jsonEncode({'catatan': catatan}),
    );
    return response.statusCode == 200;
  }

  // DELETE PLANNER
  static Future<bool> deletePlanner(int id) async {
    final response = await http.delete(
      Uri.parse(ApiConstant.plannerById(id)),
      headers: await _authHeaders(),
    );
    return response.statusCode == 200;
  }
}