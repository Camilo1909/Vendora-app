import 'package:flutter/foundation.dart';
import '../config/api_client.dart';

class AuthService extends ChangeNotifier {
  final ApiClient _api = ApiClient();
  bool _isAuthenticated = false;
  bool _isLoading = false;
  Map<String, dynamic>? _user;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  Map<String, dynamic>? get user => _user;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.post('/auth/login/', data: {
        'email': email,
        'password': password,
      });

      await _api.setToken(response.data['access'], response.data['refresh']);
      _user = response.data['user'];
      _isAuthenticated = true;
      return true;
    } catch (e) {
      _isAuthenticated = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(
      String email, String password, String businessName, String phone) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.post('/auth/register/', data: {
        'email': email,
        'password': password,
        'business_name': businessName,
        'phone': phone,
      });

      await _api.setToken(response.data['access'], response.data['refresh']);
      _user = response.data['user'];
      _isAuthenticated = true;
      return true;
    } catch (e) {
      _isAuthenticated = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _api.clearToken();
    _user = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<void> checkAuth() async {
    final token = await _api.getAccessToken();
    _isAuthenticated = token != null;
    notifyListeners();
  }
}
